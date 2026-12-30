import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';

class CartLineItem {
  final ProductModel product;
  final ProductVariant? selectedVariant;
  final int quantity;

  const CartLineItem({
    required this.product,
    this.selectedVariant,
    required this.quantity,
  });

  String get key => '${product.id}_${selectedVariant?.id ?? 'base'}';
  int get unitPriceIqd => selectedVariant?.priceIqd ?? product.priceIqd;
  int get availableStock => selectedVariant?.stock ?? product.stock;
  int get lineTotalIqd => unitPriceIqd * quantity;
  String? get variantLabel {
    if (selectedVariant == null) return null;
    final parts = <String>[];
    if (selectedVariant!.size != null) parts.add(selectedVariant!.size!);
    if (selectedVariant!.colorName != null) parts.add(selectedVariant!.colorName!);
    return parts.isEmpty ? null : parts.join(' • ');
  }

  CartLineItem copyWith({int? quantity}) => CartLineItem(
        product: product,
        selectedVariant: selectedVariant,
        quantity: quantity ?? this.quantity,
      );
}

class CustomerStoreState {
  final bool isLoading;
  final String? error;
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final List<StoreModel> stores;
  final List<CartLineItem> cart;
  final Set<String> wishlistIds;
  final List<ProductModel> recentlyViewed;
  final List<AddressModel> addresses;
  final String? selectedAddressId;
  final List<OrderModel> orders;
  final CouponModel? appliedCoupon;
  final KuGovernorate selectedGovernorate;
  final bool isExpressDelivery;
  final ThemeMode themeMode;

  const CustomerStoreState({
    this.isLoading = false,
    this.error,
    this.products = const [],
    this.categories = const [],
    this.stores = const [],
    this.cart = const [],
    this.wishlistIds = const {},
    this.recentlyViewed = const [],
    this.addresses = const [],
    this.selectedAddressId,
    this.orders = const [],
    this.appliedCoupon,
    required this.selectedGovernorate,
    this.isExpressDelivery = false,
    this.themeMode = ThemeMode.light,
  });

  int get cartCount => cart.fold<int>(0, (s, item) => s + item.quantity);
  int get subtotalIqd => cart.fold<int>(0, (s, item) => s + item.lineTotalIqd);
  int get shippingIqd => cart.isEmpty
      ? 0
      : (isExpressDelivery
          ? selectedGovernorate.expressShippingIqd
          : selectedGovernorate.standardShippingIqd);
  int get discountIqd => appliedCoupon?.calculateDiscount(subtotalIqd) ?? 0;
  int get totalIqd => (subtotalIqd + shippingIqd - discountIqd).clamp(0, 999999999);

  AddressModel? get selectedAddress {
    if (addresses.isEmpty) return null;
    return addresses.firstWhere(
      (a) => a.id == selectedAddressId,
      orElse: () => addresses.first,
    );
  }

  CustomerStoreState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    List<StoreModel>? stores,
    List<CartLineItem>? cart,
    Set<String>? wishlistIds,
    List<ProductModel>? recentlyViewed,
    List<AddressModel>? addresses,
    String? selectedAddressId,
    List<OrderModel>? orders,
    CouponModel? appliedCoupon,
    bool clearCoupon = false,
    KuGovernorate? selectedGovernorate,
    bool? isExpressDelivery,
    ThemeMode? themeMode,
  }) {
    return CustomerStoreState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      products: products ?? this.products,
      categories: categories ?? this.categories,
      stores: stores ?? this.stores,
      cart: cart ?? this.cart,
      wishlistIds: wishlistIds ?? this.wishlistIds,
      recentlyViewed: recentlyViewed ?? this.recentlyViewed,
      addresses: addresses ?? this.addresses,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      orders: orders ?? this.orders,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      selectedGovernorate: selectedGovernorate ?? this.selectedGovernorate,
      isExpressDelivery: isExpressDelivery ?? this.isExpressDelivery,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class CustomerStoreNotifier extends StateNotifier<CustomerStoreState> {
  final KuCatalogRepository _catalogRepo;
  final KuOrderRepository _orderRepo;
  final Ref _ref;

  CustomerStoreNotifier(this._catalogRepo, this._orderRepo, this._ref)
      : super(
          CustomerStoreState(
            selectedGovernorate: kKuIraqGovernorates.first,
          ),
        ) {
    loadCatalog();
  }

  Future<void> loadCatalog() async {
    if (!KuFirebaseClient.isInitialized) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _catalogRepo.fetchPublishedProducts(limit: 30),
        _catalogRepo.fetchCategories(),
        _catalogRepo.fetchActiveStores(limit: 16),
      ]);
      state = state.copyWith(
        isLoading: false,
        products: results[0] as List<ProductModel>,
        categories: results[1] as List<CategoryModel>,
        stores: results[2] as List<StoreModel>,
      );
      await loadUserCommerceData();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'تعذر تحميل البيانات من السيرفر حالياً، يرجى إعادة المحاولة.',
      );
    }
  }

  Future<void> loadUserCommerceData() async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null || !KuFirebaseClient.isInitialized) return;
    try {
      final db = KuFirebaseClient.firestore;
      final orders = await _orderRepo.fetchCustomerOrders(user.uid);
      final addrSnap = await db
          .collection('addresses')
          .where('userId', isEqualTo: user.uid)
          .limit(20)
          .get();
      final addresses =
          addrSnap.docs.map((d) => AddressModel.fromMap(d.id, d.data())).toList();

      final wishDoc = await db.collection('wishlists').doc(user.uid).get();
      final wishIds = Set<String>.from(
        (wishDoc.data()?['productIds'] as List<dynamic>?) ?? const [],
      );

      state = state.copyWith(
        orders: orders,
        addresses: addresses,
        selectedAddressId:
            addresses.isNotEmpty ? addresses.first.id : state.selectedAddressId,
        wishlistIds: wishIds,
      );
    } catch (_) {
      // Non-fatal: keep UI responsive
    }
  }

  void setGovernorate(KuGovernorate gov) {
    state = state.copyWith(selectedGovernorate: gov);
  }

  void setDeliverySpeed({required bool express}) {
    state = state.copyWith(isExpressDelivery: express);
  }

  void toggleThemeMode() {
    state = state.copyWith(
      themeMode: state.themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light,
    );
  }

  void recordRecentlyViewed(ProductModel product) {
    final updated = List<ProductModel>.from(state.recentlyViewed)
      ..removeWhere((p) => p.id == product.id)
      ..insert(0, product);
    if (updated.length > 10) updated.removeLast();
    state = state.copyWith(recentlyViewed: updated);
  }

  String? addToCart(ProductModel product, {ProductVariant? variant, int qty = 1}) {
    final maxStock = variant?.stock ?? product.stock;
    if (maxStock <= 0) {
      return 'هذا المنتج غير متوفر حالياً في المخزون';
    }
    final key = '${product.id}_${variant?.id ?? 'base'}';
    final updated = List<CartLineItem>.from(state.cart);
    final idx = updated.indexWhere((i) => i.key == key);
    if (idx >= 0) {
      final newQty = updated[idx].quantity + qty;
      if (newQty > maxStock) {
        return 'الكمية المتاحة في المخزون هي $maxStock فقط';
      }
      updated[idx] = updated[idx].copyWith(quantity: newQty);
    } else {
      updated.add(
        CartLineItem(
          product: product,
          selectedVariant: variant,
          quantity: qty.clamp(1, maxStock),
        ),
      );
    }
    state = state.copyWith(cart: updated);
    _persistCart();
    return null;
  }

  void updateCartQty(String lineKey, int delta) {
    final updated = List<CartLineItem>.from(state.cart);
    final idx = updated.indexWhere((i) => i.key == lineKey);
    if (idx < 0) return;
    final nextQty = updated[idx].quantity + delta;
    if (nextQty <= 0) {
      updated.removeAt(idx);
    } else if (nextQty <= updated[idx].availableStock) {
      updated[idx] = updated[idx].copyWith(quantity: nextQty);
    }
    state = state.copyWith(cart: updated);
    _persistCart();
  }

  void removeCartLine(String lineKey) {
    final updated = state.cart.where((i) => i.key != lineKey).toList();
    state = state.copyWith(cart: updated);
    _persistCart();
  }

  Future<void> toggleWishlist(String productId) async {
    final next = Set<String>.from(state.wishlistIds);
    if (next.contains(productId)) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    state = state.copyWith(wishlistIds: next);

    final user = _ref.read(kuSessionProvider).user;
    if (user != null && KuFirebaseClient.isInitialized) {
      await KuFirebaseClient.firestore
          .collection('wishlists')
          .doc(user.uid)
          .set({'productIds': next.toList(), 'updatedAt': FieldValue.serverTimestamp()});
    }
  }

  Future<bool> applyCouponCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty || !KuFirebaseClient.isInitialized) return false;
    final doc =
        await KuFirebaseClient.firestore.collection('coupons').doc(code).get();
    if (!doc.exists || doc.data() == null) return false;
    final coupon = CouponModel.fromMap(doc.id, doc.data()!);
    if (!coupon.isActive || state.subtotalIqd < coupon.minOrderIqd) return false;
    state = state.copyWith(appliedCoupon: coupon);
    return true;
  }

  void removeCoupon() => state = state.copyWith(clearCoupon: true);

  Future<void> addAddress({
    required String label,
    required String governorate,
    required String district,
    required String nearestLandmark,
    required String phone,
  }) async {
    final user = _ref.read(kuSessionProvider).user;
    final uid = user?.uid ?? 'guest';
    String docId = 'addr_${DateTime.now().millisecondsSinceEpoch}';
    final model = AddressModel(
      id: docId,
      userId: uid,
      label: label,
      governorate: governorate,
      district: district,
      nearestLandmark: nearestLandmark,
      phone: phone,
      isDefault: state.addresses.isEmpty,
    );

    if (user != null && KuFirebaseClient.isInitialized) {
      final refDoc = await KuFirebaseClient.firestore
          .collection('addresses')
          .add({...model.toMap(), 'createdAt': FieldValue.serverTimestamp()});
      docId = refDoc.id;
    }

    final saved = AddressModel(
      id: docId,
      userId: uid,
      label: label,
      governorate: governorate,
      district: district,
      nearestLandmark: nearestLandmark,
      phone: phone,
      isDefault: model.isDefault,
    );
    state = state.copyWith(
      addresses: [saved, ...state.addresses],
      selectedAddressId: saved.id,
    );
  }

  void selectAddress(String id) => state = state.copyWith(selectedAddressId: id);

  Future<OrderModel?> placeCodOrder() async {
    final user = _ref.read(kuSessionProvider).user;
    final address = state.selectedAddress;
    if (user == null || address == null || state.cart.isEmpty) return null;

    final gateway = CashOnDeliveryGateway();
    final orderNum = '#KU-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final payInit = await gateway.initiatePayment(
      orderNumber: orderNum,
      amountIqd: state.totalIqd,
    );

    final firstProduct = state.cart.first.product;
    final items = state.cart
        .map(
          (c) => OrderItemModel(
            productId: c.product.id,
            title: c.product.titleAr,
            variantLabel: c.variantLabel,
            unitPriceIqd: c.unitPriceIqd,
            quantity: c.quantity,
            imageUrl: c.product.imageUrls.isNotEmpty
                ? c.product.imageUrls.first
                : null,
          ),
        )
        .toList();

    final order = OrderModel(
      id: '',
      orderNumber: orderNum,
      customerId: user.uid,
      customerName: user.fullName,
      customerPhone: address.phone,
      merchantId: firstProduct.merchantId,
      storeName: firstProduct.storeName,
      items: items,
      governorate: address.governorate,
      deliveryAddress: address.formatted,
      paymentMethod: payInit.methodId,
      paymentStatus: payInit.paymentStatus,
      subtotalIqd: state.subtotalIqd,
      shippingIqd: state.shippingIqd,
      discountIqd: state.discountIqd,
      totalIqd: state.totalIqd,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
    );

    final refDoc = await KuFirebaseClient.firestore.collection('orders').add({
      ...order.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    final savedOrder = OrderModel.fromMap(refDoc.id, order.toMap());
    state = state.copyWith(
      orders: [savedOrder, ...state.orders],
      cart: const [],
      clearCoupon: true,
    );
    _persistCart();
    return savedOrder;
  }

  Future<void> cancelOrder(OrderModel order, String reason) async {
    await _orderRepo.transitionOrderStatus(
      order: order,
      nextStatus: OrderStatus.cancelled,
      reason: reason,
    );
    final updated = state.orders.map((o) {
      if (o.id == order.id) {
        return OrderModel.fromMap(o.id, {
          ...o.toMap(),
          'status': OrderStatus.cancelled.value,
          'rejectionOrCancelReason': reason,
        });
      }
      return o;
    }).toList();
    state = state.copyWith(orders: updated);
  }

  Future<void> _persistCart() async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null || !KuFirebaseClient.isInitialized) return;
    await KuFirebaseClient.firestore.collection('carts').doc(user.uid).set({
      'items': state.cart
          .map((c) => {
                'productId': c.product.id,
                'variantId': c.selectedVariant?.id,
                'quantity': c.quantity,
              })
          .toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

final kuCatalogRepoProvider =
    Provider<KuCatalogRepository>((ref) => KuCatalogRepository());

final kuOrderRepoProvider =
    Provider<KuOrderRepository>((ref) => KuOrderRepository());

final customerStoreProvider =
    StateNotifierProvider<CustomerStoreNotifier, CustomerStoreState>(
  (ref) => CustomerStoreNotifier(
    ref.watch(kuCatalogRepoProvider),
    ref.watch(kuOrderRepoProvider),
    ref,
  ),
);
