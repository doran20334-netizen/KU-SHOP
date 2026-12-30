class AddressModel {
  final String id;
  final String userId;
  final String label;
  final String governorate;
  final String district;
  final String nearestLandmark;
  final String phone;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.governorate,
    required this.district,
    required this.nearestLandmark,
    required this.phone,
    this.isDefault = false,
  });

  String get formatted => '$governorate، $district، $nearestLandmark';

  factory AddressModel.fromMap(String id, Map<String, dynamic> map) {
    return AddressModel(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      label: (map['label'] as String?) ?? '',
      governorate: (map['governorate'] as String?) ?? '',
      district: (map['district'] as String?) ?? '',
      nearestLandmark: (map['nearestLandmark'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      isDefault: (map['isDefault'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'label': label,
        'governorate': governorate,
        'district': district,
        'nearestLandmark': nearestLandmark,
        'phone': phone,
        'isDefault': isDefault,
      };
}

class CategoryModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String iconName;
  final List<String> subcategories;
  final int sortOrder;

  const CategoryModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.iconName,
    this.subcategories = const [],
    this.sortOrder = 0,
  });

  String label({required bool isArabic}) => isArabic ? nameAr : nameEn;

  factory CategoryModel.fromMap(String id, Map<String, dynamic> map) {
    return CategoryModel(
      id: id,
      nameAr: (map['nameAr'] as String?) ?? '',
      nameEn: (map['nameEn'] as String?) ?? '',
      iconName: (map['iconName'] as String?) ?? 'category',
      subcategories:
          List<String>.from((map['subcategories'] as List<dynamic>?) ?? const []),
      sortOrder: (map['sortOrder'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'nameAr': nameAr,
        'nameEn': nameEn,
        'iconName': iconName,
        'subcategories': subcategories,
        'sortOrder': sortOrder,
      };
}

class CouponModel {
  final String code;
  final String titleAr;
  final String titleEn;
  final int? flatDiscountIqd;
  final int? percentDiscount;
  final int minOrderIqd;
  final bool isActive;

  const CouponModel({
    required this.code,
    required this.titleAr,
    required this.titleEn,
    this.flatDiscountIqd,
    this.percentDiscount,
    this.minOrderIqd = 0,
    this.isActive = true,
  });

  int calculateDiscount(int subtotalIqd) {
    if (!isActive || subtotalIqd < minOrderIqd) return 0;
    if (percentDiscount != null && percentDiscount! > 0) {
      return ((subtotalIqd * percentDiscount!) / 100).round();
    }
    if (flatDiscountIqd != null && flatDiscountIqd! > 0) {
      return flatDiscountIqd!.clamp(0, subtotalIqd);
    }
    return 0;
  }

  factory CouponModel.fromMap(String code, Map<String, dynamic> map) {
    return CouponModel(
      code: code,
      titleAr: (map['titleAr'] as String?) ?? '',
      titleEn: (map['titleEn'] as String?) ?? '',
      flatDiscountIqd: map['flatDiscountIqd'] as int?,
      percentDiscount: map['percentDiscount'] as int?,
      minOrderIqd: (map['minOrderIqd'] as int?) ?? 0,
      isActive: (map['isActive'] as bool?) ?? true,
    );
  }
}

class PayoutRequestModel {
  final String id;
  final String merchantId;
  final String storeName;
  final int amountIqd;
  final String payoutMethod;
  final String accountRef;
  final String status; // 'pending' | 'approved' | 'paid' | 'rejected'
  final DateTime createdAt;

  const PayoutRequestModel({
    required this.id,
    required this.merchantId,
    required this.storeName,
    required this.amountIqd,
    required this.payoutMethod,
    required this.accountRef,
    this.status = 'pending',
    required this.createdAt,
  });

  factory PayoutRequestModel.fromMap(String id, Map<String, dynamic> map) {
    return PayoutRequestModel(
      id: id,
      merchantId: (map['merchantId'] as String?) ?? '',
      storeName: (map['storeName'] as String?) ?? '',
      amountIqd: (map['amountIqd'] as int?) ?? 0,
      payoutMethod: (map['payoutMethod'] as String?) ?? 'Zain Cash',
      accountRef: (map['accountRef'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'pending',
      createdAt: DateTime.tryParse((map['createdAtIso'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
