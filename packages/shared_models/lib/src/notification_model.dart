enum KuNotificationType {
  orderUpdate('order_update'),
  promotion('promotion'),
  lowStock('low_stock'),
  merchantApproval('merchant_approval'),
  productReview('product_review'),
  payoutUpdate('payout_update'),
  system('system');

  final String value;
  const KuNotificationType(this.value);

  static KuNotificationType fromString(String? raw) {
    return KuNotificationType.values.firstWhere(
      (t) => t.value == raw,
      orElse: () => KuNotificationType.system,
    );
  }
}

class NotificationModel {
  final String id;
  final String userId;
  final KuNotificationType type;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final bool isRead;
  final String? targetRoute;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    this.isRead = false,
    this.targetRoute,
    required this.createdAt,
  });

  String title({required bool isArabic}) =>
      isArabic ? titleAr : (titleEn.isNotEmpty ? titleEn : titleAr);

  String body({required bool isArabic}) =>
      isArabic ? bodyAr : (bodyEn.isNotEmpty ? bodyEn : bodyAr);

  factory NotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return NotificationModel(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      type: KuNotificationType.fromString(map['type'] as String?),
      titleAr: (map['titleAr'] as String?) ?? '',
      titleEn: (map['titleEn'] as String?) ?? '',
      bodyAr: (map['bodyAr'] as String?) ?? '',
      bodyEn: (map['bodyEn'] as String?) ?? '',
      isRead: (map['isRead'] as bool?) ?? false,
      targetRoute: map['targetRoute'] as String?,
      createdAt: DateTime.tryParse((map['createdAtIso'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'type': type.value,
        'titleAr': titleAr,
        'titleEn': titleEn,
        'bodyAr': bodyAr,
        'bodyEn': bodyEn,
        'isRead': isRead,
        'targetRoute': targetRoute,
        'createdAtIso': createdAt.toIso8601String(),
      };
}
