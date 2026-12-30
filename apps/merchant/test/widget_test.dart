import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ku_shop_merchant/app.dart';

void main() {
  testWidgets('KU SHOP Merchant renders Arabic portal login and switches to English',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KuShopMerchantApp()));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل دخول التاجر'), findsOneWidget);
    expect(find.text('بوابة التجار'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Merchant Sign In'), findsOneWidget);
  });
}
