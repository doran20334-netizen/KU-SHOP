import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _placing = false;

  void _showAddAddressModal(KuStrings s) {
    final user = ref.read(kuSessionProvider).user;
    final labelCtrl = TextEditingController(text: s.t('المنزل', 'Home'));
    final districtCtrl = TextEditingController();
    final landmarkCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');
    KuGovernorate gov = ref.read(customerStoreProvider).selectedGovernorate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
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
                s.t('إضافة عنوان توصيل جديد', 'Add Delivery Address'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: labelCtrl,
                decoration: InputDecoration(
                  labelText: s.t('تسمية العنوان (المنزل / العمل)', 'Label'),
                  prefixIcon: const Icon(Icons.bookmark_border_rounded),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<KuGovernorate>(
                initialValue: gov,
                decoration: InputDecoration(
                  labelText: s.t('المحافظة', 'Governorate'),
                  prefixIcon: const Icon(Icons.location_city_rounded),
                ),
                items: kKuIraqGovernorates
                    .map((g) => DropdownMenuItem(
                          value: g,
                          child: Text(g.label(isArabic: s.isArabic)),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) gov = v;
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: districtCtrl,
                decoration: InputDecoration(
                  labelText: s.t('المنطقة / الحي *', 'District *'),
                  prefixIcon: const Icon(Icons.map_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: landmarkCtrl,
                decoration: InputDecoration(
                  labelText: s.t('أقرب نقطة دالة *', 'Nearest Landmark *'),
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 10),
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: '077X XXX XXXX',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: KuColors.accent,
                ),
                onPressed: () async {
                  if (districtCtrl.text.trim().isEmpty ||
                      landmarkCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          s.t('يرجى إدخال المنطقة وأقرب نقطة دالة',
                              'Please enter district and nearest landmark'),
                        ),
                      ),
                    );
                    return;
                  }
                  ref.read(customerStoreProvider.notifier).setGovernorate(gov);
                  await ref.read(customerStoreProvider.notifier).addAddress(
                        label: labelCtrl.text.trim().isEmpty
                            ? s.t('المنزل', 'Home')
                            : labelCtrl.text.trim(),
                        governorate: gov.label(isArabic: s.isArabic),
                        district: districtCtrl.text.trim(),
                        nearestLandmark: landmarkCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: Text(s.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmOrder(KuStrings s) async {
    final store = ref.read(customerStoreProvider);
    if (store.selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            s.t('يرجى إضافة عنوان توصيل أولاً',
                'Please add a delivery address first'),
          ),
        ),
      );
      _showAddAddressModal(s);
      return;
    }
    setState(() => _placing = true);
    final order =
        await ref.read(customerStoreProvider.notifier).placeCodOrder();
    if (!mounted) return;
    setState(() => _placing = false);
    if (order != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            s.t(
              'تم تأكيد طلبك بنجاح برقم ${order.orderNumber} 🎉',
              'Order ${order.orderNumber} placed successfully 🎉',
            ),
          ),
        ),
      );
      context.go('/orders');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            s.t('تعذر إتمام الطلب حالياً، يرجى التحقق من اتصالك والمحاولة مجدداً',
                'Could not place order right now. Please try again.'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final store = ref.watch(customerStoreProvider);
    final subtleBorder = isDark ? KuColors.darkBorder : KuColors.border;

    if (store.cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.t('إتمام الطلب', 'Checkout'))),
        body: KuEmptyState(
          icon: Icons.shopping_bag_outlined,
          title: s.t('لا توجد منتجات لإتمام الطلب', 'No items to checkout'),
          subtitle: s.t('أضف منتجات إلى سلتك أولاً لإتمام عملية الشراء.',
              'Add products to your cart before checking out.'),
          actionLabel: s.t('تصفح المتجر', 'Browse Marketplace'),
          onAction: () => context.go('/home'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? KuColors.darkBg : const Color(0xFFF7F7FA),
      appBar: AppBar(title: Text(s.t('إتمام الطلب', 'Checkout'))),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Address Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.t('عنوان التوصيل', 'Delivery Address'),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showAddAddressModal(s),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(s.t('إضافة عنوان', 'Add Address')),
                    ),
                  ],
                ),
                if (store.addresses.isEmpty)
                  OutlinedButton.icon(
                    onPressed: () => _showAddAddressModal(s),
                    icon: const Icon(Icons.add_location_alt_outlined,
                        color: KuColors.accent),
                    label: Text(s.t('أضف عنوان التوصيل الخاص بك',
                        'Add your delivery address')),
                  )
                else
                  ...store.addresses.map((addr) {
                    final selected = addr.id == store.selectedAddress?.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: selected ? KuColors.accent : subtleBorder,
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => ref
                            .read(customerStoreProvider.notifier)
                            .selectAddress(addr.id),
                        leading: Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color:
                              selected ? KuColors.accent : KuColors.textMuted,
                        ),
                        title: Text(addr.label,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                          '${addr.formatted}${addr.phone.isNotEmpty ? '\n${addr.phone}' : ''}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 19, color: KuColors.textMuted),
                          onPressed: () => ref
                              .read(customerStoreProvider.notifier)
                              .deleteAddress(addr.id),
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 18),

                // 2. Delivery Speed Selector Cards (No deprecated RadioListTile)
                Text(
                  s.t('سرعة التوصيل', 'Delivery Speed'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                _DeliveryOptionTile(
                  selected: !store.isExpressDelivery,
                  icon: Icons.local_shipping_outlined,
                  title: s.t('توصيل اعتيادي (1 - 3 أيام)', 'Standard (1-3 days)'),
                  priceLabel: KuCurrency.format(
                    store.selectedGovernorate.standardShippingIqd,
                    isArabic: s.isArabic,
                  ),
                  onTap: () => ref
                      .read(customerStoreProvider.notifier)
                      .setDeliverySpeed(express: false),
                ),
                const SizedBox(height: 8),
                _DeliveryOptionTile(
                  selected: store.isExpressDelivery,
                  icon: Icons.bolt_rounded,
                  title: s.t('توصيل سريع (خلال 24 ساعة)', 'Express (24 hours)'),
                  priceLabel: KuCurrency.format(
                    store.selectedGovernorate.expressShippingIqd,
                    isArabic: s.isArabic,
                  ),
                  onTap: () => ref
                      .read(customerStoreProvider.notifier)
                      .setDeliverySpeed(express: true),
                ),

                const SizedBox(height: 18),

                // 3. Payment Method
                Text(
                  s.t('طريقة الدفع', 'Payment Method'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: KuColors.accent, width: 1.6),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.payments_outlined,
                        color: KuColors.accent),
                    title: Text(
                      s.cashOnDelivery,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      s.t(
                        'ادفع نقداً بالدينار العراقي عند استلام طلبك ومعاينته',
                        'Pay in IQD upon delivery & inspection',
                      ),
                    ),
                    trailing: const Icon(Icons.check_circle_rounded,
                        color: KuColors.accent),
                  ),
                ),

                const SizedBox(height: 18),

                // 4. Order Items Review Summary
                Text(
                  '${s.t('مراجعة المنتجات', 'Order Items')} (${store.cartCount})',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: subtleBorder),
                  ),
                  child: Column(
                    children: store.cart
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: KuProductImage(
                                    source: item.product.imageUrls.isNotEmpty
                                        ? item.product.imageUrls.first
                                        : null,
                                    width: 44,
                                    height: 44,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.localizedTitle(
                                            isArabic: s.isArabic),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      Text(
                                        '× ${item.quantity}${item.variantLabel != null ? ' • ${item.variantLabel}' : ''}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: KuColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  KuCurrency.format(item.lineTotalIqd,
                                      isArabic: s.isArabic),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),

          // Sticky Summary & Confirm Order Footer
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(top: BorderSide(color: subtleBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.total,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        KuCurrency.format(store.totalIqd, isArabic: s.isArabic),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: KuColors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KuColors.accent,
                    ),
                    onPressed: _placing ? null : () => _confirmOrder(s),
                    icon: _placing
                        ? const SizedBox.shrink()
                        : const Icon(Icons.check_circle_outline_rounded,
                            size: 20),
                    label: _placing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(s.t('تأكيد وإرسال الطلب', 'Confirm Order')),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryOptionTile extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String priceLabel;
  final VoidCallback onTap;

  const _DeliveryOptionTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.priceLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? KuColors.accent
                : (isDark ? KuColors.darkBorder : KuColors.border),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? KuColors.accent : KuColors.textMuted,
              size: 20,
            ),
            const SizedBox(width: 10),
            Icon(icon, size: 19, color: KuColors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ),
            Text(
              priceLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: KuColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
