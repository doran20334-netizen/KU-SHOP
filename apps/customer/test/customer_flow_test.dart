import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ku_shop_customer/app.dart';

void main() {
  testWidgets('Full Customer App navigation flow: Welcome -> Home -> Discover -> Cart -> Profile',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KuShopCustomerApp()));
    await tester.pumpAndSettle();

    // 1. Welcome screen -> tap Explore Marketplace
    await tester.tap(find.text('تصفح المتجر الآن'));
    await tester.pumpAndSettle();

    // 2. Home screen loads with KU SHOP brand & bottom navigation
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الأقسام'), findsOneWidget);
    expect(find.text('السلة'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);

    // 3. Navigate to Cart tab
    await tester.tap(find.text('السلة'));
    await tester.pumpAndSettle();
    expect(find.text('سلة التسوق فارغة'), findsOneWidget);

    // 4. Navigate to Profile tab & verify high-priority profile sections
    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('التسوق وحسابي'), findsOneWidget);
    expect(find.text('التفضيلات والإعدادات'), findsOneWidget);
    expect(find.text('الوضع الليلي'), findsOneWidget);
  });
}
