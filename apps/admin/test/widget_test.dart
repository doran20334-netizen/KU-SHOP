import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ku_shop_admin/app.dart';

void main() {
  testWidgets('KU SHOP Admin renders Arabic admin login and switches to English',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KuShopAdminApp()));
    await tester.pumpAndSettle();

    expect(find.text('دخول إدارة KU SHOP'), findsOneWidget);
    expect(find.text('لوحة الإدارة'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('KU SHOP Admin Sign In'), findsOneWidget);
  });
}
