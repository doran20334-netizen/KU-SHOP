import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';
import '../../../storefront/presentation/widgets/luxury_product_card.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final store = ref.watch(customerStoreProvider);
    final width = MediaQuery.of(context).size.width;
    final gridCols = width >= 960 ? 4 : (width >= 640 ? 3 : 2);
    final favs = store.products
        .where((p) => store.wishlistIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.wishlist} (${favs.length})'),
        actions: [
          if (favs.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                int added = 0;
                for (final p in favs) {
                  if (p.isInStock) {
                    final err = ref
                        .read(customerStoreProvider.notifier)
                        .addToCart(p);
                    if (err == null) added++;
                  }
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text(
                      s.t('تمت إضافة $added منتجات إلى السلة',
                          'Added $added items to cart'),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_shopping_cart_rounded,
                  size: 17, color: KuColors.accent),
              label: Text(
                s.t('إضافة الكل للسلة', 'Add All'),
                style: const TextStyle(
                  color: KuColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
      body: favs.isEmpty
          ? KuEmptyState(
              icon: Icons.favorite_border_rounded,
              title: s.t('قائمة المفضلة فارغة', 'Your wishlist is empty'),
              subtitle: s.t(
                'احفظ المنتجات التي تعجبك بالضغط على رمز القلب للعودة إليها لاحقاً.',
                'Tap the heart icon on any product to save it here.',
              ),
              actionLabel: s.t('استكشف المنتجات', 'Explore Products'),
              onAction: () => context.go('/discover'),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridCols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemBuilder: (_, i) => LuxuryProductCard(product: favs[i]),
            ),
    );
  }
}
