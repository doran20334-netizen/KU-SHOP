import 'package:flutter_test/flutter_test.dart';
import 'package:ku_core/ku_core.dart';

void main() {
  group('KuCurrency', () {
    test('formats Arabic Iraqi Dinar with commas', () {
      expect(KuCurrency.format(45000, isArabic: true), '45,000 د.ع');
      expect(KuCurrency.format(1250000, isArabic: true), '1,250,000 د.ع');
    });

    test('formats English IQD with commas', () {
      expect(KuCurrency.format(45000, isArabic: false), 'IQD 45,000');
    });
  });

  group('KuValidators', () {
    test('validates Iraqi mobile numbers', () {
      expect(KuValidators.iraqPhone('7701234567'), isNull);
      expect(KuValidators.iraqPhone('07701234567'), isNull);
      expect(KuValidators.iraqPhone('+9647701234567'), isNull);
      expect(
        KuValidators.normalizeIraqPhone('0770 123 4567'),
        '+9647701234567',
      );
      expect(KuValidators.iraqPhone('08701234567'), isNotNull);
      expect(KuValidators.iraqPhone('12345'), isNotNull);
    });

    test('validates email and password strength', () {
      expect(KuValidators.email('buyer@kushop.iq'), isNull);
      expect(KuValidators.email('invalid-email'), isNotNull);
      expect(KuValidators.password('StrongPass1'), isNull);
      expect(KuValidators.password('123'), isNotNull);
    });
  });
}
