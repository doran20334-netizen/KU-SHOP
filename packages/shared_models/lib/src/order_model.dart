/// Controlled Order State Machine shared across Customer, Merchant, and Admin.
enum OrderStatus {
  pending('pending', 'بانتظار التأكيد', 'Pending'),
  confirmed('confirmed', 'تم التأكيد', 'Confirmed'),
  preparing('preparing', 'قيد التجهيز', 'Preparing'),
  shipped('shipped', 'تم الشحن', 'Shipped'),
  delivered('delivered', 'تم التوصيل', 'Delivered'),
  cancelled('cancelled', 'ملغي', 'Cancelled'),
  refunded('refunded', 'مسترجع', 'Refunded');

  final String value;
  final String labelAr;
  final String labelEn;
  const OrderStatus(this.value, this.labelAr, this.labelEn);

  String label({required bool isArabic}) => isArabic ? labelAr : labelEn;

  /// Allowed next states enforcing strict state-machine transitions.
  List<OrderStatus> get allowedTransitions => switch (this) {
        OrderStatus.pending => [OrderStatus.confirmed, OrderStatus.cancelled],
        OrderStatus.confirmed => [OrderStatus.preparing, OrderStatus.cancelled],
        OrderStatus.preparing => [OrderStatus.shipped, OrderStatus.cancelled],
        OrderStatus.shipped => [OrderStatus.delivered],
        OrderStatus.delivered => [OrderStatus.refunded],
        OrderStatus.cancelled => const [],
        OrderStatus.refunded => const [],
      };

  bool canTransitionTo(OrderStatus next) => allowedTransitions.contains(next);

  static OrderStatus fromString(String? raw) {
    return OrderStatus.values.firstWhere(
      (s) => s.value == raw,
      orElse: () => OrderStatus.pending,
    );
  }
}

class OrderItemModel {
  final String productId;
  final String title;
  final String? variantLabel;
  final int unitPriceIqd;
  final int quantity;
  final String? imageUrl;

  const OrderItemModel({
    required this.productId,
    required this.title,
    this.variantLabel,
    required this.unitPriceIqd,
    required this.quantity,
    this.imageUrl,
  });

  int get lineTotalIqd => unitPriceIqd * quantity;

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: (map['productId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      variantLabel: map['variantLabel'] as String?,
      unitPriceIqd: (map['unitPriceIqd'] as int?) ?? 0,
      quantity: (map['quantity'] as int?) ?? 1,
      imageUrl: map['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'title': title,
        'variantLabel': variantLabel,
        'unitPriceIqd': unitPriceIqd,
        'quantity': quantity,
        'imageUrl': imageUrl,
      };
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String merchantId;
  final String storeName;
  final List<OrderItemModel> items;
  final String governorate;
  final String deliveryAddress;
  final String paymentMethod; // 'cod' | future online providers
  final String paymentStatus; // 'unpaid' | 'paid' | 'refunded'
  final int subtotalIqd;
  final int shippingIqd;
  final int discountIqd;
  final int platformCommissionIqd;
  final int totalIqd;
  final OrderStatus status;
  final String? rejectionOrCancelReason;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.merchantId,
    required this.storeName,
    required this.items,
    required this.governorate,
    required this.deliveryAddress,
    this.paymentMethod = 'cod',
    this.paymentStatus = 'unpaid',
    required this.subtotalIqd,
    required this.shippingIqd,
    this.discountIqd = 0,
    this.platformCommissionIqd = 0,
    required this.totalIqd,
    this.status = OrderStatus.pending,
    this.rejectionOrCancelReason,
    required this.createdAt,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    final rawItems = (map['items'] as List<dynamic>?) ?? const [];
    return OrderModel(
      id: id,
      orderNumber: (map['orderNumber'] as String?) ?? '#KU-$id',
      customerId: (map['customerId'] as String?) ?? '',
      customerName: (map['customerName'] as String?) ?? '',
      customerPhone: (map['customerPhone'] as String?) ?? '',
      merchantId: (map['merchantId'] as String?) ?? '',
      storeName: (map['storeName'] as String?) ?? '',
      items: rawItems
          .map((e) => OrderItemModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      governorate: (map['governorate'] as String?) ?? '',
      deliveryAddress: (map['deliveryAddress'] as String?) ?? '',
      paymentMethod: (map['paymentMethod'] as String?) ?? 'cod',
      paymentStatus: (map['paymentStatus'] as String?) ?? 'unpaid',
      subtotalIqd: (map['subtotalIqd'] as int?) ?? 0,
      shippingIqd: (map['shippingIqd'] as int?) ?? 0,
      discountIqd: (map['discountIqd'] as int?) ?? 0,
      platformCommissionIqd: (map['platformCommissionIqd'] as int?) ?? 0,
      totalIqd: (map['totalIqd'] as int?) ?? 0,
      status: OrderStatus.fromString(map['status'] as String?),
      rejectionOrCancelReason: map['rejectionOrCancelReason'] as String?,
      createdAt: DateTime.tryParse((map['createdAtIso'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'orderNumber': orderNumber,
        'customerId': customerId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'merchantId': merchantId,
        'storeName': storeName,
        'items': items.map((e) => e.toMap()).toList(),
        'governorate': governorate,
        'deliveryAddress': deliveryAddress,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'subtotalIqd': subtotalIqd,
        'shippingIqd': shippingIqd,
        'discountIqd': discountIqd,
        'platformCommissionIqd': platformCommissionIqd,
        'totalIqd': totalIqd,
        'status': status.value,
        'rejectionOrCancelReason': rejectionOrCancelReason,
        'createdAtIso': createdAt.toIso8601String(),
      };
}
