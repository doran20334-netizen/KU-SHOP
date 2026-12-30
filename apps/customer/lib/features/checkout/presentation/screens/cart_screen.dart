import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';
import '../../../storefront/presentation/widgets/customer_shell_nav.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final TextEditingController _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon(KuStrings s) async {
    final ok = await ref
        .read(customerStoreProvider.notifier)
        .applyCouponCode(_couponCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? s.t('تم تطبيق الكوبون بنجاح', 'Coupon applied successfully')
              : s.t('رمز الكوبون غير صالح أو لم يستوفِ الحد الأدنى',
                  'Invalid or ineligible coupon code'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final store = ref.watch(customerStoreProvider);
    final session = ref.watch(kuSessionProvider);

    return Scaffold(
      bottomNavigationBar: const CustomerShellNav(currentIndex: 2),
      appBar: AppBar(title: Text('${s.cart} (${store.cartCount})')),
      body: store.cart.isEmpty
          ? KuEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: s.t('سلة التسوق فارغة', 'Your cart is empty'),
              subtitle: s.t(
                'أضف منتجاتك المفضلة من المتجر لتظهر هنا مع حساب دقيق بالدينار العراقي.',
                'Add products from the marketplace to see them here with live IQD totals.',
              ),
              actionLabel: s.t('تصفح المتجر', 'Browse Marketplace'),
              onAction: () => context.go('/home'),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: store.cart.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      if (index == store.cart.length) {
                        return Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _couponCtrl,
                                textCapitalization: TextCapitalization.characters,
                                decoration: InputDecoration(
                                  hintText: s.t('رمز كوبون الخصم', 'Promo code'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 104,
                              child: ElevatedButton(
                                onPressed: () => _applyCoupon(s),
                                child: Text(s.t('تطبيق', 'Apply')),
                              ),
                            ),
                          ],
                        );
                      }

                      final item = store.cart[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(KuRadius.md),
                          border: Border.all(color: KuColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: KuColors.surfaceSecondary,
                                borderRadius: BorderRadius.circular(KuRadius.sm),
                              ),
                              child: const Icon(Icons.inventory_2_outlined,
                                  color: KuColors.textMuted),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.localizedTitle(isArabic: s.isArabic),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  if (item.variantLabel != null)
                                    Text(
                                      item.variantLabel!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: KuColors.textSecondary,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    KuCurrency.format(
                                      item.lineTotalIqd,
                                      isArabic: s.isArabic,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: KuColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      size: 20, color: KuColors.textMuted),
                                  onPressed: () => ref
                                      .read(customerStoreProvider.notifier)
                                      .removeCartLine(item.key),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline,
                                          size: 20),
                                      onPressed: () => ref
                                          .read(customerStoreProvider.notifier)
                                          .updateCartQty(item.key, -1),
                                    ),
                                    Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline,
                                          size: 20, color: KuColors.accent),
                                      onPressed: () => ref
                                          .read(customerStoreProvider.notifier)
                                          .updateCartQty(item.key, 1),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: KuColors.border)),
                  ),
                  child: Column(
                    children: [
                      _Row(s.subtotal,
                          KuCurrency.format(store.subtotalIqd, isArabic: s.isArabic)),
                      const SizedBox(height: 4),
                      _Row(s.shipping,
                          KuCurrency.format(store.shippingIqd, isArabic: s.isArabic)),
                      if (store.discountIqd > 0) ...[
                        const SizedBox(height: 4),
                        _Row(
                          s.discount,
                          '- ${KuCurrency.format(store.discountIqd, isArabic: s.isArabic)}',
                          color: KuColors.success,
                        ),
                      ],
                      const Divider(height: 16),
                      _Row(
                        s.total,
                        KuCurrency.format(store.totalIqd, isArabic: s.isArabic),
                        bold: true,
                        color: KuColors.accent,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          if (!session.isAuthenticated) {
                            context.push('/login');
                          } else {
                            context.push('/checkout');
                          }
                        },
                        child: Text(
                          session.isAuthenticated
                              ? s.t('المتابعة لإتمام الطلب', 'Proceed to Checkout')
                              : s.t('سجل الدخول لإتمام الطلب', 'Sign In to Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _Row(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            fontSize: bold ? 15.5 : 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: bold ? 17 : 13.5,
            color: color,
          ),
        ),
      ],
    );
  }
}
