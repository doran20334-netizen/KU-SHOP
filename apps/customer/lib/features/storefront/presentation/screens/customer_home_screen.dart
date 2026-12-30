import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/customer_store_provider.dart';
import '../widgets/customer_shell_nav.dart';
import '../widgets/luxury_product_card.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  void _pickGovernorate(BuildContext context, WidgetRef ref, bool isArabic) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: kKuIraqGovernorates.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final g = kKuIraqGovernorates[i];
          return ListTile(
            leading: const Icon(Icons.location_on_outlined, color: KuColors.accent),
            title: Text(g.label(isArabic: isArabic),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: Text(
              KuCurrency.format(g.standardShippingIqd, isArabic: isArabic),
              style: const TextStyle(
                fontSize: 12.5,
                color: KuColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () {
              ref.read(customerStoreProvider.notifier).setGovernorate(g);
              Navigator.of(ctx).pop();
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final store = ref.watch(customerStoreProvider);
    final width = MediaQuery.of(context).size.width;
    final gridCols = width >= 960 ? 4 : (width >= 640 ? 3 : 2);

    return Scaffold(
      bottomNavigationBar: const CustomerShellNav(currentIndex: 0),
      body: RefreshIndicator(
        color: KuColors.accent,
        onRefresh: () => ref.read(customerStoreProvider.notifier).loadCatalog(),
        child: CustomScrollView(
          slivers: [
            // Clean white minimalist commercial AppBar
            SliverAppBar(
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 1,
              title: const KuBrandMark(height: 30),
              actions: [
                TextButton.icon(
                  onPressed: () => _pickGovernorate(context, ref, s.isArabic),
                  icon: const Icon(Icons.location_on_outlined,
                      size: 17, color: KuColors.accent),
                  label: Text(
                    store.selectedGovernorate.label(isArabic: s.isArabic),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: KuColors.charcoal,
                    ),
                  ),
                ),
                KuUpdateAppButton(
                  onRefreshData: () =>
                      ref.read(customerStoreProvider.notifier).loadCatalog(),
                ),
                IconButton(
                  tooltip: s.wishlist,
                  icon: const Icon(Icons.favorite_border_rounded),
                  onPressed: () => context.push('/wishlist'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Center(child: KuLanguageButton()),
                ),
              ],
            ),

            // Search Bar Trigger
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(KuRadius.md),
                  onTap: () => context.go('/discover'),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: KuColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(KuRadius.md),
                      border: Border.all(color: KuColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded,
                            color: KuColors.textSecondary, size: 21),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.search,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: KuColors.textMuted,
                            ),
                          ),
                        ),
                        const Icon(Icons.tune_rounded,
                            color: KuColors.accent, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Editorial Commercial Hero Banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: KuColors.charcoal,
                    borderRadius: BorderRadius.circular(KuRadius.xl),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: KuColors.accent,
                                borderRadius: BorderRadius.circular(KuRadius.pill),
                              ),
                              child: Text(
                                s.t('متجر العراق متعدد البائعين', 'IRAQ MULTI-VENDOR'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              s.t(
                                'تسوق بثقة من متاجر عراقية معتمدة',
                                'Shop with confidence from verified stores',
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.t(
                                'توصيل إلى ${store.selectedGovernorate.nameAr} بـ ${KuCurrency.format(store.selectedGovernorate.standardShippingIqd, isArabic: true)} • الدفع عند الاستلام',
                                'Delivery to ${store.selectedGovernorate.nameEn} from ${KuCurrency.format(store.selectedGovernorate.standardShippingIqd, isArabic: false)} • COD',
                              ),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.local_mall_outlined,
                          color: KuColors.accent,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Categories Horizontal Rail (from Firestore)
            if (store.categories.isNotEmpty)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.categories,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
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
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: store.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final cat = store.categories[i];
                          return ActionChip(
                            label: Text(
                              cat.label(isArabic: s.isArabic),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                            backgroundColor: KuColors.surfaceSecondary,
                            side: const BorderSide(color: KuColors.border),
                            onPressed: () => context.go('/discover'),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

            // Loading Skeleton / Error / Live Firestore Product Feed
            if (store.isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const KuSkeletonBox(width: double.infinity, height: 220),
                    childCount: 4,
                  ),
                ),
              )
            else if (store.error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: KuErrorState(
                  message: store.error!,
                  retryLabel: s.retry,
                  onRetry: () =>
                      ref.read(customerStoreProvider.notifier).loadCatalog(),
                ),
              )
            else if (store.products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: KuEmptyState(
                  icon: Icons.storefront_outlined,
                  title: s.t(
                    'المتجر جاهز ومربوط بقاعدة البيانات الحقيقية',
                    'Marketplace connected to live Firestore',
                  ),
                  subtitle: s.t(
                    'لا توجد منتجات منشورة بعد في قاعدة البيانات ku-shop-db. بمجرد إضافة المنتجات من تطبيق التاجر واعتمادها من الإدارة ستظهر هنا تلقائياً.',
                    'No published products exist in ku-shop-db yet. Products added via KU SHOP Merchant and approved by Admin will appear here live.',
                  ),
                  actionLabel: s.t('تحديث القائمة', 'Refresh Feed'),
                  onAction: () =>
                      ref.read(customerStoreProvider.notifier).loadCatalog(),
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t('أحدث المنتجات المعتمدة', 'Latest Approved Products'),
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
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
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        LuxuryProductCard(product: store.products[index]),
                    childCount: store.products.length,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
