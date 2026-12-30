import 'dart:math';

/// Generates mandatory unique human-readable IDs for Customers, Merchants, and Admins.
class KuIdGenerator {
  KuIdGenerator._();

  static final _rand = Random.secure();

  static String _sixDigits() => (100000 + _rand.nextInt(900000)).toString();

  static String customerId() => 'KU-C-${_sixDigits()}';
  static String merchantId() => 'KU-M-${_sixDigits()}';
  static String adminId() => 'KU-A-${_sixDigits()}';
}
