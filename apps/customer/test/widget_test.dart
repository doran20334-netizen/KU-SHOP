import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ku_shop_customer/app.dart';

void main() {
  testWidgets('KU SHOP Customer renders luxury welcome screen in Arabic RTL',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KuShopCustomerApp()));
    await tester.pumpAndSettle();

    expect(find.text('KU'), findsOneWidget);
    expect(find.text('SHOP'), findsOneWidget);
    expect(find.text('تصفح المتجر الآن'), findsOneWidget);

    // Verify dynamic language switch AR -> EN
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Marketplace'), findsOneWidget);
  });
}
