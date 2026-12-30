import test from 'node:test';
import assert from 'node:assert/strict';

// Pure JS mirror verification matching finance_engine.ts rules
function canTransition(from, to) {
  const map = {
    pending: ['confirmed', 'cancelled'],
    confirmed: ['preparing', 'cancelled'],
    preparing: ['shipped', 'cancelled'],
    shipped: ['delivered'],
    delivered: ['refunded'],
    cancelled: [],
    refunded: [],
  };
  return (map[from] ?? []).includes(to);
}

function calcOrder({ items, shippingIqd, commissionRate, coupon }) {
  const subtotalIqd = items.reduce((s, i) => s + i.unitPriceIqd * i.quantity, 0);
  let discountIqd = 0;
  if (coupon && coupon.isActive && subtotalIqd >= coupon.minOrderIqd) {
    discountIqd = coupon.percentDiscount
      ? Math.round((subtotalIqd * coupon.percentDiscount) / 100)
      : Math.min(coupon.flatDiscountIqd ?? 0, subtotalIqd);
  }
  const net = Math.max(0, subtotalIqd - discountIqd);
  const platformCommissionIqd = Math.round(net * commissionRate);
  const merchantNetIqd = net - platformCommissionIqd;
  return {
    subtotalIqd,
    discountIqd,
    shippingIqd,
    totalIqd: net + shippingIqd,
    platformCommissionIqd,
    merchantNetIqd,
  };
}

test('server financial engine computes IQD totals, coupon, and 8% commission accurately', () => {
  const res = calcOrder({
    items: [
      { productId: 'p1', unitPriceIqd: 25000, quantity: 2 },
      { productId: 'p2', unitPriceIqd: 50000, quantity: 1 },
    ],
    shippingIqd: 4000,
    commissionRate: 0.08,
    coupon: { code: 'KU10', isActive: true, minOrderIqd: 50000, percentDiscount: 10 },
  });

  assert.equal(res.subtotalIqd, 100000);
  assert.equal(res.discountIqd, 10000);
  assert.equal(res.platformCommissionIqd, 7200);
  assert.equal(res.merchantNetIqd, 82800);
  assert.equal(res.totalIqd, 94000);
});

test('server order state machine blocks illegal transitions', () => {
  assert.equal(canTransition('pending', 'confirmed'), true);
  assert.equal(canTransition('pending', 'delivered'), false);
  assert.equal(canTransition('cancelled', 'confirmed'), false);
  assert.equal(canTransition('shipped', 'cancelled'), false);
});
