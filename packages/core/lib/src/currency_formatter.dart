/// Formats Iraqi Dinar (IQD) amounts cleanly for Arabic (د.ع) and English (IQD).
class KuCurrency {
  KuCurrency._();

  static String format(int amountIqd, {bool isArabic = true}) {
    final isNegative = amountIqd < 0;
    final digits = amountIqd.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    final formatted = isNegative ? '-${buffer.toString()}' : buffer.toString();
    return isArabic ? '$formatted د.ع' : 'IQD $formatted';
  }
}
