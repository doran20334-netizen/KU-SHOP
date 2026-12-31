import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/admin_workspace_provider.dart';
import '../widgets/admin_shell_nav.dart';

/// Sections 7.C & 7.D: Merchant Store Approvals, Product Moderation & Direct Admin Product Publishing.
class AdminApprovalsScreen extends ConsumerWidget {
  const AdminApprovalsScreen({super.key});

  void _openAddProductDialog(BuildContext context, WidgetRef ref, KuStrings s) {
    final ws = ref.read(adminWorkspaceProvider);
    final stores = ws.stores;
    if (stores.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              'لا يوجد متجر مسجل بعد لربط المنتج به.',
              'No store registered yet to attach this product to.',
            ),
          ),
        ),
      );
      return;
    }

    StoreModel selectedStore = stores.firstWhere(
      (st) => st.approvalStatus == MerchantApprovalStatus.approved,
      orElse: () => stores.first,
    );
    String selectedCategory = 'electronics';
    final titleCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final origPriceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '10');
    final List<String> pickedImages = [];
    bool picking = false;
    bool saving = false;

    const categories = [
      ('electronics', 'إلكترونيات وهواتف', 'Electronics'),
      ('watches', 'ساعات ذكية وفاخرة', 'Watches & Accessories'),
      ('audio', 'سماعات وصوتيات', 'Audio & Headphones'),
      ('perfumes', 'عطور وتجميل', 'Perfumes & Beauty'),
      ('fashion', 'أزياء وحقائب', 'Fashion & Bags'),
      ('home', 'المنزل والمطبخ', 'Home & Kitchen'),
    ];

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(s.t('إضافة منتج جديد (نشر مباشر)', 'Add New Product (Publish Now)')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedStore.id,
                  decoration: InputDecoration(
                    labelText: s.t('المتجر', 'Store'),
                  ),
                  items: stores
                      .map(
                        (st) => DropdownMenuItem(
                          value: st.id,
                          child: Text(
                            '${st.localizedName(isArabic: s.isArabic)}${st.publicId.isNotEmpty ? ' (${st.publicId})' : ''}',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        selectedStore = stores.firstWhere((e) => e.id == v);
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: InputDecoration(
                    labelText: s.t('القسم', 'Category'),
                  ),
                  items: categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.$1,
                          child: Text(s.isArabic ? c.$2 : c.$3),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedCategory = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: s.t('اسم المنتج *', 'Product Title *'),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: brandCtrl,
                  decoration: InputDecoration(
                    labelText: s.t('العلامة التجارية', 'Brand'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: s.t('السعر (د.ع) *', 'Price (IQD) *'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: origPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: s.t('السعر قبل الخصم', 'Original Price'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: s.t('الكمية بالمخزون', 'Stock Quantity'),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: s.t('وصف المنتج', 'Description'),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: picking || pickedImages.length >= 4
                      ? null
                      : () async {
                          setState(() => picking = true);
                          try {
                            final picker = ImagePicker();
                            final file = await picker.pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 720,
                              imageQuality: 68,
                            );
                            if (file != null) {
                              final bytes = await file.readAsBytes();
                              final dataUri =
                                  'data:image/jpeg;base64,${base64Encode(bytes)}';
                              setState(() => pickedImages.add(dataUri));
                            }
                          } finally {
                            setState(() => picking = false);
                          }
                        },
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(
                    s.t(
                      'إضافة صورة من المعرض (${pickedImages.length}/4)',
                      'Pick Photo from Gallery (${pickedImages.length}/4)',
                    ),
                  ),
                ),
                if (pickedImages.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (int idx = 0; idx < pickedImages.length; idx++)
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: KuProductImage(
                                source: pickedImages[idx],
                                width: 58,
                                height: 58,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () =>
                                    setState(() => pickedImages.removeAt(idx)),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black87,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(2),
                                  child: const Icon(
                                    Icons.close,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(ctx).pop(),
              child: Text(s.cancel),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final title = titleCtrl.text.trim();
                      final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
                      if (title.isEmpty || price <= 0) return;
                      setState(() => saving = true);
                      try {
                        await ref
                            .read(adminWorkspaceProvider.notifier)
                            .createProduct(
                              store: selectedStore,
                              titleAr: title,
                              titleEn: title,
                              description: descCtrl.text.trim().isEmpty
                                  ? 'منتج أصلي مضمون متوفر عبر كيو شوب مع توصيل سريع لكافة محافظات العراق.'
                                  : descCtrl.text.trim(),
                              categoryId: selectedCategory,
                              brand: brandCtrl.text.trim().isEmpty
                                  ? selectedStore.nameAr
                                  : brandCtrl.text.trim(),
                              priceIqd: price,
                              originalPriceIqd:
                                  int.tryParse(origPriceCtrl.text.trim()),
                              stock: int.tryParse(stockCtrl.text.trim()) ?? 10,
                              sku: '',
                              imageUrls: pickedImages,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                s.t('تم نشر المنتج في المتجر بنجاح',
                                    'Product published successfully'),
                              ),
                            ),
                          );
                        }
                      } catch (_) {
                        setState(() => saving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                s.t('تعذر نشر المنتج حالياً، يرجى التحقق من الصلاحيات',
                                    'Could not publish product right now'),
                              ),
                            ),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(110, 42),
                backgroundColor: KuColors.accent,
              ),
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(s.t('نشر المنتج', 'Publish')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(adminWorkspaceProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        bottomNavigationBar: const AdminShellNav(currentIndex: 1),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openAddProductDialog(context, ref, s),
          backgroundColor: KuColors.accent,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_box_outlined),
          label: Text(s.t('إضافة منتج', 'Add Product')),
        ),
        appBar: AppBar(
          title: Text(s.t('مركز الموافقات والمنتجات', 'Approvals & Products')),
          bottom: TabBar(
            indicatorColor: KuColors.accent,
            labelColor: KuColors.charcoal,
            tabs: [
              Tab(
                text: '${s.t('التجار', 'Merchants')} (${ws.stores.length})',
              ),
              Tab(
                text: '${s.t('المنتجات', 'Products')} (${ws.products.length})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Merchant Stores
            ws.stores.isEmpty
                ? KuEmptyState(
                    icon: Icons.storefront_outlined,
                    title: s.t('لا توجد طلبات متاجر', 'No merchant applications'),
                    subtitle: s.t(
                      'طلبات تسجيل التجار الجدد ستظهر هنا لمراجعتها واعتمادها أو تعليقها.',
                      'Incoming merchant applications will appear here for review.',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 86),
                    itemCount: ws.stores.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final store = ws.stores[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      store.localizedName(isArabic: s.isArabic),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  KuStatusChip.accent(
                                    s.isArabic
                                        ? store.approvalStatus.labelAr
                                        : store.approvalStatus.labelEn,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${store.publicId.isNotEmpty ? '${store.publicId} • ' : ''}${store.governorate} • ${store.address} • ${store.phone}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: KuColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .approveStore(store),
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 38),
                                        backgroundColor: KuColors.success,
                                      ),
                                      child: Text(s.t('اعتماد وتفعيل', 'Approve')),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .rejectOrSuspendStore(
                                            store,
                                            MerchantApprovalStatus.suspended,
                                          ),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 38),
                                        foregroundColor: KuColors.danger,
                                      ),
                                      child: Text(s.t('رفض / تعليق', 'Suspend')),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // Tab 2: Products Moderation & Publishing
            ws.products.isEmpty
                ? KuEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: s.t('لا توجد منتجات للمراجعة', 'No products yet'),
                    subtitle: s.t(
                      'اضغط على زر «إضافة منتج» بالأسفل لإضافة ونشر منتج مباشرة، أو راجع منتجات التجار هنا.',
                      'Tap "Add Product" below to publish directly, or moderate merchant products here.',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 86),
                    itemCount: ws.products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final p = ws.products[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: KuProductImage(
                                      source: p.imageUrls.isNotEmpty
                                          ? p.imageUrls.first
                                          : null,
                                      width: 56,
                                      height: 56,
                                      fallbackIconSize: 26,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                p.localizedTitle(
                                                    isArabic: s.isArabic),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14.5,
                                                ),
                                              ),
                                            ),
                                            p.status == ProductStatus.published
                                                ? KuStatusChip.success(
                                                    s.isArabic
                                                        ? p.status.labelAr
                                                        : p.status.labelEn,
                                                  )
                                                : KuStatusChip.warning(
                                                    s.isArabic
                                                        ? p.status.labelAr
                                                        : p.status.labelEn,
                                                  ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${p.storeName} • ${KuCurrency.format(p.priceIqd, isArabic: s.isArabic)} • ${s.t('المخزون', 'Stock')}: ${p.stock}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: KuColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .moderateProduct(
                                              p.id, ProductStatus.published),
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        backgroundColor: KuColors.success,
                                      ),
                                      child: Text(s.t('نشر المنتج', 'Approve')),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .moderateProduct(
                                              p.id, ProductStatus.rejected),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        foregroundColor: KuColors.danger,
                                      ),
                                      child: Text(s.t('رفض', 'Reject')),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    tooltip: s.t('حذف نهائي', 'Delete'),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: KuColors.danger,
                                      size: 20,
                                    ),
                                    onPressed: () => ref
                                        .read(adminWorkspaceProvider.notifier)
                                        .deleteProduct(p.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
