import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/merchant_workspace_provider.dart';
import '../widgets/merchant_shell_nav.dart';

class MerchantDashboardScreen extends ConsumerWidget {
  const MerchantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(merchantWorkspaceProvider);

    return Scaffold(
      bottomNavigationBar: const MerchantShellNav(currentIndex: 0),
      appBar: AppBar(
        title: const KuBrandMark(height: 28, badgeLabel: 'MERCHANT'),
        actions: [
          KuUpdateAppButton(
            onRefreshData: () =>
                ref.read(merchantWorkspaceProvider.notifier).loadMerchantData(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: KuLanguageButton()),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: KuColors.accent,
        onRefresh: () =>
            ref.read(merchantWorkspaceProvider.notifier).loadMerchantData(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Store Header Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: KuColors.charcoal,
                borderRadius: BorderRadius.circular(KuRadius.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          ws.store?.localizedName(isArabic: s.isArabic) ??
                              s.t('متجر التاجر', 'Merchant Store'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      KuStatusChip.accent(
                        s.t('صافي الأرباح المقدّر', 'Net Earnings'),
                      ),
                    ],
                  ),
                  if (ws.store != null && ws.store!.publicId.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${s.t('معرّف التاجر', 'Merchant ID')}: ${ws.store!.publicId}',
                        style: const TextStyle(
                          color: KuColors.accentBorder,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    KuCurrency.format(
                      ws.estimatedNetEarningsIqd,
                      isArabic: s.isArabic,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.t('إجمالي المبيعات', 'Gross Sales')}: ${KuCurrency.format(ws.totalSalesIqd, isArabic: s.isArabic)}  •  ${s.t('عمولة المنصة', 'Commission')}: ${KuCurrency.format(ws.totalCommissionIqd, isArabic: s.isArabic)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // KPI Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.75,
              children: [
                _KpiCard(
                  label: s.t('إجمالي الطلبات', 'Total Orders'),
                  value: '${ws.orders.length}',
                  icon: Icons.shopping_bag_outlined,
                ),
                _KpiCard(
                  label: s.t('طلبات بانتظار التأكيد', 'Pending Orders'),
                  value: '${ws.pendingOrdersCount}',
                  icon: Icons.hourglass_bottom_rounded,
                  highlight: KuColors.accent,
                ),
                _KpiCard(
                  label: s.t('طلبات مكتملة', 'Completed'),
                  value: '${ws.completedOrdersCount}',
                  icon: Icons.check_circle_outline_rounded,
                  highlight: KuColors.success,
                ),
                _KpiCard(
                  label: s.t('تنبيهات انخفاض المخزون', 'Low Stock Alerts'),
                  value: '${ws.lowStockProducts.length}',
                  icon: Icons.warning_amber_rounded,
                  highlight: ws.lowStockProducts.isNotEmpty
                      ? KuColors.danger
                      : KuColors.textSecondary,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Low-Stock Alert Strip
            if (ws.lowStockProducts.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: KuColors.warningSoft,
                  borderRadius: BorderRadius.circular(KuRadius.md),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_outlined, color: KuColors.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.t(
                          'لديك ${ws.lowStockProducts.length} منتجات بمخزون منخفض (5 قطع أو أقل).',
                          '${ws.lowStockProducts.length} products have low stock (5 or fewer).',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/products'),
                      child: Text(s.t('مراجعة', 'Review')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/products'),
                    icon: const Icon(Icons.add_box_outlined),
                    label: Text(s.t('إدارة المنتجات', 'Manage Products')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/orders'),
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: Text(s.t('الطلبات الواردة', 'Incoming Orders')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? highlight;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 20, color: highlight ?? KuColors.charcoal),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: highlight ?? KuColors.charcoal,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: KuColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
