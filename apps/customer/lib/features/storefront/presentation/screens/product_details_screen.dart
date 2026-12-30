import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/customer_store_provider.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _imageIndex = 0;
  ProductVariant? _selectedVariant;
  int _qty = 1;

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
              top: 16,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.of(ctx).pop(),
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
          subtitle: s.t('ربما تم إيقاف هذا المنتج أو حذفه.', 'This product may have been removed.'),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(product.brand.isNotEmpty ? product.brand : s.brandName),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? KuColors.danger : null,
            ),
            onPressed: () =>
                ref.read(customerStoreProvider.notifier).toggleWishlist(product.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // Large Interactive Product Gallery
          GestureDetector(
            onTap: () => _openZoomGallery(product.imageUrls),
            child: Container(
              height: 310,
              color: KuColors.surfaceSecondary,
              child: product.imageUrls.isNotEmpty
                  ? PageView.builder(
                      itemCount: product.imageUrls.length,
                      onPageChanged: (i) => setState(() => _imageIndex = i),
                      itemBuilder: (_, i) => KuProductImage(
                        source: product.imageUrls[i],
                        fit: BoxFit.contain,
                        fallbackIconSize: 86,
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.inventory_2_outlined,
                          size: 86, color: KuColors.textMuted),
                    ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    displayStock > 0
                        ? KuStatusChip.success(
                            '${s.inStock} ($displayStock)',
                          )
                        : KuStatusChip.danger(s.outOfStock),
                    const Spacer(),
                    const Icon(Icons.star_rounded,
                        color: KuColors.accent, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${product.rating.toStringAsFixed(1)} (${product.reviewsCount})',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  product.localizedTitle(isArabic: s.isArabic),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      KuCurrency.format(displayPrice, isArabic: s.isArabic),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: KuColors.accent,
                      ),
                    ),
                    if (product.originalPriceIqd != null) ...[
                      const SizedBox(width: 10),
                      Text(
                        KuCurrency.format(
                          product.originalPriceIqd!,
                          isArabic: s.isArabic,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: KuColors.textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),

                // Dynamic Variant Selector (updates price & stock live!)
                if (product.variants.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    s.t('الخيارات المتاحة (المقاس / اللون)', 'Available Variants'),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: product.variants.map((v) {
                      final selected = activeVariant?.id == v.id;
                      final label = [
                        if (v.size != null) v.size!,
                        if (v.colorName != null) v.colorName!,
                      ].join(' • ');
                      return ChoiceChip(
                        label: Text(label.isEmpty ? v.sku : label),
                        selected: selected,
                        selectedColor: KuColors.charcoal,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : KuColors.charcoal,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => setState(() {
                          _selectedVariant = v;
                          _qty = 1;
                        }),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 18),

                // Quantity Selector
                Row(
                  children: [
                    Text(
                      s.t('الكمية:', 'Quantity:'),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.outlined(
                      onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        '$_qty',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: _qty < displayStock
                          ? () => setState(() => _qty++)
                          : null,
                      icon: const Icon(Icons.add_rounded, size: 18),
                    ),
                  ],
                ),

                const Divider(height: 30),
                Text(
                  s.t('الوصف', 'Description'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.65,
                    color: KuColors.textSecondary,
                  ),
                ),

                if (product.specifications.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    s.t('المواصفات الفنية', 'Specifications'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...product.specifications.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 120,
                            child: Text(
                              e.key,
                              style: const TextStyle(
                                color: KuColors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              e.value,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: KuColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(KuRadius.md),
                    border: Border.all(color: KuColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${s.t('المتجر البائع', 'Sold by')}: ${product.storeName}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.returnPolicy,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: KuColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: const BoxDecoration(
          color: KuColors.white,
          border: Border(top: BorderSide(color: KuColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: ElevatedButton(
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
                            content: Text(
                              err ?? s.t('تمت الإضافة إلى السلة', 'Added to cart'),
                            ),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: KuColors.accent,
                ),
                child: Text(s.addToCart),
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
                child: Text(s.buyNow),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
