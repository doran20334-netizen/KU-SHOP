import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import '../providers/customer_store_provider.dart';

class LuxuryProductCard extends ConsumerWidget {
  final ProductModel product;

  const LuxuryProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final isFav =
        ref.watch(customerStoreProvider).wishlistIds.contains(product.id);
    final discount = product.discountPercent;

    return InkWell(
      borderRadius: BorderRadius.circular(KuRadius.lg),
      onTap: () {
        ref.read(customerStoreProvider.notifier).recordRecentlyViewed(product);
        context.push('/product/${product.id}');
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(KuRadius.lg),
          border: Border.all(color: KuColors.border),
          boxShadow: KuShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: KuColors.surfaceSecondary,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(KuRadius.lg - 1),
                      ),
                    ),
                    child: product.imageUrls.isNotEmpty
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(KuRadius.lg - 1),
                            ),
                            child: Image.network(
                              product.imageUrls.first,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.inventory_2_outlined,
                                size: 42,
                                color: KuColors.textMuted,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.inventory_2_outlined,
                            size: 42,
                            color: KuColors.textMuted,
                          ),
                  ),
                  if (discount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: KuColors.accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '-$discount%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: InkWell(
                      onTap: () => ref
                          .read(customerStoreProvider.notifier)
                          .toggleWishlist(product.id),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: KuColors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: isFav ? KuColors.danger : KuColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.brand.isNotEmpty ? product.brand : product.storeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: KuColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.localizedTitle(isArabic: s.isArabic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: KuColors.accent),
                        const SizedBox(width: 2),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (!product.isInStock)
                          Text(
                            s.outOfStock,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: KuColors.danger,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      KuCurrency.format(product.priceIqd, isArabic: s.isArabic),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: KuColors.accent,
                      ),
                    ),
                    if (product.originalPriceIqd != null)
                      Text(
                        KuCurrency.format(
                          product.originalPriceIqd!,
                          isArabic: s.isArabic,
                        ),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: KuColors.textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
