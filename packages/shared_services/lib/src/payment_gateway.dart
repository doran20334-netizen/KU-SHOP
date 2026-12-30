/// Clean payment gateway abstraction.
/// Supports Cash on Delivery initially; online providers (e.g. Zain Cash,
/// AsiaHawala, Card) plug in here without changing checkout UI or simulating fake payments.
class PaymentInitResult {
  final String methodId;
  final String paymentStatus; // 'unpaid' for COD, 'pending_gateway' for online
  final String? redirectUrl;

  const PaymentInitResult({
    required this.methodId,
    required this.paymentStatus,
    this.redirectUrl,
  });
}

abstract class KuPaymentGateway {
  String get methodId;
  String label({required bool isArabic});
  bool get isEnabled;

  Future<PaymentInitResult> initiatePayment({
    required String orderNumber,
    required int amountIqd,
  });
}

class CashOnDeliveryGateway implements KuPaymentGateway {
  @override
  String get methodId => 'cod';

  @override
  String label({required bool isArabic}) =>
      isArabic ? 'الدفع عند الاستلام' : 'Cash on Delivery';

  @override
  bool get isEnabled => true;

  @override
  Future<PaymentInitResult> initiatePayment({
    required String orderNumber,
    required int amountIqd,
  }) async {
    return const PaymentInitResult(
      methodId: 'cod',
      paymentStatus: 'unpaid',
    );
  }
}
