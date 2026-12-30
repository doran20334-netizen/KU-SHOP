import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final favs = store.products
        .where((p) => store.wishlistIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text('${s.wishlist} (${favs.length})')),
      body: favs.isEmpty
          ? KuEmptyState(
              icon: Icons.favorite_border_rounded,
              title: s.t('قائمة المفضلة فارغة', 'Your wishlist is empty'),
              subtitle: s.t(
                'احفظ المنتجات التي تعجبك هنا للعودة إليها لاحقاً بسهولة.',
                'Save your favorite items here for quick access.',
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemBuilder: (_, i) => LuxuryProductCard(product: favs[i]),
            ),
    );
  }
}
