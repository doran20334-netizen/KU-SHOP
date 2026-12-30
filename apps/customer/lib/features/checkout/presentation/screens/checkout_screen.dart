import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _placing = false;

  void _showAddAddressModal(KuStrings s) {
    final labelCtrl = TextEditingController(text: s.t('المنزل', 'Home'));
    final districtCtrl = TextEditingController();
    final landmarkCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    KuGovernorate gov = ref.read(customerStoreProvider).selectedGovernorate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.t('إضافة عنوان توصيل جديد', 'Add Delivery Address'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: labelCtrl,
                decoration: InputDecoration(labelText: s.t('تسمية العنوان', 'Label')),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<KuGovernorate>(
                initialValue: gov,
                decoration: InputDecoration(labelText: s.t('المحافظة', 'Governorate')),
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
                decoration: InputDecoration(labelText: s.t('المنطقة / الحي', 'District')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: landmarkCtrl,
                decoration: InputDecoration(
                    labelText: s.t('أقرب نقطة دالة', 'Nearest Landmark')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: '+964 7XX XXX XXXX'),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () async {
                  if (districtCtrl.text.trim().isEmpty ||
                      landmarkCtrl.text.trim().isEmpty) {
                    return;
                  }
                  await ref.read(customerStoreProvider.notifier).addAddress(
                        label: labelCtrl.text.trim(),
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
          content: Text(
            s.t('يرجى إضافة عنوان توصيل أولاً', 'Please add a delivery address first'),
          ),
        ),
      );
      return;
    }
    setState(() => _placing = true);
    final order = await ref.read(customerStoreProvider.notifier).placeCodOrder();
    if (!mounted) return;
    setState(() => _placing = false);
    if (order != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              'تم تأكيد طلبك بنجاح برقم ${order.orderNumber}',
              'Order ${order.orderNumber} placed successfully',
            ),
          ),
        ),
      );
      context.go('/orders');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final store = ref.watch(customerStoreProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('إتمام الطلب', 'Checkout'))),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Address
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
                    icon: const Icon(Icons.location_on_outlined),
                    label: Text(s.t('أضف عنوانك الأول', 'Add your first address')),
                  )
                else
                  ...store.addresses.map((addr) {
                    final selected = addr.id == store.selectedAddress?.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(KuRadius.md),
                        side: BorderSide(
                          color: selected ? KuColors.accent : KuColors.border,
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
                          color: selected ? KuColors.accent : KuColors.textMuted,
                        ),
                        title: Text(addr.label,
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${addr.formatted}\n${addr.phone}'),
                      ),
                    );
                  }),

                const SizedBox(height: 18),

                // 2. Delivery Speed
                Text(
                  s.t('طريقة التوصيل', 'Delivery Method'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      RadioListTile<bool>(
                        activeColor: KuColors.accent,
                        value: false,
                        groupValue: store.isExpressDelivery,
                        onChanged: (_) => ref
                            .read(customerStoreProvider.notifier)
                            .setDeliverySpeed(express: false),
                        title: Text(s.t('توصيل عادي (1-3 أيام)', 'Standard (1-3 days)')),
                        secondary: Text(
                          KuCurrency.format(
                            store.selectedGovernorate.standardShippingIqd,
                            isArabic: s.isArabic,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const Divider(height: 1),
                      RadioListTile<bool>(
                        activeColor: KuColors.accent,
                        value: true,
                        groupValue: store.isExpressDelivery,
                        onChanged: (_) => ref
                            .read(customerStoreProvider.notifier)
                            .setDeliverySpeed(express: true),
                        title: Text(s.t('توصيل سريع (خلال 24 ساعة)', 'Express (24h)')),
                        secondary: Text(
                          KuCurrency.format(
                            store.selectedGovernorate.expressShippingIqd,
                            isArabic: s.isArabic,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 3. Payment Method (Real COD initially; online gateways clearly marked as upcoming)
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
                    borderRadius: BorderRadius.circular(KuRadius.md),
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
                        'Pay in IQD upon delivery',
                      ),
                    ),
                    trailing: const Icon(Icons.check_circle_rounded,
                        color: KuColors.accent),
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: KuColors.border)),
            ),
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
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: KuColors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _placing ? null : () => _confirmOrder(s),
                  child: _placing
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
        ],
      ),
    );
  }
}
