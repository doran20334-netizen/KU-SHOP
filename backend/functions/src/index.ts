import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { getFirestore } from 'firebase-admin/firestore';
import {
  calculateServerOrderTotals,
  canTransitionOrderStatus,
  OrderStatus,
  PricedLineItem,
  ServerCoupon,
} from './finance_engine';

admin.initializeApp();
const db = getFirestore('ku-shop-db');

async function requireRole(
  uid: string | undefined,
  allowedRoles: string[]
): Promise<{ uid: string; role: string }> {
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Authentication required.');
  }
  const userSnap = await db.collection('users').doc(uid).get();
  const data = userSnap.data();
  if (!data || data.status === 'suspended') {
    throw new HttpsError('permission-denied', 'Account is inactive or suspended.');
  }
  if (!allowedRoles.includes(data.role)) {
    throw new HttpsError('permission-denied', 'Insufficient role permissions.');
  }
  return { uid, role: data.role };
}

/**
 * Creates a verified order atomically:
 * - Reads authoritative product prices & stock from Firestore
 * - Validates & deducts inventory
 * - Computes IQD totals, coupon discount, and platform commission on server
 * - Writes order, commission_records, inventory_movements, and notifications
 */
export const createVerifiedOrder = onCall({ region: 'europe-west2' }, async (req) => {
  const { uid } = await requireRole(req.auth?.uid, ['customer', 'merchant', 'admin', 'super_admin']);
  const { items, governorate, deliveryAddress, customerPhone, couponCode, shippingIqd } = req.data ?? {};

  if (!Array.isArray(items) || items.length === 0) {
    throw new HttpsError('invalid-argument', 'Order items are required.');
  }

  const settingsSnap = await db.collection('platform_settings').doc('global').get();
  const commissionRate = Number(settingsSnap.data()?.commissionRate ?? 0.08);

  let coupon: ServerCoupon | null = null;
  if (typeof couponCode === 'string' && couponCode.trim().length > 0) {
    const cSnap = await db.collection('coupons').doc(couponCode.trim().toUpperCase()).get();
    if (cSnap.exists) {
      const c = cSnap.data()!;
      coupon = {
        code: cSnap.id,
        isActive: Boolean(c.isActive),
        minOrderIqd: Number(c.minOrderIqd ?? 0),
        flatDiscountIqd: c.flatDiscountIqd ? Number(c.flatDiscountIqd) : undefined,
        percentDiscount: c.percentDiscount ? Number(c.percentDiscount) : undefined,
      };
    }
  }

  const result = await db.runTransaction(async (tx) => {
    const pricedItems: PricedLineItem[] = [];
    const orderItemsPayload: Record<string, unknown>[] = [];
    let merchantId = '';
    let storeName = '';

    for (const raw of items) {
      const prodRef = db.collection('products').doc(String(raw.productId));
      const prodSnap = await tx.get(prodRef);
      if (!prodSnap.exists) {
        throw new HttpsError('not-found', `Product ${raw.productId} not found.`);
      }
      const p = prodSnap.data()!;
      if (p.status !== 'published') {
        throw new HttpsError('failed-precondition', `Product ${p.titleAr} is not available.`);
      }
      const qty = Number(raw.quantity);
      const currentStock = Number(p.stock ?? 0);
      if (qty <= 0 || currentStock < qty) {
        throw new HttpsError('failed-precondition', `Insufficient stock for ${p.titleAr}.`);
      }

      merchantId = merchantId || String(p.merchantId);
      storeName = storeName || String(p.storeName ?? '');
      const unitPriceIqd = Number(p.priceIqd);

      pricedItems.push({ productId: prodSnap.id, unitPriceIqd, quantity: qty });
      orderItemsPayload.push({
        productId: prodSnap.id,
        title: p.titleAr,
        unitPriceIqd,
        quantity: qty,
      });

      // Deduct stock atomically
      tx.update(prodRef, {
        stock: currentStock - qty,
        salesCount: Number(p.salesCount ?? 0) + qty,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Immutable inventory movement audit record
      const movRef = db.collection('inventory_movements').doc();
      tx.set(movRef, {
        productId: prodSnap.id,
        merchantId: p.merchantId,
        delta: -qty,
        reason: 'order_placed',
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    const totals = calculateServerOrderTotals({
      items: pricedItems,
      shippingIqd: Number(shippingIqd ?? 4000),
      commissionRate,
      coupon,
    });

    const orderRef = db.collection('orders').doc();
    const orderNumber = `#KU-${Date.now().toString().slice(-6)}`;

    tx.set(orderRef, {
      orderNumber,
      customerId: uid,
      merchantId,
      storeName,
      items: orderItemsPayload,
      governorate: String(governorate ?? 'baghdad'),
      deliveryAddress: String(deliveryAddress ?? ''),
      customerPhone: String(customerPhone ?? ''),
      paymentMethod: 'cod',
      paymentStatus: 'unpaid',
      ...totals,
      status: 'pending',
      createdAtIso: new Date().toISOString(),
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Auditable commission record
    const commRef = db.collection('commission_records').doc();
    tx.set(commRef, {
      orderId: orderRef.id,
      orderNumber,
      merchantId,
      grossSubtotalIqd: totals.subtotalIqd,
      commissionRate,
      commissionIqd: totals.platformCommissionIqd,
      merchantNetIqd: totals.merchantNetIqd,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return { orderId: orderRef.id, orderNumber, ...totals };
  });

  return result;
});

/**
 * Controlled server-side order state transition.
 */
export const transitionOrderStatus = onCall({ region: 'europe-west2' }, async (req) => {
  const actor = await requireRole(req.auth?.uid, ['customer', 'merchant', 'admin', 'super_admin']);
  const { orderId, nextStatus, reason } = req.data ?? {};
  const orderRef = db.collection('orders').doc(String(orderId));
  const snap = await orderRef.get();
  if (!snap.exists) {
    throw new HttpsError('not-found', 'Order not found.');
  }
  const order = snap.data()!;
  const currentStatus = order.status as OrderStatus;
  const targetStatus = nextStatus as OrderStatus;

  if (!canTransitionOrderStatus(currentStatus, targetStatus)) {
    throw new HttpsError('failed-precondition', `Illegal transition ${currentStatus} -> ${targetStatus}`);
  }

  // Enforce role permissions per transition
  const isAdmin = actor.role === 'admin' || actor.role === 'super_admin';
  const isOrderMerchant = actor.role === 'merchant' && order.merchantId === actor.uid;
  const isOrderCustomer = order.customerId === actor.uid;

  if (!isAdmin && !isOrderMerchant) {
    if (!(isOrderCustomer && currentStatus === 'pending' && targetStatus === 'cancelled')) {
      throw new HttpsError('permission-denied', 'Not authorized to change this order status.');
    }
  }

  await orderRef.update({
    status: targetStatus,
    ...(reason ? { rejectionOrCancelReason: String(reason) } : {}),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { ok: true, orderId, status: targetStatus };
});

/**
 * Admin-only merchant approval with immutable audit log.
 */
export const approveMerchantApplication = onCall({ region: 'europe-west2' }, async (req) => {
  const adminActor = await requireRole(req.auth?.uid, ['admin', 'super_admin']);
  const { merchantId, approve, note } = req.data ?? {};
  const targetId = String(merchantId ?? '');
  if (!targetId) throw new HttpsError('invalid-argument', 'merchantId is required.');

  const batch = db.batch();
  const status = approve ? 'approved' : 'rejected';

  batch.set(
    db.collection('merchants').doc(targetId),
    { approvalStatus: status, updatedAt: admin.firestore.FieldValue.serverTimestamp() },
    { merge: true }
  );
  batch.set(
    db.collection('stores').doc(targetId),
    {
      approvalStatus: status,
      isActive: Boolean(approve),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );
  if (approve) {
    const targetUserSnap = await db.collection('users').doc(targetId).get();
    const targetRole = String(targetUserSnap.data()?.role ?? 'customer');
    if (targetRole !== 'admin' && targetRole !== 'super_admin') {
      batch.update(db.collection('users').doc(targetId), {
        role: 'merchant',
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
  }
  batch.set(db.collection('admin_logs').doc(), {
    adminId: adminActor.uid,
    action: approve ? 'approve_merchant' : 'reject_merchant',
    targetId,
    note: String(note ?? ''),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await batch.commit();
  return { ok: true, merchantId: targetId, status };
});

/**
 * Admin-only auditable payout processing.
 */
export const processPayoutRequest = onCall({ region: 'europe-west2' }, async (req) => {
  const adminActor = await requireRole(req.auth?.uid, ['admin', 'super_admin']);
  const { payoutId, status } = req.data ?? {};
  if (!['approved', 'paid', 'rejected'].includes(status)) {
    throw new HttpsError('invalid-argument', 'Invalid payout status.');
  }

  const payoutRef = db.collection('payout_requests').doc(String(payoutId));
  const snap = await payoutRef.get();
  if (!snap.exists) throw new HttpsError('not-found', 'Payout request not found.');
  const payout = snap.data()!;

  const batch = db.batch();
  batch.update(payoutRef, {
    status,
    processedBy: adminActor.uid,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  if (status === 'paid') {
    batch.set(db.collection('transactions').doc(), {
      type: 'merchant_payout',
      payoutId,
      merchantId: payout.merchantId,
      amountIqd: payout.amountIqd,
      method: payout.payoutMethod,
      processedBy: adminActor.uid,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  batch.set(db.collection('admin_logs').doc(), {
    adminId: adminActor.uid,
    action: `payout_${status}`,
    targetId: payoutId,
    amountIqd: payout.amountIqd,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await batch.commit();
  return { ok: true, payoutId, status };
});
