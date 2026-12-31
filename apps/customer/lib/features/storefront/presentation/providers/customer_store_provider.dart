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
    if (selectedVariant!.colorName != null) {
      parts.add(selectedVariant!.colorName!);
    }
    return parts.isEmpty ? null : parts.join(' • ');
  }

  CartLineItem copyWith({int? quantity}) => CartLineItem(
        product: product,
        selectedVariant: selectedVariant,
        quantity: quantity ?? this.quantity,
      );
}

class DiscoveryPreFilter {
  final String? categoryId;
  final String? storeId;
  final bool onlyDeals;
  final String query;

  const DiscoveryPreFilter({
    this.categoryId,
    this.storeId,
    this.onlyDeals = false,
    this.query = '',
  });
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
  final List<SupportTicketModel> supportTickets;
  final Map<String, List<ReviewModel>> reviewsByProduct;
  final CouponModel? appliedCoupon;
  final KuGovernorate selectedGovernorate;
  final bool isExpressDelivery;
  final ThemeMode themeMode;
  final DiscoveryPreFilter discoveryFilter;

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
    this.supportTickets = const [],
    this.reviewsByProduct = const {},
    this.appliedCoupon,
    required this.selectedGovernorate,
    this.isExpressDelivery = false,
    this.themeMode = ThemeMode.light,
    this.discoveryFilter = const DiscoveryPreFilter(),
  });

  int get cartCount => cart.fold<int>(0, (s, item) => s + item.quantity);
  int get subtotalIqd => cart.fold<int>(0, (s, item) => s + item.lineTotalIqd);
  int get shippingIqd => cart.isEmpty
      ? 0
      : (isExpressDelivery
          ? selectedGovernorate.expressShippingIqd
          : selectedGovernorate.standardShippingIqd);
  int get discountIqd => appliedCoupon?.calculateDiscount(subtotalIqd) ?? 0;
  int get totalIqd =>
      (subtotalIqd + shippingIqd - discountIqd).clamp(0, 999999999);

  AddressModel? get selectedAddress {
    if (addresses.isEmpty) return null;
    return addresses.firstWhere(
      (a) => a.id == selectedAddressId,
      orElse: () => addresses.firstWhere(
        (a) => a.isDefault,
        orElse: () => addresses.first,
      ),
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
    bool clearSelectedAddress = false,
    List<OrderModel>? orders,
    List<SupportTicketModel>? supportTickets,
    Map<String, List<ReviewModel>>? reviewsByProduct,
    CouponModel? appliedCoupon,
    bool clearCoupon = false,
    KuGovernorate? selectedGovernorate,
    bool? isExpressDelivery,
    ThemeMode? themeMode,
    DiscoveryPreFilter? discoveryFilter,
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
      selectedAddressId: clearSelectedAddress
          ? null
          : (selectedAddressId ?? this.selectedAddressId),
      orders: orders ?? this.orders,
      supportTickets: supportTickets ?? this.supportTickets,
      reviewsByProduct: reviewsByProduct ?? this.reviewsByProduct,
      appliedCoupon:
          clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      selectedGovernorate: selectedGovernorate ?? this.selectedGovernorate,
      isExpressDelivery: isExpressDelivery ?? this.isExpressDelivery,
      themeMode: themeMode ?? this.themeMode,
      discoveryFilter: discoveryFilter ?? this.discoveryFilter,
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
    _listenToAuthSession();
    loadCatalog();
  }

  void _listenToAuthSession() {
    _ref.listen<KuSessionState>(kuSessionProvider, (prev, next) {
      final prevUid = prev?.user?.uid;
      final nextUser = next.user;
      if (nextUser != null && nextUser.uid != prevUid) {
        final matchedGov = kKuIraqGovernorates.firstWhere(
          (g) => g.id == nextUser.defaultGovernorate,
          orElse: () => state.selectedGovernorate,
        );
        state = state.copyWith(selectedGovernorate: matchedGov);
        loadUserCommerceData();
      } else if (nextUser == null && prevUid != null) {
        // Clear user-private data upon sign-out
        state = state.copyWith(
          orders: const [],
          addresses: const [],
          clearSelectedAddress: true,
          wishlistIds: const {},
          supportTickets: const [],
          clearCoupon: true,
        );
      }
    });
  }

  Future<void> loadCatalog() async {
    if (!KuFirebaseClient.isInitialized) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _catalogRepo.fetchPublishedProducts(limit: 40),
        _catalogRepo.fetchCategories(),
        _catalogRepo.fetchActiveStores(limit: 20),
      ]);
      state = state.copyWith(
        isLoading: false,
        products: results[0] as List<ProductModel>,
        categories: results[1] as List<CategoryModel>,
        stores: results[2] as List<StoreModel>,
      );
      await loadUserCommerceData();
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'تعذر تحميل البيانات من السيرفر حالياً، يرجى إعادة المحاولة.',
      );
    }
  }

  Future<void> loadUserCommerceData() async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null || !KuFirebaseClient.isInitialized) return;
    final db = KuFirebaseClient.firestore;

    // Isolate each collection fetch so a single failure never blocks others.
    List<OrderModel> orders = state.orders;
    try {
      orders = await _orderRepo.fetchCustomerOrders(user.uid);
    } catch (_) {}

    List<AddressModel> addresses = state.addresses;
    try {
      final addrSnap = await db
          .collection('addresses')
          .where('userId', isEqualTo: user.uid)
          .limit(20)
          .get();
      addresses = addrSnap.docs
          .map((d) => AddressModel.fromMap(d.id, d.data()))
          .toList();
    } catch (_) {}

    Set<String> wishIds = state.wishlistIds;
    try {
      final wishDoc = await db.collection('wishlists').doc(user.uid).get();
      if (wishDoc.exists) {
        wishIds = Set<String>.from(
          (wishDoc.data()?['productIds'] as List<dynamic>?) ?? const [],
        );
      }
    } catch (_) {}

    List<CartLineItem> mergedCart = List<CartLineItem>.from(state.cart);
    if (state.products.isNotEmpty) {
      try {
        final cartDoc = await db.collection('carts').doc(user.uid).get();
        final rawItems =
            (cartDoc.data()?['items'] as List<dynamic>?) ?? const [];
        if (rawItems.isNotEmpty && mergedCart.isEmpty) {
          for (final entry in rawItems) {
            if (entry is! Map) continue;
            final pid = entry['productId'] as String?;
            final vid = entry['variantId'] as String?;
            final qty = ((entry['quantity'] as num?) ?? 1).toInt();
            final prod = state.products
                .cast<ProductModel?>()
                .firstWhere((p) => p?.id == pid, orElse: () => null);
            if (prod == null || !prod.isInStock) continue;
            final variant = vid == null
                ? null
                : prod.variants
                    .cast<ProductVariant?>()
                    .firstWhere((v) => v?.id == vid, orElse: () => null);
            final maxStock = variant?.stock ?? prod.stock;
            if (maxStock <= 0) continue;
            mergedCart.add(
              CartLineItem(
                product: prod,
                selectedVariant: variant,
                quantity: qty.clamp(1, maxStock),
              ),
            );
          }
        }
      } catch (_) {}
    }

    List<SupportTicketModel> tickets = state.supportTickets;
    try {
      final tSnap = await db
          .collection('support_tickets')
          .where('userId', isEqualTo: user.uid)
          .limit(20)
          .get();
      tickets = tSnap.docs
          .map((d) => SupportTicketModel.fromMap(d.id, d.data()))
          .toList();
    } catch (_) {}

    final defaultAddr = addresses.isEmpty
        ? null
        : addresses.firstWhere((a) => a.isDefault,
            orElse: () => addresses.first);

    state = state.copyWith(
      orders: orders,
      addresses: addresses,
      selectedAddressId: state.selectedAddressId ?? defaultAddr?.id,
      wishlistIds: wishIds,
      cart: mergedCart,
      supportTickets: tickets,
    );
  }

  void setDiscoveryFilter({
    String? categoryId,
    String? storeId,
    bool onlyDeals = false,
    String query = '',
  }) {
    state = state.copyWith(
      discoveryFilter: DiscoveryPreFilter(
        categoryId: categoryId,
        storeId: storeId,
        onlyDeals: onlyDeals,
        query: query,
      ),
    );
  }

  void clearDiscoveryFilter() {
    state = state.copyWith(discoveryFilter: const DiscoveryPreFilter());
  }

  void setGovernorate(KuGovernorate gov) {
    state = state.copyWith(selectedGovernorate: gov);
  }

  void setDeliverySpeed({required bool express}) {
    state = state.copyWith(isExpressDelivery: express);
  }

  void toggleThemeMode() {
    state = state.copyWith(
      themeMode:
          state.themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
    );
  }

  void recordRecentlyViewed(ProductModel product) {
    final updated = List<ProductModel>.from(state.recentlyViewed)
      ..removeWhere((p) => p.id == product.id)
      ..insert(0, product);
    if (updated.length > 10) updated.removeLast();
    state = state.copyWith(recentlyViewed: updated);
  }

  void clearRecentlyViewed() {
    state = state.copyWith(recentlyViewed: const []);
  }

  String? addToCart(
    ProductModel product, {
    ProductVariant? variant,
    int qty = 1,
  }) {
    final activeVariant =
        variant ?? (product.variants.isNotEmpty ? product.variants.first : null);
    final maxStock = activeVariant?.stock ?? product.stock;
    if (maxStock <= 0) {
      return 'هذا المنتج غير متوفر حالياً في المخزون';
    }
    final key = '${product.id}_${activeVariant?.id ?? 'base'}';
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
          selectedVariant: activeVariant,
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
    state = state.copyWith(
      cart: updated,
      clearCoupon: updated.isEmpty,
    );
    _persistCart();
  }

  void clearCart() {
    state = state.copyWith(cart: const [], clearCoupon: true);
    _persistCart();
  }

  int reorder(OrderModel order) {
    int added = 0;
    for (final item in order.items) {
      final product = state.products
          .cast<ProductModel?>()
          .firstWhere((p) => p?.id == item.productId, orElse: () => null);
      if (product != null && product.isInStock) {
        final err = addToCart(product, qty: item.quantity);
        if (err == null) added++;
      }
    }
    return added;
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
      try {
        await KuFirebaseClient.firestore
            .collection('wishlists')
            .doc(user.uid)
            .set({
          'productIds': next.toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }
  }

  /// Applies a coupon code. Returns `null` on success, or a localized error message.
  Future<String?> applyCouponWithFeedback(
    String rawCode, {
    required bool isArabic,
  }) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      return isArabic ? 'يرجى إدخال رمز الكوبون أولاً' : 'Enter a coupon code';
    }
    final user = _ref.read(kuSessionProvider).user;
    if (user == null) {
      return isArabic
          ? 'يرجى تسجيل الدخول أولاً لتفعيل كوبونات الخصم'
          : 'Please sign in first to apply promo codes';
    }
    if (!KuFirebaseClient.isInitialized) {
      return isArabic ? 'الخدمة غير متصلة حالياً' : 'Service unavailable';
    }
    try {
      final doc = await KuFirebaseClient.firestore
          .collection('coupons')
          .doc(code)
          .get();
      if (!doc.exists || doc.data() == null) {
        return isArabic
            ? 'رمز الكوبون "$code" غير صحيح'
            : 'Coupon "$code" not found';
      }
      final coupon = CouponModel.fromMap(doc.id, doc.data()!);
      if (!coupon.isActive) {
        return isArabic
            ? 'هذا الكوبون منتهي الصلاحية'
            : 'This coupon is inactive';
      }
      if (state.subtotalIqd < coupon.minOrderIqd) {
        return isArabic
            ? 'الحد الأدنى لتفعيل هذا الكوبون هو ${KuCurrency.format(coupon.minOrderIqd, isArabic: true)}'
            : 'Minimum order for this coupon is ${KuCurrency.format(coupon.minOrderIqd, isArabic: false)}';
      }
      state = state.copyWith(appliedCoupon: coupon);
      return null;
    } catch (_) {
      return isArabic
          ? 'تعذر التحقق من الكوبون حالياً'
          : 'Could not verify coupon right now';
    }
  }

  Future<bool> applyCouponCode(String rawCode) async {
    final err = await applyCouponWithFeedback(rawCode, isArabic: true);
    return err == null;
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
    final normalizedPhone = KuValidators.normalizeIraqPhone(phone);
    String docId = 'addr_${DateTime.now().millisecondsSinceEpoch}';
    final model = AddressModel(
      id: docId,
      userId: uid,
      label: label,
      governorate: governorate,
      district: district,
      nearestLandmark: nearestLandmark,
      phone: normalizedPhone,
      isDefault: state.addresses.isEmpty,
    );

    if (user != null && KuFirebaseClient.isInitialized) {
      final refDoc =
          await KuFirebaseClient.firestore.collection('addresses').add({
        ...model.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      docId = refDoc.id;
    }

    final saved = AddressModel(
      id: docId,
      userId: uid,
      label: label,
      governorate: governorate,
      district: district,
      nearestLandmark: nearestLandmark,
      phone: normalizedPhone,
      isDefault: model.isDefault,
    );
    state = state.copyWith(
      addresses: [saved, ...state.addresses],
      selectedAddressId: saved.id,
    );
  }

  Future<void> deleteAddress(String addressId) async {
    final user = _ref.read(kuSessionProvider).user;
    if (user != null && KuFirebaseClient.isInitialized) {
      try {
        await KuFirebaseClient.firestore
            .collection('addresses')
            .doc(addressId)
            .delete();
      } catch (_) {}
    }
    final remaining =
        state.addresses.where((a) => a.id != addressId).toList();
    state = state.copyWith(
      addresses: remaining,
      selectedAddressId: state.selectedAddressId == addressId
          ? (remaining.isNotEmpty ? remaining.first.id : null)
          : state.selectedAddressId,
      clearSelectedAddress: remaining.isEmpty,
    );
  }

  void selectAddress(String id) =>
      state = state.copyWith(selectedAddressId: id);

  /// Places 1 order per merchant in the cart so multi-vendor carts route accurately.
  Future<OrderModel?> placeCodOrder() async {
    final user = _ref.read(kuSessionProvider).user;
    final address = state.selectedAddress;
    if (user == null || address == null || state.cart.isEmpty) return null;

    try {
      final gateway = CashOnDeliveryGateway();
      // Group cart items by merchantId
      final byMerchant = <String, List<CartLineItem>>{};
      for (final line in state.cart) {
        byMerchant.putIfAbsent(line.product.merchantId, () => []).add(line);
      }

      final createdOrders = <OrderModel>[];
      final totalCartSubtotal = state.subtotalIqd;
      final totalCartDiscount = state.discountIqd;
      int allocatedDiscount = 0;
      final merchantEntries = byMerchant.entries.toList();

      for (int idx = 0; idx < merchantEntries.length; idx++) {
        final merchantId = merchantEntries[idx].key;
        final lines = merchantEntries[idx].value;
        final sub = lines.fold<int>(0, (s, l) => s + l.lineTotalIqd);
        final ship = idx == 0 ? state.shippingIqd : 0;
        final disc = idx == merchantEntries.length - 1
            ? (totalCartDiscount - allocatedDiscount).clamp(0, sub)
            : (totalCartSubtotal > 0
                ? ((totalCartDiscount * sub) / totalCartSubtotal)
                    .round()
                    .clamp(0, sub)
                : 0);
        allocatedDiscount += disc;
        final orderTotal = (sub + ship - disc).clamp(0, 999999999);

        final suffix = DateTime.now().millisecondsSinceEpoch.toString();
        final orderNum =
            '#KU-${suffix.substring(suffix.length - 6)}${merchantEntries.length > 1 ? '-${idx + 1}' : ''}';
        final payInit = await gateway.initiatePayment(
          orderNumber: orderNum,
          amountIqd: orderTotal,
        );

        final items = lines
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
          customerName: user.fullName.isNotEmpty ? user.fullName : user.email,
          customerPhone:
              address.phone.isNotEmpty ? address.phone : user.phone,
          merchantId: merchantId,
          storeName: lines.first.product.storeName,
          items: items,
          governorate: address.governorate,
          deliveryAddress: address.formatted,
          paymentMethod: payInit.methodId,
          paymentStatus: payInit.paymentStatus,
          subtotalIqd: sub,
          shippingIqd: ship,
          discountIqd: disc,
          totalIqd: orderTotal,
          status: OrderStatus.pending,
          createdAt: DateTime.now(),
        );

        final refDoc =
            await KuFirebaseClient.firestore.collection('orders').add({
          ...order.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        createdOrders.add(OrderModel.fromMap(refDoc.id, order.toMap()));
      }

      state = state.copyWith(
        orders: [...createdOrders, ...state.orders],
        cart: const [],
        clearCoupon: true,
      );
      _persistCart();
      return createdOrders.first;
    } catch (_) {
      return null;
    }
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

  Future<void> fetchProductReviews(String productId) async {
    if (!KuFirebaseClient.isInitialized) return;
    try {
      final snap = await KuFirebaseClient.firestore
          .collection('reviews')
          .where('productId', isEqualTo: productId)
          .limit(25)
          .get();
      final reviews = snap.docs
          .map((d) => ReviewModel.fromMap(d.id, d.data()))
          .toList();
      final updatedMap =
          Map<String, List<ReviewModel>>.from(state.reviewsByProduct);
      updatedMap[productId] = reviews;
      state = state.copyWith(reviewsByProduct: updatedMap);
    } catch (_) {}
  }

  Future<bool> submitProductReview({
    required String productId,
    required double rating,
    required String comment,
  }) async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null ||
        comment.trim().isEmpty ||
        !KuFirebaseClient.isInitialized) {
      return false;
    }
    try {
      final author =
          user.fullName.trim().isNotEmpty ? user.fullName.trim() : 'عميل كيو شوب';
      final refDoc =
          await KuFirebaseClient.firestore.collection('reviews').add({
        'userId': user.uid,
        'productId': productId,
        'authorName': author,
        'rating': rating,
        'comment': comment.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      final created = ReviewModel(
        id: refDoc.id,
        userId: user.uid,
        productId: productId,
        authorName: author,
        rating: rating,
        comment: comment.trim(),
        createdAt: DateTime.now(),
      );
      final updatedMap =
          Map<String, List<ReviewModel>>.from(state.reviewsByProduct);
      updatedMap[productId] = [
        created,
        ...(updatedMap[productId] ?? const []),
      ];
      state = state.copyWith(reviewsByProduct: updatedMap);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> submitSupportTicket({
    required String subject,
    required String message,
  }) async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null ||
        subject.trim().isEmpty ||
        message.trim().isEmpty ||
        !KuFirebaseClient.isInitialized) {
      return false;
    }
    try {
      final refDoc =
          await KuFirebaseClient.firestore.collection('support_tickets').add({
        'userId': user.uid,
        'subject': subject.trim(),
        'message': message.trim(),
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final ticket = SupportTicketModel(
        id: refDoc.id,
        userId: user.uid,
        subject: subject.trim(),
        message: message.trim(),
        status: 'open',
      );
      state = state.copyWith(
        supportTickets: [ticket, ...state.supportTickets],
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persistCart() async {
    final user = _ref.read(kuSessionProvider).user;
    if (user == null || !KuFirebaseClient.isInitialized) return;
    try {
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
    } catch (_) {}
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
