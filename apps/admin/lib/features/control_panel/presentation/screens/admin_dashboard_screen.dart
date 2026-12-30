import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/admin_workspace_provider.dart';
import '../widgets/admin_shell_nav.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(adminWorkspaceProvider);

    return Scaffold(
      bottomNavigationBar: const AdminShellNav(currentIndex: 0),
      appBar: AppBar(
        title: const KuBrandMark(height: 28, badgeLabel: 'ADMIN'),
        actions: [
          KuUpdateAppButton(
            onRefreshData: () =>
                ref.read(adminWorkspaceProvider.notifier).loadPlatformData(),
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
            ref.read(adminWorkspaceProvider.notifier).loadPlatformData(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Platform Revenue Hero Card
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
                      Text(
                        s.t('إجمالي مبيعات المنصة', 'Total Platform GMV'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      KuStatusChip.accent(
                        '${(ws.platformCommissionRate * 100).toStringAsFixed(0)}% ${s.t('عمولة', 'Fee')}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    KuCurrency.format(ws.grossRevenueIqd, isArabic: s.isArabic),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.t('أرباح المنصة من العمولات', 'Platform Commission Earnings')}: ${KuCurrency.format(ws.platformCommissionIqd, isArabic: s.isArabic)}',
                    style: const TextStyle(
                      color: KuColors.accentBorder,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Platform Metrics Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.7,
              children: [
                _AdminKpi(
                  label: s.t('إجمالي العملاء', 'Total Customers'),
                  value: '${ws.totalCustomers}',
                  icon: Icons.people_outline_rounded,
                ),
                _AdminKpi(
                  label: s.t('المتاجر النشطة', 'Active Stores'),
                  value: '${ws.activeStoresCount}',
                  icon: Icons.storefront_outlined,
                  accent: KuColors.success,
                ),
                _AdminKpi(
                  label: s.t('طلبات تجار بانتظار الاعتماد', 'Pending Merchants'),
                  value: '${ws.pendingMerchantApprovals}',
                  icon: Icons.verified_user_outlined,
                  accent: KuColors.accent,
                ),
                _AdminKpi(
                  label: s.t('منتجات بانتظار المراجعة', 'Pending Products'),
                  value: '${ws.pendingProductReviews}',
                  icon: Icons.inventory_2_outlined,
                  accent: KuColors.warning,
                ),
                _AdminKpi(
                  label: s.t('إجمالي المنتجات', 'Total Products'),
                  value: '${ws.products.length}',
                  icon: Icons.category_outlined,
                ),
                _AdminKpi(
                  label: s.t('إجمالي الطلبات', 'Total Orders'),
                  value: '${ws.orders.length}',
                  icon: Icons.receipt_long_outlined,
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (ws.pendingMerchantApprovals > 0 || ws.pendingProductReviews > 0)
              ElevatedButton.icon(
                onPressed: () => context.go('/approvals'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: KuColors.accent,
                ),
                icon: const Icon(Icons.fact_check_outlined),
                label: Text(
                  s.t(
                    'مراجعة الطلبات المعلّقة (${ws.pendingMerchantApprovals + ws.pendingProductReviews})',
                    'Review Pending Queue (${ws.pendingMerchantApprovals + ws.pendingProductReviews})',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AdminKpi extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? accent;

  const _AdminKpi({
    required this.label,
    required this.value,
    required this.icon,
    this.accent,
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
            Icon(icon, size: 20, color: accent ?? KuColors.charcoal),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: accent ?? KuColors.charcoal,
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
