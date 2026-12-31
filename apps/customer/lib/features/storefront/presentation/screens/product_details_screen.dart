import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/customer_store_provider.dart';
import '../widgets/luxury_product_card.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  final PageController _galleryController = PageController();
  int _imageIndex = 0;
  ProductVariant? _selectedVariant;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(customerStoreProvider.notifier)
            .fetchProductReviews(widget.productId);
      }
    });
  }

  @override
  void didUpdateWidget(covariant ProductDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      _imageIndex = 0;
      _selectedVariant = null;
      _qty = 1;
      ref
          .read(customerStoreProvider.notifier)
          .fetchProductReviews(widget.productId);
    }
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  void _openAddReviewSheet(KuStrings s) {
    final session = ref.read(kuSessionProvider);
    if (!session.isAuthenticated) {
      context.push('/login');
      return;
    }
    double rating = 5;
    final commentCtrl = TextEditingController();
    bool submitting = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.t('أضف تقييمك للمنتج', 'Write a Product Review'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    onPressed: () =>
                        setModalState(() => rating = star.toDouble()),
                    icon: Icon(
                      star <= rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 34,
                      color: const Color(0xFFF59E0B),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: s.t('شارك رأيك وتجربتك...', 'Share your thoughts...'),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: KuColors.accent,
                ),
                onPressed: submitting
                    ? null
                    : () async {
                        if (commentCtrl.text.trim().isEmpty) return;
                        setModalState(() => submitting = true);
                        final ok = await ref
                            .read(customerStoreProvider.notifier)
                            .submitProductReview(
                              productId: widget.productId,
                              rating: rating,
                              comment: commentCtrl.text,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (ok && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                s.t('شكراً لك! تم نشر تقييمك بنجاح ⭐',
                                    'Thank you! Your review has been posted ⭐'),
                              ),
                            ),
                          );
                        }
                      },
                child: Text(s.t('نشر التقييم', 'Submit Review')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openZoomGallery(List<String> images) {
    if (images.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: images.length,
              controller: PageController(initialPage: _imageIndex),
              itemBuilder: (_, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: KuProductImage(
                    source: images[i],
                    fit: BoxFit.contain,
                    fallbackIconSize: 86,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: Material(
                color: Colors.white.withValues(alpha: 0.16),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 26),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final store = ref.watch(customerStoreProvider);
    final product = store.products.cast<ProductModel?>().firstWhere(
          (p) => p?.id == widget.productId,
          orElse: () => null,
        );

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: KuEmptyState(
          icon: Icons.inventory_2_outlined,
          title: s.t('المنتج غير متوفر', 'Product not found'),
          subtitle: s.t('ربما تم إيقاف هذا المنتج أو حذفه.',
              'This product may have been removed.'),
          actionLabel: s.home,
          onAction: () => context.go('/home'),
        ),
      );
    }

    final activeVariant = _selectedVariant ??
        (product.variants.isNotEmpty ? product.variants.first : null);
    final displayPrice = activeVariant?.priceIqd ?? product.priceIqd;
    final displayStock = activeVariant?.stock ?? product.stock;
    final isFav = store.wishlistIds.contains(product.id);
    final originalPrice = product.originalPriceIqd;
    final hasDiscount = originalPrice != null && originalPrice > displayPrice;
    final savingsIqd = hasDiscount ? originalPrice - displayPrice : 0;
    final discountPct = product.discountPercent;

    final relatedProducts = store.products
        .where((p) => p.id != product.id)
        .toList()
      ..sort((a, b) {
        final aSame = a.categoryId == product.categoryId ? 0 : 1;
        final bSame = b.categoryId == product.categoryId ? 0 : 1;
        return aSame.compareTo(bSame);
      });

    final surfaceBg = Theme.of(context).colorScheme.surface;
    final subtleBorder = isDark ? KuColors.darkBorder : KuColors.border;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121216) : const Color(0xFFF8F8FA),
      body: CustomScrollView(
        slivers: [
          // 1. Immersive Full-Bleed Gallery Header
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            stretch: true,
            backgroundColor: surfaceBg,
            elevation: 0,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _GlassCircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
              ),
            ),
            actions: [
              Badge(
                isLabelVisible: store.cartCount > 0,
                backgroundColor: KuColors.accent,
                label: Text('${store.cartCount}'),
                child: _GlassCircleButton(
                  icon: Icons.shopping_bag_outlined,
                  onTap: () => context.go('/cart'),
                ),
              ),
              const SizedBox(width: 8),
              _GlassCircleButton(
                icon: Icons.share_outlined,
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(
                      text:
                          '${product.localizedTitle(isArabic: s.isArabic)} — ${KuCurrency.format(displayPrice, isArabic: s.isArabic)}',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text(
                        s.t('تم نسخ تفاصيل المنتج للمشاركة',
                            'Product details copied to share'),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              _GlassCircleButton(
                icon: isFav
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: isFav ? KuColors.danger : null,
                onTap: () => ref
                    .read(customerStoreProvider.notifier)
                    .toggleWishlist(product.id),
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: () => _openZoomGallery(product.imageUrls),
                    child: Container(
                      color: isDark
                          ? const Color(0xFF1A1A20)
                          : KuColors.surfaceSecondary,
                      child: product.imageUrls.isNotEmpty
                          ? PageView.builder(
                              controller: _galleryController,
                              itemCount: product.imageUrls.length,
                              onPageChanged: (i) =>
                                  setState(() => _imageIndex = i),
                              itemBuilder: (_, i) => KuProductImage(
                                source: product.imageUrls[i],
                                fit: BoxFit.cover,
                                fallbackIconSize: 86,
                              ),
                            )
                          : const Center(
                              child: Icon(Icons.inventory_2_outlined,
                                  size: 86, color: KuColors.textMuted),
                            ),
                    ),
                  ),
                  // Subtle bottom scrim for readability
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 90,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Discount Ribbon Badge
                  if (discountPct > 0)
                    Positioned(
                      bottom: 24,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: KuColors.accent,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: KuColors.accent.withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          s.t('خصم $discountPct%', '$discountPct% OFF'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  // Tap to Zoom Hint + Counter Pill
                  if (product.imageUrls.isNotEmpty)
                    Positioned(
                      bottom: 24,
                      left: 16,
                      child: GestureDetector(
                        onTap: () => _openZoomGallery(product.imageUrls),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.58),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.zoom_in_rounded,
                                  color: Colors.white, size: 15),
                              const SizedBox(width: 4),
                              Text(
                                product.imageUrls.length > 1
                                    ? '${_imageIndex + 1} / ${product.imageUrls.length}'
                                    : s.t('تكبير', 'Zoom'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  // Animated Gallery Dots
                  if (product.imageUrls.length > 1)
                    Positioned(
                      bottom: 28,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          product.imageUrls.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 6,
                            width: _imageIndex == i ? 22 : 6,
                            decoration: BoxDecoration(
                              color: _imageIndex == i
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 2. Main Elevated Content Sheet
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -14),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF121216)
                      : const Color(0xFFF8F8FA),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 118),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thumbnail Strip if multiple images
                    if (product.imageUrls.length > 1) ...[
                      SizedBox(
                        height: 60,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: product.imageUrls.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, i) {
                            final sel = i == _imageIndex;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _imageIndex = i);
                                _galleryController.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 420),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        sel ? KuColors.accent : subtleBorder,
                                    width: sel ? 2.2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: KuProductImage(
                                    source: product.imageUrls[i],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Luxury Identity + Title + Price Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: surfaceBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: subtleBorder),
                        boxShadow: isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Brand + Stock + Rating row
                          Row(
                            children: [
                              if (product.brand.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        KuColors.accent.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    product.brand,
                                    style: const TextStyle(
                                      color: KuColors.accent,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              displayStock > 0
                                  ? KuStatusChip.success(
                                      '${s.inStock} ($displayStock)',
                                    )
                                  : KuStatusChip.danger(s.outOfStock),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        color: Color(0xFFD97706), size: 15),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${product.rating.toStringAsFixed(1)} (${product.reviewsCount})',
                                      style: const TextStyle(
                                        color: Color(0xFF92400E),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Product Title
                          Text(
                            product.localizedTitle(isArabic: s.isArabic),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Price + Savings Row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                KuCurrency.format(displayPrice,
                                    isArabic: s.isArabic),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: KuColors.accent,
                                ),
                              ),
                              if (hasDiscount) ...[
                                const SizedBox(width: 10),
                                Text(
                                  KuCurrency.format(
                                    originalPrice,
                                    isArabic: s.isArabic,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: KuColors.textMuted,
                                    decoration: TextDecoration.lineThrough,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (savingsIqd > 0) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: KuColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.savings_outlined,
                                      size: 14, color: KuColors.success),
                                  const SizedBox(width: 5),
                                  Text(
                                    s.t(
                                      'توفّر ${KuCurrency.format(savingsIqd, isArabic: true)}',
                                      'You save ${KuCurrency.format(savingsIqd, isArabic: false)}',
                                    ),
                                    style: const TextStyle(
                                      color: KuColors.success,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Trust Guarantees Strip
                    Row(
                      children: [
                        Expanded(
                          child: _ProductGuaranteeTile(
                            icon: Icons.local_shipping_outlined,
                            label: s.t('توصيل سريع', 'Fast Delivery'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProductGuaranteeTile(
                            icon: Icons.payments_outlined,
                            label: s.t('دفع عند الاستلام', 'Cash on Delivery'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProductGuaranteeTile(
                            icon: Icons.verified_user_outlined,
                            label: s.t('ضمان الأصالة', 'Authentic'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Variants & Quantity Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: subtleBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.variants.isNotEmpty) ...[
                            Text(
                              s.t('اختر المواصفة / اللون', 'Select Variant'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: product.variants.map((v) {
                                final selected = activeVariant?.id == v.id;
                                final label = [
                                  if (v.size != null) v.size!,
                                  if (v.colorName != null) v.colorName!,
                                ].join(' • ');
                                return GestureDetector(
                                  onTap: () => setState(() {
                                    _selectedVariant = v;
                                    _qty = 1;
                                  }),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? KuColors.charcoal
                                          : (isDark
                                              ? const Color(0xFF121216)
                                              : KuColors.surfaceSecondary),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? KuColors.charcoal
                                            : subtleBorder,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (selected) ...[
                                          const Icon(Icons.check_circle_rounded,
                                              size: 15, color: KuColors.accent),
                                          const SizedBox(width: 6),
                                        ],
                                        Text(
                                          label.isEmpty ? v.sku : label,
                                          style: TextStyle(
                                            color: selected
                                                ? Colors.white
                                                : (isDark
                                                    ? Colors.white
                                                    : KuColors.charcoal),
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const Divider(height: 24),
                          ],
                          // Quantity Stepper + Live Subtotal
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t('الكمية المطلوبة', 'Quantity'),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${s.t('الإجمالي', 'Subtotal')}: ${KuCurrency.format(displayPrice * _qty, isArabic: s.isArabic)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: KuColors.textSecondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF121216)
                                      : KuColors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: subtleBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: _qty > 1
                                          ? () => setState(() => _qty--)
                                          : null,
                                      icon: const Icon(Icons.remove_rounded,
                                          size: 18),
                                    ),
                                    AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      child: Padding(
                                        key: ValueKey(_qty),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10),
                                        child: Text(
                                          '$_qty',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: _qty < displayStock
                                          ? () => setState(() => _qty++)
                                          : null,
                                      icon: const Icon(Icons.add_rounded,
                                          size: 18),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Description & Specs Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: surfaceBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: subtleBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.description_outlined,
                                  size: 18, color: KuColors.accent),
                              const SizedBox(width: 8),
                              Text(
                                s.t('وصف المنتج', 'Product Description'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            product.description,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.75,
                              color: KuColors.textSecondary,
                            ),
                          ),
                          if (product.specifications.isNotEmpty) ...[
                            const Divider(height: 26),
                            Row(
                              children: [
                                const Icon(Icons.tune_rounded,
                                    size: 18, color: KuColors.accent),
                                const SizedBox(width: 8),
                                Text(
                                  s.t('المواصفات الفنية', 'Specifications'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Column(
                                children: product.specifications.entries
                                    .toList()
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  final idx = entry.key;
                                  final spec = entry.value;
                                  return Container(
                                    color: idx.isEven
                                        ? (isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.04)
                                            : KuColors.surfaceSecondary)
                                        : Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 9),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 115,
                                          child: Text(
                                            spec.key,
                                            style: const TextStyle(
                                              color: KuColors.textSecondary,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            spec.value,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Verified Store Spotlight Card (Tappable -> view store products)
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        ref
                            .read(customerStoreProvider.notifier)
                            .setDiscoveryFilter(
                              storeId: product.storeId.isNotEmpty
                                  ? product.storeId
                                  : product.merchantId,
                            );
                        context.go('/discover');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [
                                    const Color(0xFF1F1F26),
                                    const Color(0xFF272730)
                                  ]
                                : [KuColors.charcoal, const Color(0xFF2B2B33)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: KuColors.accent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: KuColors.accent.withValues(alpha: 0.6),
                                ),
                              ),
                              child: const Icon(Icons.storefront_rounded,
                                  color: KuColors.accent, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          product.storeName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.verified_rounded,
                                          size: 16, color: Color(0xFF38BDF8)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.returnPolicy,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_left_rounded,
                                color: Colors.white70),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Live Customer Reviews & Ratings Card
                    Builder(
                      builder: (_) {
                        final reviews =
                            store.reviewsByProduct[product.id] ?? const [];
                        return Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: surfaceBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: subtleBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.reviews_outlined,
                                      size: 18, color: KuColors.accent),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${s.t('تقييمات المشترين', 'Customer Reviews')} (${reviews.length})',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _openAddReviewSheet(s),
                                    icon: const Icon(
                                        Icons.rate_review_outlined,
                                        size: 16,
                                        color: KuColors.accent),
                                    label: Text(
                                      s.t('أضف تقييمك', 'Write Review'),
                                      style: const TextStyle(
                                        color: KuColors.accent,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (reviews.isEmpty)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    s.t(
                                      'كن أول من يشارك تجربته وتقييمه لهذا المنتج.',
                                      'Be the first to review this product.',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: KuColors.textSecondary,
                                    ),
                                  ),
                                )
                              else
                                ...reviews.take(5).map(
                                      (rev) => Padding(
                                        padding:
                                            const EdgeInsets.only(top: 10),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFF121216)
                                                : KuColors.surfaceSecondary,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      rev.authorName,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 12.5,
                                                      ),
                                                    ),
                                                  ),
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: List.generate(
                                                      5,
                                                      (idx) => Icon(
                                                        idx < rev.rating.round()
                                                            ? Icons.star_rounded
                                                            : Icons
                                                                .star_border_rounded,
                                                        size: 14,
                                                        color: const Color(
                                                            0xFFF59E0B),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                rev.comment,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  height: 1.5,
                                                  color: KuColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        );
                      },
                    ),

                    // Related Products Horizontal Strip
                    if (relatedProducts.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Text(
                            s.t('منتجات مشابهة قد تعجبك',
                                'You May Also Like'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => context.go('/discover'),
                            child: Text(
                              s.viewAll,
                              style: const TextStyle(
                                color: KuColors.accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 264,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: relatedProducts.take(6).length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (_, i) => SizedBox(
                            width: 172,
                            child: LuxuryProductCard(
                              product: relatedProducts[i],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // 3. Elevated Sticky Checkout Bar
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: surfaceBg,
          border: Border(top: BorderSide(color: subtleBorder)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: displayStock <= 0
                      ? null
                      : () {
                          final err = ref
                              .read(customerStoreProvider.notifier)
                              .addToCart(
                                product,
                                variant: activeVariant,
                                qty: _qty,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                err ??
                                    s.t('تمت الإضافة إلى السلة بنجاح',
                                        'Added to cart'),
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.shopping_bag_outlined, size: 19),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KuColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  label: Text(
                    s.addToCart,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: displayStock <= 0
                      ? null
                      : () {
                          final err = ref
                              .read(customerStoreProvider.notifier)
                              .addToCart(
                                product,
                                variant: activeVariant,
                                qty: _qty,
                              );
                          if (err == null) {
                            context.go('/cart');
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: KuColors.accent, width: 1.4),
                    foregroundColor: KuColors.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    s.buyNow,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _GlassCircleButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: (isDark ? KuColors.darkSurface : KuColors.white)
          .withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(
            icon,
            size: 20,
            color: iconColor ?? (isDark ? Colors.white : KuColors.charcoal),
          ),
        ),
      ),
    );
  }
}

class _ProductGuaranteeTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProductGuaranteeTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? KuColors.darkBorder : KuColors.border,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: KuColors.accent),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
