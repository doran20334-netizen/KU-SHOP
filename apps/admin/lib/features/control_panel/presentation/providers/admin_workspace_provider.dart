import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';

class AdminWorkspaceState {
  final bool isLoading;
  final String? error;
  final List<KuUser> users;
  final List<StoreModel> stores;
  final List<ProductModel> products;
  final List<OrderModel> orders;
  final List<PayoutRequestModel> payouts;
  final List<CouponModel> coupons;
  final List<SupportTicketModel> supportTickets;
  final double platformCommissionRate;
  final ThemeMode themeMode;

  const AdminWorkspaceState({
    this.isLoading = false,
    this.error,
    this.users = const [],
    this.stores = const [],
    this.products = const [],
    this.orders = const [],
    this.payouts = const [],
    this.coupons = const [],
    this.supportTickets = const [],
    this.platformCommissionRate = 0.08,
    this.themeMode = ThemeMode.light,
  });

  int get totalCustomers =>
      users.where((u) => u.role == KuUserRole.customer).length;
  int get totalMerchants =>
      users.where((u) => u.role == KuUserRole.merchant).length;
  int get pendingMerchantApprovals => stores
      .where((s) => s.approvalStatus == MerchantApprovalStatus.pending)
      .length;
  int get activeStoresCount => stores.where((s) => s.isActive).length;
  int get pendingProductReviews =>
      products.where((p) => p.status == ProductStatus.pendingReview).length;

  int get grossRevenueIqd => orders
      .where((o) =>
          o.status != OrderStatus.cancelled && o.status != OrderStatus.refunded)
      .fold<int>(0, (s, o) => s + o.totalIqd);

  int get platformCommissionIqd =>
      (grossRevenueIqd * platformCommissionRate).round();

  AdminWorkspaceState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<KuUser>? users,
    List<StoreModel>? stores,
    List<ProductModel>? products,
    List<OrderModel>? orders,
    List<PayoutRequestModel>? payouts,
    List<CouponModel>? coupons,
    List<SupportTicketModel>? supportTickets,
    double? platformCommissionRate,
    ThemeMode? themeMode,
  }) {
    return AdminWorkspaceState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      users: users ?? this.users,
      stores: stores ?? this.stores,
      products: products ?? this.products,
      orders: orders ?? this.orders,
      payouts: payouts ?? this.payouts,
      coupons: coupons ?? this.coupons,
      supportTickets: supportTickets ?? this.supportTickets,
      platformCommissionRate:
          platformCommissionRate ?? this.platformCommissionRate,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class AdminWorkspaceNotifier extends StateNotifier<AdminWorkspaceState> {
  final Ref _ref;

  AdminWorkspaceNotifier(this._ref) : super(const AdminWorkspaceState()) {
    _ref.listen<KuSessionState>(kuSessionProvider, (prev, next) {
      if (next.user != null &&
          next.user?.uid != prev?.user?.uid &&
          next.hasAnyRole({KuUserRole.admin, KuUserRole.superAdmin})) {
        loadPlatformData();
      } else if (next.user == null && prev?.user != null) {
        state = const AdminWorkspaceState();
      }
    });
    final initial = _ref.read(kuSessionProvider);
    if (initial.hasAnyRole({KuUserRole.admin, KuUserRole.superAdmin})) {
      loadPlatformData();
    }
  }

  Future<void> loadPlatformData() async {
    if (!KuFirebaseClient.isInitialized) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final db = KuFirebaseClient.firestore;
      final results = await Future.wait([
        db.collection('users').limit(100).get(),
        db.collection('stores').limit(100).get(),
        db.collection('products').limit(100).get(),
        db.collection('orders').limit(100).get(),
        db.collection('payout_requests').limit(50).get(),
        db.collection('platform_settings').doc('global').get(),
      ]);

      final users = (results[0] as QuerySnapshot<Map<String, dynamic>>)
          .docs
          .map((d) => KuUser.fromMap(d.id, d.data()))
          .toList();
      final stores = (results[1] as QuerySnapshot<Map<String, dynamic>>)
          .docs
          .map((d) => StoreModel.fromMap(d.id, d.data()))
          .toList();
      final products = (results[2] as QuerySnapshot<Map<String, dynamic>>)
          .docs
          .map((d) => ProductModel.fromMap(d.id, d.data()))
          .toList();
      final orders = (results[3] as QuerySnapshot<Map<String, dynamic>>)
          .docs
          .map((d) => OrderModel.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final payouts = (results[4] as QuerySnapshot<Map<String, dynamic>>)
          .docs
          .map((d) => PayoutRequestModel.fromMap(d.id, d.data()))
          .toList();
      final settingsDoc = results[5] as DocumentSnapshot<Map<String, dynamic>>;
      final rate =
          ((settingsDoc.data()?['commissionRate'] as num?) ?? 0.08).toDouble();

      List<CouponModel> coupons = state.coupons;
      try {
        final cSnap = await db.collection('coupons').limit(40).get();
        coupons = cSnap.docs
            .map((d) => CouponModel.fromMap(d.id, d.data()))
            .toList();
      } catch (_) {}

      List<SupportTicketModel> tickets = state.supportTickets;
      try {
        final tSnap = await db.collection('support_tickets').limit(50).get();
        tickets = tSnap.docs
            .map((d) => SupportTicketModel.fromMap(d.id, d.data()))
            .toList();
      } catch (_) {}

      state = state.copyWith(
        isLoading: false,
        users: users,
        stores: stores,
        products: products,
        orders: orders,
        payouts: payouts,
        coupons: coupons,
        supportTickets: tickets,
        platformCommissionRate: rate,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error:
            'تعذر تحميل بيانات لوحة الإدارة، يرجى التحقق من الصلاحيات والمحاولة مجدداً.',
      );
    }
  }

  Future<void> toggleUserSuspension(KuUser user) async {
    if (!KuFirebaseClient.isInitialized) return;
    final nextStatus = user.isSuspended ? 'active' : 'suspended';
    await KuFirebaseClient.firestore.collection('users').doc(user.uid).update({
      'status': nextStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadPlatformData();
  }

  Future<void> approveStore(StoreModel store) async {
    if (!KuFirebaseClient.isInitialized) return;
    final db = KuFirebaseClient.firestore;
    final userSnap = await db.collection('users').doc(store.merchantId).get();
    final currentRole =
        KuUserRole.fromString(userSnap.data()?['role'] as String?);

    final batch = db.batch();
    batch.update(db.collection('stores').doc(store.id), {
      'approvalStatus': MerchantApprovalStatus.approved.value,
      'isActive': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      db.collection('merchants').doc(store.merchantId),
      {
        'approvalStatus': MerchantApprovalStatus.approved.value,
        'isSuspended': false,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    if (!currentRole.isAdminLevel) {
      batch.update(db.collection('users').doc(store.merchantId), {
        'role': KuUserRole.merchant.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
    await loadPlatformData();
  }

  Future<void> rejectOrSuspendStore(
    StoreModel store,
    MerchantApprovalStatus nextStatus,
  ) async {
    if (!KuFirebaseClient.isInitialized) return;
    final db = KuFirebaseClient.firestore;
    await db.collection('stores').doc(store.id).update({
      'approvalStatus': nextStatus.value,
      'isActive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadPlatformData();
  }

  Future<void> moderateProduct(String productId, ProductStatus nextStatus) async {
    if (!KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore
        .collection('products')
        .doc(productId)
        .update({
      'status': nextStatus.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadPlatformData();
  }

  Future<void> deleteProduct(String productId) async {
    if (!KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore
        .collection('products')
        .doc(productId)
        .delete();
    await loadPlatformData();
  }

  Future<void> createProduct({
    required StoreModel store,
    required String titleAr,
    required String titleEn,
    required String description,
    required String categoryId,
    required String brand,
    required int priceIqd,
    int? originalPriceIqd,
    required int stock,
    required String sku,
    List<String> imageUrls = const [],
  }) async {
    if (!KuFirebaseClient.isInitialized) return;
    final db = KuFirebaseClient.firestore;
    final doc = db.collection('products').doc();
    final product = ProductModel(
      id: doc.id,
      storeId: store.id,
      merchantId: store.merchantId,
      storeName: store.nameAr,
      titleAr: titleAr.trim(),
      titleEn: titleEn.trim().isEmpty ? titleAr.trim() : titleEn.trim(),
      description: description.trim(),
      categoryId: categoryId,
      subCategory: categoryId,
      brand: brand.trim(),
      priceIqd: priceIqd,
      originalPriceIqd:
          (originalPriceIqd != null && originalPriceIqd > priceIqd)
              ? originalPriceIqd
              : null,
      stock: stock,
      sku: sku.trim().isEmpty
          ? 'KU-${doc.id.substring(0, 6).toUpperCase()}'
          : sku.trim(),
      imageUrls: imageUrls,
      status: ProductStatus.published,
    );
    await doc.set({
      ...product.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadPlatformData();
  }

  Future<void> createCoupon({
    required String code,
    required String titleAr,
    int? percentDiscount,
    int? flatDiscountIqd,
    required int minOrderIqd,
  }) async {
    if (!KuFirebaseClient.isInitialized) return;
    final normalizedCode = code.trim().toUpperCase();
    if (normalizedCode.isEmpty) return;
    final coupon = CouponModel(
      code: normalizedCode,
      titleAr: titleAr.trim(),
      titleEn: titleAr.trim(),
      percentDiscount: percentDiscount,
      flatDiscountIqd: flatDiscountIqd,
      minOrderIqd: minOrderIqd,
      isActive: true,
    );
    await KuFirebaseClient.firestore
        .collection('coupons')
        .doc(normalizedCode)
        .set({
      ...coupon.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadPlatformData();
  }

  Future<void> deleteCoupon(String code) async {
    if (!KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore.collection('coupons').doc(code).delete();
    await loadPlatformData();
  }

  Future<void> resolveSupportTicket(String ticketId) async {
    if (!KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore
        .collection('support_tickets')
        .doc(ticketId)
        .update({
      'status': 'resolved',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadPlatformData();
  }

  Future<void> updatePayoutStatus(String payoutId, String status) async {
    if (!KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore
        .collection('payout_requests')
        .doc(payoutId)
        .update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadPlatformData();
  }

  Future<void> updateCommissionRate(double newRate) async {
    if (!KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore
        .collection('platform_settings')
        .doc('global')
        .set({
      'commissionRate': newRate,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    state = state.copyWith(platformCommissionRate: newRate);
  }

  void toggleThemeMode() {
    state = state.copyWith(
      themeMode:
          state.themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
    );
  }
}

final adminWorkspaceProvider =
    StateNotifierProvider<AdminWorkspaceNotifier, AdminWorkspaceState>(
  (ref) => AdminWorkspaceNotifier(ref),
);
