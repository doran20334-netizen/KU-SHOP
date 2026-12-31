import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/merchant_workspace_provider.dart';
import '../widgets/merchant_shell_nav.dart';

/// Sections 6.C & 6.D: Merchant Product, Category, Discount, Image Upload & Inventory Management.
class MerchantProductsScreen extends ConsumerWidget {
  const MerchantProductsScreen({super.key});

  static const _categories = [
    ('electronics', 'إلكترونيات وهواتف', 'Electronics & Phones'),
    ('watches', 'ساعات ذكية وفاخرة', 'Watches'),
    ('audio', 'سماعات وصوتيات', 'Audio & Headphones'),
    ('perfumes', 'عطور وتجميل', 'Perfumes & Beauty'),
    ('fashion', 'أزياء وحقائب', 'Fashion & Bags'),
    ('home', 'المنزل والمطبخ', 'Home & Kitchen'),
  ];

  void _confirmDeleteProduct(
    BuildContext context,
    WidgetRef ref,
    KuStrings s,
    ProductModel product,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.t('حذف المنتج', 'Delete Product')),
        content: Text(
          s.t('هل أنت متأكد من حذف "${product.titleAr}" نهائياً؟',
              'Permanently delete "${product.titleEn}"?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: KuColors.danger,
              minimumSize: const Size(96, 40),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref
                  .read(merchantWorkspaceProvider.notifier)
                  .deleteProduct(product.id);
            },
            child: Text(s.confirm),
          ),
        ],
      ),
    );
  }

  void _openProductEditor(
    BuildContext context,
    WidgetRef ref,
    KuStrings s, {
    ProductModel? existing,
  }) {
    final titleArCtrl = TextEditingController(text: existing?.titleAr ?? '');
    final titleEnCtrl = TextEditingController(text: existing?.titleEn ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final brandCtrl = TextEditingController(text: existing?.brand ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final priceCtrl =
        TextEditingController(text: existing?.priceIqd.toString() ?? '');
    final origPriceCtrl = TextEditingController(
        text: existing?.originalPriceIqd?.toString() ?? '');
    final stockCtrl =
        TextEditingController(text: existing?.stock.toString() ?? '10');
    String categoryId = _categories.any((c) => c.$1 == existing?.categoryId)
        ? existing!.categoryId
        : 'electronics';
    final List<String> imageUrls =
        List<String>.from(existing?.imageUrls ?? const []);
    bool submitForReview = true;
    bool pickingImage = false;
    bool saving = false;
    final picker = ImagePicker();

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
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null
                      ? s.t('إضافة منتج جديد', 'Add New Product')
                      : s.t('تعديل المنتج', 'Edit Product'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),

                // Product Images Uploader
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${s.t('صور المنتج', 'Product Photos')} (${imageUrls.length}/4)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: (pickingImage || imageUrls.length >= 4)
                          ? null
                          : () async {
                              setModalState(() => pickingImage = true);
                              try {
                                final file = await picker.pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 720,
                                  maxHeight: 720,
                                  imageQuality: 68,
                                );
                                if (file != null) {
                                  final bytes = await file.readAsBytes();
                                  final dataUri =
                                      'data:image/jpeg;base64,${base64Encode(bytes)}';
                                  setModalState(() => imageUrls.add(dataUri));
                                }
                              } finally {
                                setModalState(() => pickingImage = false);
                              }
                            },
                      icon: pickingImage
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_photo_alternate_outlined,
                              color: KuColors.accent),
                      label: Text(
                        s.t('رفع صورة من الجهاز', 'Upload Photo'),
                        style: const TextStyle(
                          color: KuColors.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                if (imageUrls.isNotEmpty) ...[
                  SizedBox(
                    height: 82,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: imageUrls.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: KuProductImage(
                              source: imageUrls[idx],
                              width: 80,
                              height: 80,
                            ),
                          ),
                          Positioned(
                            top: 2,
                            left: 2,
                            child: InkWell(
                              onTap: () =>
                                  setModalState(() => imageUrls.removeAt(idx)),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close_rounded,
                                    color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                DropdownButtonFormField<String>(
                  initialValue: categoryId,
                  decoration: InputDecoration(
                    labelText: s.t('قسم المنتج', 'Product Category'),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: _categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.$1,
                          child: Text(s.isArabic ? c.$2 : c.$3),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => categoryId = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleArCtrl,
                  decoration: InputDecoration(
                      labelText: s.t('اسم المنتج (عربي) *', 'Title (Arabic) *')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleEnCtrl,
                  decoration: InputDecoration(
                      labelText: s.t('اسم المنتج (إنجليزي)', 'Title (English)')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration:
                      InputDecoration(labelText: s.t('الوصف', 'Description')),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                            labelText: s.t('السعر (د.ع) *', 'Price (IQD) *')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: origPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                            labelText:
                                s.t('السعر قبل الخصم', 'Original Price')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                            labelText: s.t('الكمية في المخزون', 'Stock Qty')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: brandCtrl,
                        decoration: InputDecoration(
                            labelText: s.t('العلامة التجارية', 'Brand')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: skuCtrl,
                  decoration:
                      const InputDecoration(labelText: 'SKU (اختياري)'),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: KuColors.accent,
                  value: submitForReview,
                  onChanged: (v) => setModalState(() => submitForReview = v),
                  title: Text(
                    s.t('إرسال للمراجعة الإدارية للنشر',
                        'Submit for Admin approval'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KuColors.accent,
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
                          final origPrice =
                              int.tryParse(origPriceCtrl.text.trim());
                          final stock =
                              int.tryParse(stockCtrl.text.trim()) ?? 0;
                          if (titleArCtrl.text.trim().isEmpty || price <= 0) {
                            return;
                          }
                          setModalState(() => saving = true);
                          await ref
                              .read(merchantWorkspaceProvider.notifier)
                              .saveProduct(
                                existingId: existing?.id,
                                titleAr: titleArCtrl.text,
                                titleEn: titleEnCtrl.text.trim().isEmpty
                                    ? titleArCtrl.text
                                    : titleEnCtrl.text,
                                description: descCtrl.text,
                                categoryId: categoryId,
                                brand: brandCtrl.text,
                                sku: skuCtrl.text,
                                priceIqd: price,
                                originalPriceIqd:
                                    (origPrice != null && origPrice > price)
                                        ? origPrice
                                        : null,
                                stock: stock,
                                imageUrls: imageUrls,
                                submitForReview: submitForReview,
                              );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(s.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(merchantWorkspaceProvider);

    return Scaffold(
      bottomNavigationBar: const MerchantShellNav(currentIndex: 1),
      appBar: AppBar(
        title: Text(s.t('المنتجات والمخزون', 'Products & Inventory')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: KuColors.accent,
        foregroundColor: Colors.white,
        onPressed: () => _openProductEditor(context, ref, s),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.t('منتج جديد', 'Add Product')),
      ),
      body: RefreshIndicator(
        color: KuColors.accent,
        onRefresh: () =>
            ref.read(merchantWorkspaceProvider.notifier).loadMerchantData(),
        child: ws.products.isEmpty
            ? KuEmptyState(
                icon: Icons.inventory_2_outlined,
                title: s.t('لا توجد منتجات في متجرك بعد', 'No products yet'),
                subtitle: s.t(
                  'أضف منتجك الأول مع الصور والسعر بالدينار العراقي وكمية المخزون لإرساله للمراجعة والنشر.',
                  'Add your first product with photos, IQD pricing, and stock count.',
                ),
                actionLabel: s.t('إضافة منتج الآن', 'Add First Product'),
                onAction: () => _openProductEditor(context, ref, s),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                itemCount: ws.products.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final p = ws.products[i];
                  final statusChip = switch (p.status) {
                    ProductStatus.published => KuStatusChip.success(
                        s.isArabic ? p.status.labelAr : p.status.labelEn),
                    ProductStatus.rejected => KuStatusChip.danger(
                        s.isArabic ? p.status.labelAr : p.status.labelEn),
                    _ => KuStatusChip.warning(
                        s.isArabic ? p.status.labelAr : p.status.labelEn),
                  };

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.localizedTitle(isArabic: s.isArabic),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      KuCurrency.format(p.priceIqd,
                                          isArabic: s.isArabic),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: KuColors.accent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              statusChip,
                            ],
                          ),
                          const Divider(height: 18),
                          Row(
                            children: [
                              Text(
                                '${s.t('المخزون', 'Stock')}: ${p.stock}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: p.stock <= 5
                                      ? KuColors.danger
                                      : KuColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline,
                                    size: 20),
                                onPressed: p.stock > 0
                                    ? () => ref
                                        .read(
                                            merchantWorkspaceProvider.notifier)
                                        .adjustStock(p, p.stock - 1)
                                    : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline,
                                    size: 20, color: KuColors.accent),
                                onPressed: () => ref
                                    .read(merchantWorkspaceProvider.notifier)
                                    .adjustStock(p, p.stock + 1),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () => _openProductEditor(
                                    context, ref, s,
                                    existing: p),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    size: 20, color: KuColors.danger),
                                onPressed: () =>
                                    _confirmDeleteProduct(context, ref, s, p),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
