import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';

class MerchantWorkspaceState {
  final bool isLoading;
  final String? error;
  final StoreModel? store;
  final List<ProductModel> products;
  final List<OrderModel> orders;
  final List<PayoutRequestModel> payouts;
  final ThemeMode themeMode;

  const MerchantWorkspaceState({
    this.isLoading = false,
    this.error,
    this.store,
    this.products = const [],
    this.orders = const [],
    this.payouts = const [],
    this.themeMode = ThemeMode.light,
  });

  int get totalSalesIqd => orders
      .where((o) => o.status != OrderStatus.cancelled && o.status != OrderStatus.refunded)
      .fold<int>(0, (s, o) => s + o.subtotalIqd);

  int get totalCommissionIqd {
    final rate = store?.commissionRate ?? 0.08;
    return (totalSalesIqd * rate).round();
  }

  int get estimatedNetEarningsIqd =>
      (totalSalesIqd - totalCommissionIqd).clamp(0, 999999999);

  int get pendingOrdersCount =>
      orders.where((o) => o.status == OrderStatus.pending).length;
  int get completedOrdersCount =>
      orders.where((o) => o.status == OrderStatus.delivered).length;
  int get cancelledOrdersCount => orders
      .where((o) => o.status == OrderStatus.cancelled || o.status == OrderStatus.refunded)
      .length;

  List<ProductModel> get lowStockProducts =>
      products.where((p) => p.stock <= 5).toList();

  MerchantWorkspaceState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    StoreModel? store,
    List<ProductModel>? products,
    List<OrderModel>? orders,
    List<PayoutRequestModel>? payouts,
    ThemeMode? themeMode,
  }) {
    return MerchantWorkspaceState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      store: store ?? this.store,
      products: products ?? this.products,
      orders: orders ?? this.orders,
      payouts: payouts ?? this.payouts,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class MerchantWorkspaceNotifier extends StateNotifier<MerchantWorkspaceState> {
  final KuOrderRepository _orderRepo;
  final Ref _ref;

  MerchantWorkspaceNotifier(this._orderRepo, this._ref)
      : super(const MerchantWorkspaceState()) {
    _ref.listen<KuSessionState>(kuSessionProvider, (prev, next) {
      if (next.user != null && next.user?.uid != prev?.user?.uid) {
        loadMerchantData();
      } else if (next.user == null && prev?.user != null) {
        state = const MerchantWorkspaceState();
      }
    });
    if (_ref.read(kuSessionProvider).user != null) {
      loadMerchantData();
    }
  }

  Future<void> loadMerchantData() async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null || !KuFirebaseClient.isInitialized) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final db = KuFirebaseClient.firestore;
      final storeDoc = await db.collection('stores').doc(user.uid).get();
      final store = storeDoc.exists && storeDoc.data() != null
          ? StoreModel.fromMap(storeDoc.id, storeDoc.data()!)
          : null;

      List<ProductModel> products = state.products;
      try {
        final prodSnap = await db
            .collection('products')
            .where('merchantId', isEqualTo: user.uid)
            .limit(60)
            .get();
        products = prodSnap.docs
            .map((d) => ProductModel.fromMap(d.id, d.data()))
            .toList();
      } catch (_) {}

      List<OrderModel> orders = state.orders;
      try {
        orders = await _orderRepo.fetchMerchantOrders(user.uid);
      } catch (_) {}

      List<PayoutRequestModel> payouts = state.payouts;
      try {
        final payoutSnap = await db
            .collection('payout_requests')
            .where('merchantId', isEqualTo: user.uid)
            .limit(25)
            .get();
        payouts = payoutSnap.docs
            .map((d) => PayoutRequestModel.fromMap(d.id, d.data()))
            .toList();
      } catch (_) {}

      state = state.copyWith(
        isLoading: false,
        store: store,
        products: products,
        orders: orders,
        payouts: payouts,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'تعذر تحميل بيانات المتجر من السيرفر حالياً.',
      );
    }
  }

  /// Submits merchant onboarding & store registration (always starts as `pending` for Admin approval).
  Future<void> submitMerchantApplication({
    required String nameAr,
    required String nameEn,
    required String description,
    required String governorate,
    required String address,
    required String phone,
    required String businessLicenseRef,
  }) async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null || !KuFirebaseClient.isInitialized) return;
    final db = KuFirebaseClient.firestore;

    final merchantPublicId = KuIdGenerator.merchantId();
    final store = StoreModel(
      id: user.uid,
      publicId: merchantPublicId,
      merchantId: user.uid,
      nameAr: nameAr.trim(),
      nameEn: nameEn.trim(),
      description: description.trim(),
      governorate: governorate,
      address: address.trim(),
      phone: phone.trim(),
      approvalStatus: MerchantApprovalStatus.pending,
      isActive: false,
    );

    await db.collection('merchants').doc(user.uid).set({
      'uid': user.uid,
      'publicId': merchantPublicId,
      'storeNameAr': store.nameAr,
      'businessLicenseRef': businessLicenseRef.trim(),
      'approvalStatus': MerchantApprovalStatus.pending.value,
      'isSuspended': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await db.collection('stores').doc(user.uid).set({
      ...store.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    state = state.copyWith(store: store);
  }

  Future<void> saveProduct({
    String? existingId,
    required String titleAr,
    required String titleEn,
    required String description,
    required String categoryId,
    required String brand,
    required String sku,
    required int priceIqd,
    int? originalPriceIqd,
    required int stock,
    required List<String> imageUrls,
    required bool submitForReview,
  }) async {
    final user = _ref.read(kuSessionProvider).user;
    final store = state.store;
    if (user == null || store == null || !KuFirebaseClient.isInitialized) return;

    final db = KuFirebaseClient.firestore;
    final status =
        submitForReview ? ProductStatus.pendingReview : ProductStatus.draft;

    final model = ProductModel(
      id: existingId ?? '',
      merchantId: user.uid,
      storeId: store.id,
      storeName: store.nameAr,
      titleAr: titleAr.trim(),
      titleEn: titleEn.trim(),
      description: description.trim(),
      categoryId: categoryId,
      subCategory: '',
      brand: brand.trim(),
      sku: sku.trim(),
      priceIqd: priceIqd,
      originalPriceIqd: originalPriceIqd,
      stock: stock,
      imageUrls: imageUrls,
      status: status,
    );

    if (existingId != null && existingId.isNotEmpty) {
      await db.collection('products').doc(existingId).update({
        ...model.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await db.collection('products').add({
        ...model.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await loadMerchantData();
  }

  Future<void> adjustStock(ProductModel product, int newStock) async {
    if (newStock < 0 || !KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore
        .collection('products')
        .doc(product.id)
        .update({
      'stock': newStock,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await loadMerchantData();
  }

  Future<void> deleteProduct(String productId) async {
    if (!KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore.collection('products').doc(productId).delete();
    await loadMerchantData();
  }

  Future<void> updateOrderStatus(
    OrderModel order,
    OrderStatus nextStatus, {
    String? reason,
  }) async {
    await _orderRepo.transitionOrderStatus(
      order: order,
      nextStatus: nextStatus,
      reason: reason,
    );
    await loadMerchantData();
  }

  Future<void> requestPayout({
    required int amountIqd,
    required String method,
    required String accountRef,
  }) async {
    final user = _ref.read(kuSessionProvider).user;
    final store = state.store;
    if (user == null || store == null || !KuFirebaseClient.isInitialized) return;
    if (amountIqd <= 0 || amountIqd > state.estimatedNetEarningsIqd) return;

    await KuFirebaseClient.firestore.collection('payout_requests').add({
      'merchantId': user.uid,
      'storeName': store.nameAr,
      'amountIqd': amountIqd,
      'payoutMethod': method,
      'accountRef': accountRef.trim(),
      'status': 'pending',
      'createdAtIso': DateTime.now().toIso8601String(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    await loadMerchantData();
  }

  void toggleThemeMode() {
    state = state.copyWith(
      themeMode:
          state.themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
    );
  }
}

final merchantOrderRepoProvider =
    Provider<KuOrderRepository>((ref) => KuOrderRepository());

final merchantWorkspaceProvider =
    StateNotifierProvider<MerchantWorkspaceNotifier, MerchantWorkspaceState>(
  (ref) => MerchantWorkspaceNotifier(ref.watch(merchantOrderRepoProvider), ref),
);
