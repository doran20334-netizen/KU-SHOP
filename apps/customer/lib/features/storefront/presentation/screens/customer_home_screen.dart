import 'dart:async';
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
import '../widgets/customer_shell_nav.dart';
import '../widgets/luxury_product_card.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  final PageController _bannerCtrl = PageController();
  Timer? _autoSlideTimer;
  int _bannerIndex = 0;
  String? _activeCategoryId;

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_bannerCtrl.hasClients) return;
      final next = (_bannerIndex + 1) % 3;
      _bannerCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _bannerCtrl.dispose();
    super.dispose();
  }

  void _openDiscovery({
    String? categoryId,
    String? storeId,
    bool onlyDeals = false,
  }) {
    ref.read(customerStoreProvider.notifier).setDiscoveryFilter(
          categoryId: categoryId,
          storeId: storeId,
          onlyDeals: onlyDeals,
        );
    context.go('/discover');
  }

  void _pickGovernorate(BuildContext context, bool isArabic) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: kKuIraqGovernorates.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final g = kKuIraqGovernorates[i];
          final selected =
              ref.read(customerStoreProvider).selectedGovernorate.id == g.id;
          return ListTile(
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? KuColors.accent : KuColors.accentSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: selected ? Colors.white : KuColors.accent,
                size: 19,
              ),
            ),
            title: Text(g.label(isArabic: isArabic),
                style: const TextStyle(fontWeight: FontWeight.w800)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: KuColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                KuCurrency.format(g.standardShippingIqd, isArabic: isArabic),
                style: const TextStyle(
                  fontSize: 12,
                  color: KuColors.charcoal,
                  fontWeight: FontWeight.w800,
                ),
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

  IconData _iconForCategory(String id) {
    return switch (id) {
      'electronics' => Icons.smartphone_rounded,
      'watches' => Icons.watch_rounded,
      'audio' => Icons.headphones_rounded,
      'perfumes' => Icons.auto_awesome_rounded,
      'fashion' => Icons.shopping_bag_rounded,
      'home' => Icons.chair_outlined,
      _ => Icons.grid_view_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final store = ref.watch(customerStoreProvider);
    final session = ref.watch(kuSessionProvider);
    final user = session.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final gridCols = width >= 960 ? 4 : (width >= 640 ? 3 : 2);

    final filteredProducts = _activeCategoryId == null
        ? store.products
        : store.products
            .where((p) => p.categoryId == _activeCategoryId)
            .toList();

    final dealsProducts =
        store.products.where((p) => p.discountPercent > 0).toList();

    final firstName = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim().split(' ').first
        : null;

    return Scaffold(
      backgroundColor: isDark ? KuColors.darkBg : const Color(0xFFF8F8FB),
      bottomNavigationBar: const CustomerShellNav(currentIndex: 0),
      body: RefreshIndicator(
        color: KuColors.accent,
        onRefresh: () => ref.read(customerStoreProvider.notifier).loadCatalog(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Sleek Luxury AppBar with Governorate Pill & Live Badges
            SliverAppBar(
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 1.5,
              titleSpacing: 16,
              title: const KuBrandMark(height: 30),
              actions: [
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _pickGovernorate(context, s.isArabic),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? KuColors.darkSurface
                          : KuColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? KuColors.darkBorder : KuColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 14, color: KuColors.accent),
                        const SizedBox(width: 4),
                        Text(
                          store.selectedGovernorate.label(isArabic: s.isArabic),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : KuColors.charcoal,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            size: 15, color: KuColors.textMuted),
                      ],
                    ),
                  ),
                ),
                KuUpdateAppButton(
                  onRefreshData: () =>
                      ref.read(customerStoreProvider.notifier).loadCatalog(),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      tooltip: s.wishlist,
                      icon: const Icon(Icons.favorite_border_rounded),
                      onPressed: () => context.push('/wishlist'),
                    ),
                    if (store.wishlistIds.isNotEmpty)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: KuColors.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 8, right: 6),
                  child: Center(child: KuLanguageButton()),
                ),
              ],
            ),

            // 1.5 Personalized Welcome Greeting & Promo Code Strip
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            firstName != null
                                ? s.t('أهلاً بك، $firstName ✨',
                                    'Welcome, $firstName ✨')
                                : s.t('أهلاً بك في كيو شوب العراق ✨',
                                    'Welcome to KU SHOP Iraq ✨'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            s.t('اكتشف أفضل العروض والمنتجات الأصلية اليوم',
                                'Discover authentic brands & daily IQD deals'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: KuColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (user == null)
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => context.push('/login'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(
                            color: KuColors.charcoal,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.person_outline_rounded,
                                  size: 15, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                s.login,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Clipboard.setData(const ClipboardData(text: 'KU10'));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                s.t('تم نسخ كود الخصم الترحيبي: KU10 (خصم 10%)',
                                    'Copied promo code: KU10 (10% OFF)'),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: KuColors.accentSoft,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: KuColors.accentBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_offer_rounded,
                                  size: 13, color: KuColors.accent),
                              const SizedBox(width: 4),
                              Text(
                                s.t('كود KU10', 'Code KU10'),
                                style: const TextStyle(
                                  color: KuColors.accent,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 2. Elevated Luxury Search Pill
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openDiscovery(),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isDark ? KuColors.darkSurface : KuColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? KuColors.darkBorder : KuColors.border,
                      ),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded,
                            color: isDark ? Colors.white70 : KuColors.charcoal,
                            size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.t(
                              'ابحث عن آيفون، ساعات، عطور، متاجر...',
                              'Search iPhone, watches, perfumes, stores...',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: KuColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: KuColors.accentSoft,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.tune_rounded,
                              color: KuColors.accent, size: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. Auto-Sliding Luxury Editorial Hero Carousel
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(
                    height: 174,
                    child: PageView(
                      controller: _bannerCtrl,
                      onPageChanged: (i) => setState(() => _bannerIndex = i),
                      children: [
                        _EditorialBanner(
                          badge: s.t('متجر العراق الفاخر', 'IRAQ LUXURY MARKET'),
                          title: s.t(
                            'تسوق بثقة من متاجر عراقية معتمدة',
                            'Shop verified Iraqi stores with confidence',
                          ),
                          subtitle: s.t(
                            'توصيل إلى ${store.selectedGovernorate.nameAr} بـ ${KuCurrency.format(store.selectedGovernorate.standardShippingIqd, isArabic: true)}',
                            'Delivery to ${store.selectedGovernorate.nameEn} • ${KuCurrency.format(store.selectedGovernorate.standardShippingIqd, isArabic: false)}',
                          ),
                          ctaLabel: s.t('استكشف الآن', 'Explore Now'),
                          bgColor: KuColors.charcoal,
                          accentColor: KuColors.accent,
                          icon: Icons.local_mall_rounded,
                          onTap: () => _openDiscovery(),
                        ),
                        _EditorialBanner(
                          badge: s.t('عروض اليوم الحصرية', 'TODAY’S DEALS'),
                          title: s.t(
                            'خصومات حقيقية بالدينار العراقي',
                            'Real IQD savings on original brands',
                          ),
                          subtitle: s.t(
                            'أجهزة أصلية، عطور فاخرة، وساعات بضمان معتمد',
                            'Original electronics, luxury perfumes & watches',
                          ),
                          ctaLabel: s.t('تصفح العروض', 'View Deals'),
                          bgColor: const Color(0xFF9A3412),
                          accentColor: const Color(0xFFFB923C),
                          icon: Icons.local_offer_rounded,
                          onTap: () => _openDiscovery(onlyDeals: true),
                        ),
                        _EditorialBanner(
                          badge: s.t('ضمان كيو شوب', 'KU SHOP GUARANTEE'),
                          title: s.t(
                            'ادفع عند الاستلام بكل أمان',
                            'Cash on Delivery across all 18 governorates',
                          ),
                          subtitle: s.t(
                            'فحص المنتج قبل الدفع واستبدال مجاني خلال 7 أيام',
                            'Inspect on delivery with 7-day easy returns',
                          ),
                          ctaLabel: s.t('ابدأ التسوق', 'Start Shopping'),
                          bgColor: const Color(0xFF0F172A),
                          accentColor: const Color(0xFF38BDF8),
                          icon: Icons.verified_user_rounded,
                          onTap: () => _openDiscovery(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: 6,
                        width: _bannerIndex == i ? 22 : 6,
                        decoration: BoxDecoration(
                          color: _bannerIndex == i
                              ? KuColors.accent
                              : KuColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),

            // 4. Compact Trust Micro-Badges Strip
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _TrustPill(
                        icon: Icons.local_shipping_outlined,
                        label: s.t('توصيل لكل العراق', 'All Iraq Delivery'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TrustPill(
                        icon: Icons.payments_outlined,
                        label: s.t('دفع عند الاستلام', 'Cash on Delivery'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TrustPill(
                        icon: Icons.verified_outlined,
                        label: s.t('منتجات أصلية', '100% Authentic'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 5. Interactive Icon Categories Rail (with Live Home Filtering!)
            if (store.categories.isNotEmpty)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionHeader(
                      title: s.categories,
                      actionLabel: s.viewAll,
                      onAction: () => _openDiscovery(
                        categoryId: _activeCategoryId,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: store.categories.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final isAll = index == 0;
                          final cat =
                              isAll ? null : store.categories[index - 1];
                          final selected = isAll
                              ? _activeCategoryId == null
                              : _activeCategoryId == cat!.id;
                          return GestureDetector(
                            onTap: () => setState(() {
                              _activeCategoryId = isAll ? null : cat!.id;
                            }),
                            child: SizedBox(
                              width: 74,
                              child: Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? KuColors.accent
                                          : (isDark
                                              ? KuColors.darkSurface
                                              : KuColors.white),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: selected
                                            ? KuColors.accent
                                            : (isDark
                                                ? KuColors.darkBorder
                                                : KuColors.border),
                                        width: selected ? 1.5 : 1,
                                      ),
                                      boxShadow: selected
                                          ? [
                                              BoxShadow(
                                                color: KuColors.accent
                                                    .withValues(alpha: 0.28),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Icon(
                                      isAll
                                          ? Icons.apps_rounded
                                          : _iconForCategory(cat!.id),
                                      color: selected
                                          ? Colors.white
                                          : (isDark
                                              ? Colors.white70
                                              : KuColors.charcoal),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isAll
                                        ? s.t('الكل', 'All')
                                        : cat!.label(isArabic: s.isArabic),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: selected
                                          ? FontWeight.w900
                                          : FontWeight.w700,
                                      color: selected
                                          ? KuColors.accent
                                          : (isDark
                                              ? Colors.white70
                                              : KuColors.charcoal),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),

            // 5.5 Verified Iraqi Stores Rail
            if (!store.isLoading &&
                _activeCategoryId == null &&
                store.stores.isNotEmpty)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionHeader(
                      title: s.t('المتاجر العراقية المعتمدة', 'Verified Stores'),
                      actionLabel: s.viewAll,
                      onAction: () => _openDiscovery(),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 82,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: store.stores.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final st = store.stores[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _openDiscovery(storeId: st.id),
                            child: Container(
                              width: 215,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? KuColors.darkSurface
                                    : KuColors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isDark
                                      ? KuColors.darkBorder
                                      : KuColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: KuColors.charcoal,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(
                                      Icons.storefront_rounded,
                                      color: KuColors.accent,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                st.localizedName(
                                                    isArabic: s.isArabic),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(Icons.verified_rounded,
                                                size: 14,
                                                color: Color(0xFF38BDF8)),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          st.governorate.isNotEmpty
                                              ? st.governorate
                                              : s.t('متجر معتمد', 'Verified'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: KuColors.textSecondary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_left_rounded,
                                      size: 18, color: KuColors.textMuted),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

            // 6. Horizontal "عروض وتخفيضات اليوم" Showcase Strip
            if (!store.isLoading &&
                _activeCategoryId == null &&
                dealsProducts.isNotEmpty)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionHeader(
                      title: s.t('🔥 عروض وتخفيضات اليوم', '🔥 Hot Deals Today'),
                      actionLabel: s.viewAll,
                      onAction: () => _openDiscovery(onlyDeals: true),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 248,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: dealsProducts.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => SizedBox(
                          width: 168,
                          child: LuxuryProductCard(product: dealsProducts[i]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),

            // 7. Loading / Error / Empty / Filtered Live Product Grid
            if (store.isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, _) =>
                        const KuSkeletonBox(width: double.infinity, height: 220),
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
            else if (filteredProducts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: KuEmptyState(
                  icon: Icons.storefront_outlined,
                  title: _activeCategoryId != null
                      ? s.t('لا توجد منتجات في هذا القسم بعد',
                          'No products in this category yet')
                      : s.t('لا توجد منتجات منشورة بعد', 'No products yet'),
                  subtitle: _activeCategoryId != null
                      ? s.t('جرّب تصفح جميع الأقسام لرؤية أحدث العروض.',
                          'Try browsing all categories for the latest offers.')
                      : s.t('ستظهر المنتجات المعتمدة هنا تلقائياً.',
                          'Approved products will appear here automatically.'),
                  actionLabel: _activeCategoryId != null
                      ? s.t('عرض جميع المنتجات', 'Show All Products')
                      : s.t('تحديث القائمة', 'Refresh'),
                  onAction: () {
                    if (_activeCategoryId != null) {
                      setState(() => _activeCategoryId = null);
                    } else {
                      ref.read(customerStoreProvider.notifier).loadCatalog();
                    }
                  },
                ),
              )
            else
              SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 900),
                  switchInCurve: Curves.easeOutQuart,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(
                      begin: const Offset(0, 0.045),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: Column(
                    key: ValueKey('cat_section_${_activeCategoryId ?? 'all'}'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SectionHeader(
                          title: _activeCategoryId == null
                              ? s.t('أحدث المنتجات المختارة لك', 'Picked For You')
                              : store.categories
                                      .cast<CategoryModel?>()
                                      .firstWhere(
                                          (c) => c?.id == _activeCategoryId,
                                          orElse: () => null)
                                      ?.label(isArabic: s.isArabic) ??
                                  s.t('المنتجات', 'Products'),
                          actionLabel: s.viewAll,
                          onAction: () => _openDiscovery(
                            categoryId: _activeCategoryId,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredProducts.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: gridCols,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.66,
                          ),
                          itemBuilder: (context, index) => LuxuryProductCard(
                              product: filteredProducts[index]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 8. Recently Viewed Horizontal Strip
            if (!store.isLoading && store.recentlyViewed.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionHeader(
                        title: s.t('شوهدت مؤخراً', 'Recently Viewed'),
                        actionLabel: s.t('مسح', 'Clear'),
                        onAction: () => ref
                            .read(customerStoreProvider.notifier)
                            .clearRecentlyViewed(),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 244,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: store.recentlyViewed.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (_, i) => SizedBox(
                            width: 164,
                            child: LuxuryProductCard(
                              product: store.recentlyViewed[i],
                            ),
                          ),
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

class _EditorialBanner extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final Color bgColor;
  final Color accentColor;
  final IconData icon;
  final VoidCallback onTap;

  const _EditorialBanner({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.bgColor,
    required this.accentColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: bgColor.withValues(alpha: 0.24),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: -18,
                bottom: -22,
                child: Container(
                  width: 118,
                  height: 118,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17.5,
                                fontWeight: FontWeight.w900,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                ctaLabel,
                                style: TextStyle(
                                  color: bgColor,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.arrow_forward_rounded,
                                  size: 13, color: bgColor),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Icon(icon, color: Colors.white, size: 30),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: isDark ? KuColors.darkSurface : KuColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? KuColors.darkBorder : KuColors.border,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: KuColors.accent),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: KuColors.accent,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_left_rounded,
                        size: 16, color: KuColors.accent),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
