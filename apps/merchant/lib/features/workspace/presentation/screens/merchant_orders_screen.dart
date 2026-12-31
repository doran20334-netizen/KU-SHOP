import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/merchant_workspace_provider.dart';
import '../widgets/merchant_shell_nav.dart';

/// Section 6.E: Merchant Order Management with ordered item details & controlled OrderStatus state machine.
class MerchantOrdersScreen extends ConsumerWidget {
  const MerchantOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final orders = ref.watch(merchantWorkspaceProvider).orders;

    return Scaffold(
      bottomNavigationBar: const MerchantShellNav(currentIndex: 2),
      appBar: AppBar(title: Text(s.t('إدارة الطلبات الواردة', 'Incoming Orders'))),
      body: RefreshIndicator(
        color: KuColors.accent,
        onRefresh: () =>
            ref.read(merchantWorkspaceProvider.notifier).loadMerchantData(),
        child: orders.isEmpty
            ? KuEmptyState(
                icon: Icons.shopping_bag_outlined,
                title: s.t('لا توجد طلبات واردة بعد', 'No incoming orders yet'),
                subtitle: s.t(
                  'ستظهر هنا جميع طلبات عملاء كيو شوب لمتجرك لتأكيدها وتجهيزها وشحنها.',
                  'Customer orders for your store will appear here for fulfillment.',
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final order = orders[i];
                  final nextStates = order.status.allowedTransitions;
                  final statusChip = switch (order.status) {
                    OrderStatus.delivered => KuStatusChip.success(
                        order.status.label(isArabic: s.isArabic)),
                    OrderStatus.cancelled || OrderStatus.refunded =>
                      KuStatusChip.danger(
                          order.status.label(isArabic: s.isArabic)),
                    _ => KuStatusChip.accent(
                        order.status.label(isArabic: s.isArabic)),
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
                              statusChip,
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${order.customerName} • ${order.customerPhone}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            order.deliveryAddress,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: KuColors.textSecondary,
                            ),
                          ),
                          if (order.items.isNotEmpty) ...[
                            const Divider(height: 16),
                            ...order.items.map(
                              (item) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: KuProductImage(
                                        source: item.imageUrl,
                                        width: 34,
                                        height: 34,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${item.title} × ${item.quantity}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      KuCurrency.format(item.lineTotalIqd,
                                          isArabic: s.isArabic),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            '${s.total}: ${KuCurrency.format(order.totalIqd, isArabic: s.isArabic)}',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: KuColors.accent,
                            ),
                          ),
                          if (nextStates.isNotEmpty) ...[
                            const Divider(height: 18),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: nextStates.map((next) {
                                final isCancel = next == OrderStatus.cancelled;
                                return isCancel
                                    ? OutlinedButton(
                                        onPressed: () => ref
                                            .read(merchantWorkspaceProvider
                                                .notifier)
                                            .updateOrderStatus(
                                              order,
                                              next,
                                              reason: s.t('رفض من التاجر',
                                                  'Rejected by merchant'),
                                            ),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(0, 36),
                                          foregroundColor: KuColors.danger,
                                        ),
                                        child: Text(
                                          next.label(isArabic: s.isArabic),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      )
                                    : ElevatedButton(
                                        onPressed: () => ref
                                            .read(merchantWorkspaceProvider
                                                .notifier)
                                            .updateOrderStatus(order, next),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: KuColors.accent,
                                          minimumSize: const Size(0, 36),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14),
                                        ),
                                        child: Text(
                                          next.label(isArabic: s.isArabic),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      );
                              }).toList(),
                            ),
                          ],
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
