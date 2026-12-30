import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';
import '../../../storefront/presentation/widgets/customer_shell_nav.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final orders = ref.watch(customerStoreProvider).orders;

    return Scaffold(
      bottomNavigationBar: const CustomerShellNav(currentIndex: 3),
      appBar: AppBar(title: Text(s.orders)),
      body: orders.isEmpty
          ? KuEmptyState(
              icon: Icons.receipt_long_outlined,
              title: s.t('لا توجد طلبات حتى الآن', 'No orders yet'),
              subtitle: s.t(
                'ستظهر جميع طلباتك هنا مع تتبع مباشر لحالتها من التأكيد حتى التوصيل.',
                'Your orders will appear here with live status tracking.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final order = orders[i];
                final chip = switch (order.status) {
                  OrderStatus.delivered =>
                    KuStatusChip.success(order.status.label(isArabic: s.isArabic)),
                  OrderStatus.cancelled || OrderStatus.refunded =>
                    KuStatusChip.danger(order.status.label(isArabic: s.isArabic)),
                  _ => KuStatusChip.accent(order.status.label(isArabic: s.isArabic)),
                };

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.orderNumber,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            chip,
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${order.storeName} • ${order.deliveryAddress}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: KuColors.textSecondary,
                          ),
                        ),
                        const Divider(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              KuCurrency.format(order.totalIqd, isArabic: s.isArabic),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: KuColors.accent,
                              ),
                            ),
                            if (order.status == OrderStatus.pending)
                              TextButton(
                                onPressed: () => ref
                                    .read(customerStoreProvider.notifier)
                                    .cancelOrder(
                                      order,
                                      s.t('إلغاء بطلب من العميل', 'Cancelled by customer'),
                                    ),
                                child: Text(
                                  s.t('إلغاء الطلب', 'Cancel Order'),
                                  style: const TextStyle(
                                    color: KuColors.danger,
                                    fontWeight: FontWeight.w800,
                                  ),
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
    );
  }
}
