export type OrderStatus =
  | 'pending'
  | 'confirmed'
  | 'preparing'
  | 'shipped'
  | 'delivered'
  | 'cancelled'
  | 'refunded';

export interface PricedLineItem {
  productId: string;
  unitPriceIqd: number;
  quantity: number;
}

export interface ServerCoupon {
  code: string;
  isActive: boolean;
  minOrderIqd: number;
  flatDiscountIqd?: number;
  percentDiscount?: number;
}

export interface ServerOrderCalculation {
  subtotalIqd: number;
  discountIqd: number;
  shippingIqd: number;
  totalIqd: number;
  platformCommissionIqd: number;
  merchantNetIqd: number;
}

const ALLOWED_TRANSITIONS: Record<OrderStatus, OrderStatus[]> = {
  pending: ['confirmed', 'cancelled'],
  confirmed: ['preparing', 'cancelled'],
  preparing: ['shipped', 'cancelled'],
  shipped: ['delivered'],
  delivered: ['refunded'],
  cancelled: [],
  refunded: [],
};

export function canTransitionOrderStatus(
  from: OrderStatus,
  to: OrderStatus
): boolean {
  return (ALLOWED_TRANSITIONS[from] ?? []).includes(to);
}

/**
 * Trusted server-side IQD order & commission calculator.
 * Never trusts client-submitted totals, discounts, or commission values.
 */
export function calculateServerOrderTotals(params: {
  items: PricedLineItem[];
  shippingIqd: number;
  commissionRate: number;
  coupon?: ServerCoupon | null;
}): ServerOrderCalculation {
  const { items, shippingIqd, commissionRate, coupon } = params;
  if (items.length === 0) {
    throw new Error('Order must contain at least one item');
  }
  if (shippingIqd < 0 || commissionRate < 0 || commissionRate > 0.5) {
    throw new Error('Invalid shipping or commission parameters');
  }

  let subtotalIqd = 0;
  for (const item of items) {
    if (!Number.isInteger(item.quantity) || item.quantity <= 0) {
      throw new Error(`Invalid quantity for product ${item.productId}`);
    }
    if (!Number.isInteger(item.unitPriceIqd) || item.unitPriceIqd <= 0) {
      throw new Error(`Invalid server price for product ${item.productId}`);
    }
    subtotalIqd += item.unitPriceIqd * item.quantity;
  }

  let discountIqd = 0;
  if (coupon && coupon.isActive && subtotalIqd >= coupon.minOrderIqd) {
    if (coupon.percentDiscount && coupon.percentDiscount > 0) {
      discountIqd = Math.round((subtotalIqd * coupon.percentDiscount) / 100);
    } else if (coupon.flatDiscountIqd && coupon.flatDiscountIqd > 0) {
      discountIqd = Math.min(coupon.flatDiscountIqd, subtotalIqd);
    }
  }

  const netMerchandise = Math.max(0, subtotalIqd - discountIqd);
  const platformCommissionIqd = Math.round(netMerchandise * commissionRate);
  const merchantNetIqd = Math.max(0, netMerchandise - platformCommissionIqd);
  const totalIqd = netMerchandise + shippingIqd;

  return {
    subtotalIqd,
    discountIqd,
    shippingIqd,
    totalIqd,
    platformCommissionIqd,
    merchantNetIqd,
  };
}
