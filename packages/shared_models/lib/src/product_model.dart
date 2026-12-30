enum ProductStatus {
  draft('draft', 'مسودة', 'Draft'),
  pendingReview('pending_review', 'قيد المراجعة', 'Pending Review'),
  published('published', 'منشور', 'Published'),
  rejected('rejected', 'مرفوض', 'Rejected');

  final String value;
  final String labelAr;
  final String labelEn;
  const ProductStatus(this.value, this.labelAr, this.labelEn);

  static ProductStatus fromString(String? raw) {
    return ProductStatus.values.firstWhere(
      (s) => s.value == raw,
      orElse: () => ProductStatus.draft,
    );
  }
}

class ProductVariant {
  final String id;
  final String sku;
  final String? size;
  final String? colorName;
  final String? colorHex;
  final int priceIqd;
  final int stock;

  const ProductVariant({
    required this.id,
    required this.sku,
    this.size,
    this.colorName,
    this.colorHex,
    required this.priceIqd,
    required this.stock,
  });

  bool get isInStock => stock > 0;

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    return ProductVariant(
      id: (map['id'] as String?) ?? '',
      sku: (map['sku'] as String?) ?? '',
      size: map['size'] as String?,
      colorName: map['colorName'] as String?,
      colorHex: map['colorHex'] as String?,
      priceIqd: (map['priceIqd'] as int?) ?? 0,
      stock: (map['stock'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'sku': sku,
        'size': size,
        'colorName': colorName,
        'colorHex': colorHex,
        'priceIqd': priceIqd,
        'stock': stock,
      };
}

class ProductModel {
  final String id;
  final String merchantId;
  final String storeId;
  final String storeName;
  final String titleAr;
  final String titleEn;
  final String description;
  final String categoryId;
  final String subCategory;
  final String brand;
  final String sku;
  final int priceIqd;
  final int? originalPriceIqd;
  final int stock;
  final List<String> imageUrls;
  final List<ProductVariant> variants;
  final Map<String, String> specifications;
  final double rating;
  final int reviewsCount;
  final int salesCount;
  final ProductStatus status;
  final bool isFeatured;
  final bool isTrending;
  final String returnPolicy;

  const ProductModel({
    required this.id,
    required this.merchantId,
    required this.storeId,
    required this.storeName,
    required this.titleAr,
    required this.titleEn,
    required this.description,
    required this.categoryId,
    required this.subCategory,
    required this.brand,
    required this.sku,
    required this.priceIqd,
    this.originalPriceIqd,
    required this.stock,
    this.imageUrls = const [],
    this.variants = const [],
    this.specifications = const {},
    this.rating = 0,
    this.reviewsCount = 0,
    this.salesCount = 0,
    this.status = ProductStatus.pendingReview,
    this.isFeatured = false,
    this.isTrending = false,
    this.returnPolicy = 'استرجاع أو استبدال مجاني خلال 7 أيام من الاستلام',
  });

  String localizedTitle({required bool isArabic}) =>
      isArabic ? titleAr : (titleEn.isNotEmpty ? titleEn : titleAr);

  int get discountPercent {
    if (originalPriceIqd == null || originalPriceIqd! <= priceIqd) return 0;
    return (((originalPriceIqd! - priceIqd) / originalPriceIqd!) * 100).round();
  }

  bool get isInStock =>
      variants.isNotEmpty ? variants.any((v) => v.stock > 0) : stock > 0;

  bool get isLowStock => stock > 0 && stock <= 5;

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    final rawVariants = (map['variants'] as List<dynamic>?) ?? const [];
    final rawSpecs = (map['specifications'] as Map<String, dynamic>?) ?? const {};
    return ProductModel(
      id: id,
      merchantId: (map['merchantId'] as String?) ?? '',
      storeId: (map['storeId'] as String?) ?? '',
      storeName: (map['storeName'] as String?) ?? '',
      titleAr: (map['titleAr'] as String?) ?? '',
      titleEn: (map['titleEn'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      categoryId: (map['categoryId'] as String?) ?? '',
      subCategory: (map['subCategory'] as String?) ?? '',
      brand: (map['brand'] as String?) ?? '',
      sku: (map['sku'] as String?) ?? '',
      priceIqd: (map['priceIqd'] as int?) ?? 0,
      originalPriceIqd: map['originalPriceIqd'] as int?,
      stock: (map['stock'] as int?) ?? 0,
      imageUrls: List<String>.from((map['imageUrls'] as List<dynamic>?) ?? const []),
      variants: rawVariants
          .map((v) => ProductVariant.fromMap(Map<String, dynamic>.from(v as Map)))
          .toList(),
      specifications: rawSpecs.map((k, v) => MapEntry(k, v.toString())),
      rating: ((map['rating'] as num?) ?? 0).toDouble(),
      reviewsCount: (map['reviewsCount'] as int?) ?? 0,
      salesCount: (map['salesCount'] as int?) ?? 0,
      status: ProductStatus.fromString(map['status'] as String?),
      isFeatured: (map['isFeatured'] as bool?) ?? false,
      isTrending: (map['isTrending'] as bool?) ?? false,
      returnPolicy: (map['returnPolicy'] as String?) ??
          'استرجاع أو استبدال مجاني خلال 7 أيام من الاستلام',
    );
  }

  Map<String, dynamic> toMap() => {
        'merchantId': merchantId,
        'storeId': storeId,
        'storeName': storeName,
        'titleAr': titleAr,
        'titleEn': titleEn,
        'description': description,
        'categoryId': categoryId,
        'subCategory': subCategory,
        'brand': brand,
        'sku': sku,
        'priceIqd': priceIqd,
        'originalPriceIqd': originalPriceIqd,
        'stock': stock,
        'imageUrls': imageUrls,
        'variants': variants.map((v) => v.toMap()).toList(),
        'specifications': specifications,
        'rating': rating,
        'reviewsCount': reviewsCount,
        'salesCount': salesCount,
        'status': status.value,
        'isFeatured': isFeatured,
        'isTrending': isTrending,
        'returnPolicy': returnPolicy,
      };
}
