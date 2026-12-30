enum MerchantApprovalStatus {
  pending('pending', 'قيد المراجعة', 'Pending Review'),
  approved('approved', 'معتمد', 'Approved'),
  rejected('rejected', 'مرفوض', 'Rejected'),
  suspended('suspended', 'معلّق', 'Suspended');

  final String value;
  final String labelAr;
  final String labelEn;
  const MerchantApprovalStatus(this.value, this.labelAr, this.labelEn);

  static MerchantApprovalStatus fromString(String? raw) {
    return MerchantApprovalStatus.values.firstWhere(
      (s) => s.value == raw,
      orElse: () => MerchantApprovalStatus.pending,
    );
  }
}

class StoreModel {
  final String id;
  final String publicId;
  final String merchantId;
  final String nameAr;
  final String nameEn;
  final String description;
  final String? logoUrl;
  final String? bannerUrl;
  final String governorate;
  final String address;
  final String phone;
  final String workingHours;
  final double rating;
  final int reviewsCount;
  final int productsCount;
  final double commissionRate;
  final MerchantApprovalStatus approvalStatus;
  final bool isActive;
  final bool isFeatured;

  const StoreModel({
    required this.id,
    this.publicId = '',
    required this.merchantId,
    required this.nameAr,
    required this.nameEn,
    required this.description,
    this.logoUrl,
    this.bannerUrl,
    required this.governorate,
    required this.address,
    required this.phone,
    this.workingHours = '09:00 ص - 10:00 م',
    this.rating = 0,
    this.reviewsCount = 0,
    this.productsCount = 0,
    this.commissionRate = 0.08,
    this.approvalStatus = MerchantApprovalStatus.pending,
    this.isActive = false,
    this.isFeatured = false,
  });

  String localizedName({required bool isArabic}) =>
      isArabic ? nameAr : (nameEn.isNotEmpty ? nameEn : nameAr);

  factory StoreModel.fromMap(String id, Map<String, dynamic> map) {
    return StoreModel(
      id: id,
      publicId: (map['publicId'] as String?) ?? '',
      merchantId: (map['merchantId'] as String?) ?? '',
      nameAr: (map['nameAr'] as String?) ?? '',
      nameEn: (map['nameEn'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      logoUrl: map['logoUrl'] as String?,
      bannerUrl: map['bannerUrl'] as String?,
      governorate: (map['governorate'] as String?) ?? 'baghdad',
      address: (map['address'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      workingHours: (map['workingHours'] as String?) ?? '09:00 ص - 10:00 م',
      rating: ((map['rating'] as num?) ?? 0).toDouble(),
      reviewsCount: (map['reviewsCount'] as int?) ?? 0,
      productsCount: (map['productsCount'] as int?) ?? 0,
      commissionRate: ((map['commissionRate'] as num?) ?? 0.08).toDouble(),
      approvalStatus: MerchantApprovalStatus.fromString(
        map['approvalStatus'] as String?,
      ),
      isActive: (map['isActive'] as bool?) ?? false,
      isFeatured: (map['isFeatured'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'publicId': publicId,
        'merchantId': merchantId,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'description': description,
        'logoUrl': logoUrl,
        'bannerUrl': bannerUrl,
        'governorate': governorate,
        'address': address,
        'phone': phone,
        'workingHours': workingHours,
        'rating': rating,
        'reviewsCount': reviewsCount,
        'productsCount': productsCount,
        'commissionRate': commissionRate,
        'approvalStatus': approvalStatus.value,
        'isActive': isActive,
        'isFeatured': isFeatured,
      };
}
