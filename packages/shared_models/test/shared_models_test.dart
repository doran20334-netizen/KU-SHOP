import 'package:flutter_test/flutter_test.dart';
import 'package:ku_shared_models/ku_shared_models.dart';

void main() {
  group('OrderStatus State Machine', () {
    test('allows valid forward lifecycle transitions', () {
      expect(OrderStatus.pending.canTransitionTo(OrderStatus.confirmed), isTrue);
      expect(OrderStatus.confirmed.canTransitionTo(OrderStatus.preparing), isTrue);
      expect(OrderStatus.preparing.canTransitionTo(OrderStatus.shipped), isTrue);
      expect(OrderStatus.shipped.canTransitionTo(OrderStatus.delivered), isTrue);
    });

    test('blocks illegal state jumps and post-cancel changes', () {
      expect(OrderStatus.pending.canTransitionTo(OrderStatus.delivered), isFalse);
      expect(OrderStatus.cancelled.canTransitionTo(OrderStatus.confirmed), isFalse);
      expect(OrderStatus.refunded.allowedTransitions, isEmpty);
    });
  });

  group('CouponModel', () {
    test('computes percent and flat IQD discounts accurately', () {
      const percent = CouponModel(
        code: 'KU10',
        titleAr: 'خصم 10%',
        titleEn: '10% Off',
        percentDiscount: 10,
      );
      expect(percent.calculateDiscount(50000), 5000);

      const flat = CouponModel(
        code: 'IRAQ5000',
        titleAr: 'خصم 5000',
        titleEn: '5000 Off',
        flatDiscountIqd: 5000,
        minOrderIqd: 25000,
      );
      expect(flat.calculateDiscount(20000), 0);
      expect(flat.calculateDiscount(30000), 5000);
    });
  });
}
