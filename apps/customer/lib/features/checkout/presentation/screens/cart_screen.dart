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
  bool _applyingCoupon = false;

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon(KuStrings s, [String? presetCode]) async {
    if (presetCode != null) {
      _couponCtrl.text = presetCode;
    }
    setState(() => _applyingCoupon = true);
    final err = await ref
        .read(customerStoreProvider.notifier)
        .applyCouponWithFeedback(_couponCtrl.text, isArabic: s.isArabic);
    if (!mounted) return;
    setState(() => _applyingCoupon = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          err ?? s.t('تم تطبيق كوبون الخصم بنجاح 🎉', 'Coupon applied! 🎉'),
        ),
      ),
    );
  }

  void _confirmClearCart(KuStrings s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.t('إفراغ السلة', 'Clear Cart')),
        content: Text(
          s.t('هل تريد إزالة جميع المنتجات من سلة التسوق؟',
              'Remove all items from your shopping cart?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: KuColors.danger,
              minimumSize: const Size(90, 40),
            ),
            onPressed: () {
              ref.read(customerStoreProvider.notifier).clearCart();
              Navigator.of(ctx).pop();
            },
            child: Text(s.confirm),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final store = ref.watch(customerStoreProvider);
    final session = ref.watch(kuSessionProvider);
    final subtleBorder = isDark ? KuColors.darkBorder : KuColors.border;

    return Scaffold(
      backgroundColor: isDark ? KuColors.darkBg : const Color(0xFFF7F7FA),
      bottomNavigationBar: const CustomerShellNav(currentIndex: 2),
      appBar: AppBar(
        title: Text('${s.cart} (${store.cartCount})'),
        actions: [
          if (store.cart.isNotEmpty)
            IconButton(
              tooltip: s.t('إفراغ السلة', 'Clear Cart'),
              icon: const Icon(Icons.delete_sweep_outlined,
                  color: KuColors.danger),
              onPressed: () => _confirmClearCart(s),
            ),
        ],
      ),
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
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      // Promo Code & Coupons Card
                      if (index == store.cart.length) {
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: subtleBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.local_offer_outlined,
                                      size: 18, color: KuColors.accent),
                                  const SizedBox(width: 6),
                                  Text(
                                    s.t('كوبون الخصم', 'Promo Code'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (store.appliedCoupon != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: KuColors.success
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: KuColors.success
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded,
                                          color: KuColors.success, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${store.appliedCoupon!.code} — ${s.isArabic ? store.appliedCoupon!.titleAr : store.appliedCoupon!.titleEn}',
                                          style: const TextStyle(
                                            color: KuColors.success,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.close_rounded,
                                            size: 18, color: KuColors.danger),
                                        onPressed: () => ref
                                            .read(
                                                customerStoreProvider.notifier)
                                            .removeCoupon(),
                                      ),
                                    ],
                                  ),
                                )
                              else ...[
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _couponCtrl,
                                        textCapitalization:
                                            TextCapitalization.characters,
                                        decoration: InputDecoration(
                                          hintText: s.t('أدخل الكود (مثال: KU10)',
                                              'Enter code (e.g. KU10)'),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 96,
                                      height: 50,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: KuColors.charcoal,
                                        ),
                                        onPressed: _applyingCoupon
                                            ? null
                                            : () => _applyCoupon(s),
                                        child: _applyingCoupon
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : Text(s.t('تطبيق', 'Apply')),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: ['KU10', 'IRAQ25', 'VIP15']
                                      .map(
                                        (code) => ActionChip(
                                          visualDensity: VisualDensity.compact,
                                          avatar: const Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 13,
                                              color: KuColors.accent),
                                          label: Text(
                                            code,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          onPressed: _applyingCoupon
                                              ? null
                                              : () => _applyCoupon(s, code),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        );
                      }

                      final item = store.cart[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: subtleBorder),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  context.push('/product/${item.product.id}'),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  color: KuColors.surfaceSecondary,
                                  child: KuProductImage(
                                    source: item.product.imageUrls.isNotEmpty
                                        ? item.product.imageUrls.first
                                        : null,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    context.push('/product/${item.product.id}'),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.storeName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: KuColors.textMuted,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      item.product
                                          .localizedTitle(isArabic: s.isArabic),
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
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      size: 20, color: KuColors.danger),
                                  onPressed: () => ref
                                      .read(customerStoreProvider.notifier)
                                      .removeCartLine(item.key),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? KuColors.darkBg
                                        : KuColors.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: subtleBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.remove_rounded,
                                            size: 16),
                                        onPressed: () => ref
                                            .read(
                                                customerStoreProvider.notifier)
                                            .updateCartQty(item.key, -1),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.add_rounded,
                                            size: 16, color: KuColors.accent),
                                        onPressed: () => ref
                                            .read(
                                                customerStoreProvider.notifier)
                                            .updateCartQty(item.key, 1),
                                      ),
                                    ],
                                  ),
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
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(top: BorderSide(color: subtleBorder)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _Row(
                        s.subtotal,
                        KuCurrency.format(store.subtotalIqd,
                            isArabic: s.isArabic),
                      ),
                      const SizedBox(height: 4),
                      _Row(
                        '${s.shipping} (${store.selectedGovernorate.label(isArabic: s.isArabic)})',
                        KuCurrency.format(store.shippingIqd,
                            isArabic: s.isArabic),
                      ),
                      if (store.discountIqd > 0) ...[
                        const SizedBox(height: 4),
                        _Row(
                          '${s.discount} (${store.appliedCoupon?.code ?? ''})',
                          '- ${KuCurrency.format(store.discountIqd, isArabic: s.isArabic)}',
                          color: KuColors.success,
                        ),
                      ],
                      const Divider(height: 18),
                      _Row(
                        s.total,
                        KuCurrency.format(store.totalIqd, isArabic: s.isArabic),
                        bold: true,
                        color: KuColors.accent,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KuColors.accent,
                        ),
                        icon: Icon(
                          session.isAuthenticated
                              ? Icons.lock_outline_rounded
                              : Icons.login_rounded,
                          size: 19,
                        ),
                        onPressed: () {
                          if (!session.isAuthenticated) {
                            context.push('/login');
                          } else {
                            context.push('/checkout');
                          }
                        },
                        label: Text(
                          session.isAuthenticated
                              ? s.t('المتابعة لإتمام الطلب',
                                  'Proceed to Checkout')
                              : s.t('سجل الدخول لإتمام الطلب',
                                  'Sign In to Checkout'),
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
