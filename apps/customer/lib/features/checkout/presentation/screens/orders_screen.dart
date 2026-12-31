import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';
import '../../../storefront/presentation/widgets/customer_shell_nav.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _filter = 'all'; // all | active | completed | cancelled

  void _confirmCancelOrder(OrderModel order, KuStrings s) {
    final reasonCtrl = TextEditingController(
      text: s.t('تغيير الرأي / تعديل الطلب', 'Changed mind / updating order'),
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.t('تأكيد إلغاء الطلب', 'Confirm Order Cancellation')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.t('هل تريد إلغاء الطلب ${order.orderNumber}؟',
                  'Cancel order ${order.orderNumber}?'),
              style: const TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(
                labelText: s.t('سبب الإلغاء (اختياري)', 'Reason (optional)'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: KuColors.danger,
              minimumSize: const Size(100, 40),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(customerStoreProvider.notifier).cancelOrder(
                    order,
                    reasonCtrl.text.trim().isEmpty
                        ? s.t('إلغاء بطلب من العميل', 'Cancelled by customer')
                        : reasonCtrl.text.trim(),
                  );
            },
            child: Text(s.t('تأكيد الإلغاء', 'Cancel Order')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allOrders = ref.watch(customerStoreProvider).orders;
    final subtleBorder = isDark ? KuColors.darkBorder : KuColors.border;

    final orders = allOrders.where((o) {
      return switch (_filter) {
        'active' => o.status == OrderStatus.pending ||
            o.status == OrderStatus.confirmed ||
            o.status == OrderStatus.preparing ||
            o.status == OrderStatus.shipped,
        'completed' => o.status == OrderStatus.delivered,
        'cancelled' =>
          o.status == OrderStatus.cancelled || o.status == OrderStatus.refunded,
        _ => true,
      };
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? KuColors.darkBg : const Color(0xFFF7F7FA),
      bottomNavigationBar: const CustomerShellNav(currentIndex: 3),
      appBar: AppBar(title: Text(s.orders)),
      body: Column(
        children: [
          // Status Filter Tabs
          if (allOrders.isNotEmpty)
            SizedBox(
              height: 46,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  ('all', s.t('الكل (${allOrders.length})', 'All')),
                  ('active', s.t('قيد التنفيذ', 'Active')),
                  ('completed', s.t('المكتملة', 'Completed')),
                  ('cancelled', s.t('الملغية', 'Cancelled')),
                ].map((tab) {
                  final sel = _filter == tab.$1;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(tab.$2),
                      selected: sel,
                      selectedColor: KuColors.charcoal,
                      labelStyle: TextStyle(
                        color: sel ? Colors.white : null,
                        fontWeight: FontWeight.w800,
                      ),
                      onSelected: (_) => setState(() => _filter = tab.$1),
                    ),
                  );
                }).toList(),
              ),
            ),

          Expanded(
            child: RefreshIndicator(
              color: KuColors.accent,
              onRefresh: () => ref
                  .read(customerStoreProvider.notifier)
                  .loadUserCommerceData(),
              child: orders.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.62,
                          child: KuEmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: s.t('لا توجد طلبات هنا', 'No orders found'),
                            subtitle: s.t(
                              'ستظهر جميع طلباتك هنا مع تتبع مباشر لحالتها من التأكيد حتى التوصيل لباب منزلك.',
                              'Your orders will appear here with live step-by-step tracking.',
                            ),
                            actionLabel:
                                s.t('تصفح المنتجات', 'Browse Products'),
                            onAction: () => context.go('/home'),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final order = orders[i];
                        final chip = switch (order.status) {
                          OrderStatus.delivered => KuStatusChip.success(
                              order.status.label(isArabic: s.isArabic)),
                          OrderStatus.cancelled || OrderStatus.refunded =>
                            KuStatusChip.danger(
                                order.status.label(isArabic: s.isArabic)),
                          _ => KuStatusChip.accent(
                              order.status.label(isArabic: s.isArabic)),
                        };

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: subtleBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    order.orderNumber,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  chip,
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${order.storeName} • ${order.deliveryAddress}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: KuColors.textSecondary,
                                ),
                              ),

                              // Visual Order Progress Timeline
                              if (order.status != OrderStatus.cancelled &&
                                  order.status != OrderStatus.refunded) ...[
                                const SizedBox(height: 14),
                                _OrderTimelineBar(
                                  status: order.status,
                                  isArabic: s.isArabic,
                                ),
                              ],

                              // Order Items List
                              if (order.items.isNotEmpty) ...[
                                const Divider(height: 22),
                                ...order.items.map(
                                  (item) => Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: KuProductImage(
                                            source: item.imageUrl,
                                            width: 40,
                                            height: 40,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            '${item.title} × ${item.quantity}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          KuCurrency.format(
                                            item.lineTotalIqd,
                                            isArabic: s.isArabic,
                                          ),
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

                              const Divider(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.total,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: KuColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          KuCurrency.format(order.totalIqd,
                                              isArabic: s.isArabic),
                                          style: const TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w900,
                                            color: KuColors.accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                    ),
                                    onPressed: () {
                                      final count = ref
                                          .read(customerStoreProvider.notifier)
                                          .reorder(order);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          behavior: SnackBarBehavior.floating,
                                          content: Text(
                                            count > 0
                                                ? s.t(
                                                    'تمت إعادة إضافة المنتجات إلى السلة',
                                                    'Items re-added to cart')
                                                : s.t(
                                                    'المنتجات غير متوفرة حالياً',
                                                    'Items currently unavailable'),
                                          ),
                                        ),
                                      );
                                      if (count > 0) context.go('/cart');
                                    },
                                    icon: const Icon(Icons.replay_rounded,
                                        size: 16),
                                    label: Text(
                                      s.t('إعادة الطلب', 'Reorder'),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  if (order.status == OrderStatus.pending) ...[
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () =>
                                          _confirmCancelOrder(order, s),
                                      child: Text(
                                        s.t('إلغاء', 'Cancel'),
                                        style: const TextStyle(
                                          color: KuColors.danger,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTimelineBar extends StatelessWidget {
  final OrderStatus status;
  final bool isArabic;

  const _OrderTimelineBar({required this.status, required this.isArabic});

  int get _stepIndex => switch (status) {
        OrderStatus.pending => 0,
        OrderStatus.confirmed => 1,
        OrderStatus.preparing => 2,
        OrderStatus.shipped => 3,
        OrderStatus.delivered => 4,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final labels = isArabic
        ? ['مراجعة', 'تأكيد', 'تجهيز', 'شحن', 'توصيل']
        : ['Placed', 'Confirmed', 'Packing', 'Shipped', 'Delivered'];
    final activeIdx = _stepIndex;

    return Column(
      children: [
        Row(
          children: List.generate(labels.length * 2 - 1, (idx) {
            if (idx.isOdd) {
              final lineStep = idx ~/ 2;
              final done = lineStep < activeIdx;
              return Expanded(
                child: Container(
                  height: 3,
                  color: done ? KuColors.accent : KuColors.border,
                ),
              );
            }
            final step = idx ~/ 2;
            final reached = step <= activeIdx;
            return Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: reached ? KuColors.accent : KuColors.surfaceSecondary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: reached ? KuColors.accent : KuColors.border,
                ),
              ),
              child: Icon(
                reached ? Icons.check_rounded : Icons.circle,
                size: reached ? 12 : 5,
                color: reached ? Colors.white : KuColors.textMuted,
              ),
            );
          }),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            labels.length,
            (i) => Text(
              labels[i],
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    i <= activeIdx ? FontWeight.w900 : FontWeight.w600,
                color: i <= activeIdx ? KuColors.accent : KuColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
