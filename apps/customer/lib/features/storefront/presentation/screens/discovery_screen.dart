import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/customer_store_provider.dart';
import '../widgets/customer_shell_nav.dart';
import '../widgets/luxury_product_card.dart';

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedCategoryId;
  String? _selectedStoreId;
  bool _onlyDeals = false;
  RangeValues _priceRange = const RangeValues(0, 5000000);
  double _minRating = 0;
  bool _onlyInStock = false;
  String _sortBy = 'newest'; // newest | price_asc | price_desc | rating

  @override
  void initState() {
    super.initState();
    final pre = ref.read(customerStoreProvider).discoveryFilter;
    _selectedCategoryId = pre.categoryId;
    _selectedStoreId = pre.storeId;
    _onlyDeals = pre.onlyDeals;
    _query = pre.query;
    _searchCtrl.text = pre.query;
    if (pre.categoryId != null ||
        pre.storeId != null ||
        pre.onlyDeals ||
        pre.query.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(customerStoreProvider.notifier).clearDiscoveryFilter();
        }
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _resetAllFilters() {
    setState(() {
      _selectedCategoryId = null;
      _selectedStoreId = null;
      _onlyDeals = false;
      _priceRange = const RangeValues(0, 5000000);
      _minRating = 0;
      _onlyInStock = false;
      _sortBy = 'newest';
      _query = '';
      _searchCtrl.clear();
    });
  }

  void _openFilterSheet(KuStrings s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.t('التصفية والفرز المتقدم', 'Advanced Filter & Sort'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ('newest', s.t('الأحدث', 'Newest')),
                  ('price_asc', s.t('السعر: الأقل أولاً', 'Price: Low to High')),
                  (
                    'price_desc',
                    s.t('السعر: الأعلى أولاً', 'Price: High to Low')
                  ),
                  ('rating', s.t('الأعلى تقييماً', 'Top Rated')),
                ].map((opt) {
                  final sel = _sortBy == opt.$1;
                  return ChoiceChip(
                    label: Text(opt.$2),
                    selected: sel,
                    selectedColor: KuColors.charcoal,
                    labelStyle: TextStyle(
                      color: sel ? Colors.white : KuColors.charcoal,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) {
                      setModalState(() => _sortBy = opt.$1);
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                '${s.t('نطاق السعر', 'Price Range')}: ${KuCurrency.format(_priceRange.start.round(), isArabic: s.isArabic)} - ${KuCurrency.format(_priceRange.end.round(), isArabic: s.isArabic)}',
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              RangeSlider(
                values: _priceRange,
                min: 0,
                max: 5000000,
                divisions: 50,
                activeColor: KuColors.accent,
                onChanged: (v) {
                  setModalState(() => _priceRange = v);
                  setState(() {});
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: KuColors.accent,
                title: Text(
                  s.t('عروض وتخفيضات فقط', 'Discounted deals only'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                value: _onlyDeals,
                onChanged: (v) {
                  setModalState(() => _onlyDeals = v);
                  setState(() {});
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: KuColors.accent,
                title: Text(
                  s.t('المتوفر في المخزون فقط', 'In stock only'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                value: _onlyInStock,
                onChanged: (v) {
                  setModalState(() => _onlyInStock = v);
                  setState(() {});
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _resetAllFilters();
                        Navigator.of(ctx).pop();
                      },
                      child: Text(s.t('إعادة ضبط', 'Reset')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: KuColors.accent,
                      ),
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(s.confirm),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final store = ref.watch(customerStoreProvider);
    final width = MediaQuery.of(context).size.width;
    final gridCols = width >= 960 ? 4 : (width >= 640 ? 3 : 2);

    final activeStore = _selectedStoreId == null
        ? null
        : store.stores
            .cast<StoreModel?>()
            .firstWhere((st) => st?.id == _selectedStoreId, orElse: () => null);

    final filtered = store.products.where((p) {
      if (_selectedCategoryId != null && p.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_selectedStoreId != null &&
          p.storeId != _selectedStoreId &&
          p.merchantId != _selectedStoreId) {
        return false;
      }
      if (_onlyDeals && p.discountPercent <= 0) return false;
      if (p.priceIqd < _priceRange.start || p.priceIqd > _priceRange.end) {
        return false;
      }
      if (_onlyInStock && !p.isInStock) return false;
      if (p.rating < _minRating) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return p.titleAr.toLowerCase().contains(q) ||
            p.titleEn.toLowerCase().contains(q) ||
            p.brand.toLowerCase().contains(q) ||
            p.storeName.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    if (_sortBy == 'price_asc') {
      filtered.sort((a, b) => a.priceIqd.compareTo(b.priceIqd));
    } else if (_sortBy == 'price_desc') {
      filtered.sort((a, b) => b.priceIqd.compareTo(a.priceIqd));
    } else if (_sortBy == 'rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return Scaffold(
      bottomNavigationBar: const CustomerShellNav(currentIndex: 1),
      appBar: AppBar(
        title: Text(s.t('اكتشف المنتجات والأقسام', 'Discover & Categories')),
        actions: [
          IconButton(
            tooltip: s.t('تصفية وفرز', 'Filter & Sort'),
            icon: const Icon(Icons.tune_rounded, color: KuColors.accent),
            onPressed: () => _openFilterSheet(s),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: s.search,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          if (activeStore != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  InputChip(
                    avatar: const Icon(Icons.storefront_rounded,
                        size: 16, color: KuColors.accent),
                    label: Text(
                      '${s.t('متجر', 'Store')}: ${activeStore.localizedName(isArabic: s.isArabic)}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    onDeleted: () => setState(() => _selectedStoreId = null),
                  ),
                ],
              ),
            ),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: Text(s.t('الكل', 'All')),
                  selected: _selectedCategoryId == null && !_onlyDeals,
                  onSelected: (_) => setState(() {
                    _selectedCategoryId = null;
                    _onlyDeals = false;
                  }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(s.t('🔥 العروض', '🔥 Deals')),
                  selected: _onlyDeals,
                  selectedColor: KuColors.accent,
                  labelStyle: TextStyle(
                    color: _onlyDeals ? Colors.white : null,
                    fontWeight: FontWeight.w800,
                  ),
                  onSelected: (v) => setState(() => _onlyDeals = v),
                ),
                const SizedBox(width: 8),
                ...store.categories.map(
                  (cat) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(cat.label(isArabic: s.isArabic)),
                      selected: _selectedCategoryId == cat.id,
                      onSelected: (_) =>
                          setState(() => _selectedCategoryId = cat.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 900),
              switchInCurve: Curves.easeOutQuart,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: filtered.isEmpty
                  ? KeyedSubtree(
                      key: ValueKey(
                          'empty_${_selectedCategoryId ?? 'all'}_$_sortBy'),
                      child: KuEmptyState(
                        icon: Icons.search_off_rounded,
                        title: s.t(
                            'لا توجد منتجات مطابقة', 'No matching products'),
                        subtitle: s.t(
                          'جرب تغيير كلمات البحث أو إعادة ضبط الفلاتر لعرض كل المنتجات.',
                          'Try adjusting your search or resetting filters.',
                        ),
                        actionLabel:
                            s.t('إعادة ضبط الفلاتر', 'Reset All Filters'),
                        onAction: _resetAllFilters,
                      ),
                    )
                  : GridView.builder(
                      key: ValueKey(
                          'grid_${_selectedCategoryId ?? 'all'}_${_selectedStoreId ?? 'all'}_${_onlyDeals}_${_sortBy}_$_onlyInStock'),
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridCols,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.68,
                      ),
                      itemBuilder: (_, i) =>
                          LuxuryProductCard(product: filtered[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
