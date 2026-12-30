import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/admin_workspace_provider.dart';
import '../widgets/admin_shell_nav.dart';

/// Sections 7.C & 7.D: Merchant Store Approvals & Product Moderation Queue.
class AdminApprovalsScreen extends ConsumerWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(adminWorkspaceProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        bottomNavigationBar: const AdminShellNav(currentIndex: 1),
        appBar: AppBar(
          title: Text(s.t('مركز الموافقات والمراجعة', 'Approvals & Moderation')),
          bottom: TabBar(
            indicatorColor: KuColors.accent,
            labelColor: KuColors.charcoal,
            tabs: [
              Tab(
                text: '${s.t('التجار', 'Merchants')} (${ws.stores.length})',
              ),
              Tab(
                text: '${s.t('المنتجات', 'Products')} (${ws.products.length})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Merchant Stores
            ws.stores.isEmpty
                ? KuEmptyState(
                    icon: Icons.storefront_outlined,
                    title: s.t('لا توجد طلبات متاجر', 'No merchant applications'),
                    subtitle: s.t(
                      'طلبات تسجيل التجار الجدد ستظهر هنا لمراجعتها واعتمادها أو تعليقها.',
                      'Incoming merchant applications will appear here for review.',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: ws.stores.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final store = ws.stores[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      store.localizedName(isArabic: s.isArabic),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  KuStatusChip.accent(
                                    s.isArabic
                                        ? store.approvalStatus.labelAr
                                        : store.approvalStatus.labelEn,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${store.publicId.isNotEmpty ? '${store.publicId} • ' : ''}${store.governorate} • ${store.address} • ${store.phone}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: KuColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .approveStore(store),
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 38),
                                        backgroundColor: KuColors.success,
                                      ),
                                      child: Text(s.t('اعتماد وتفعيل', 'Approve')),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .rejectOrSuspendStore(
                                            store,
                                            MerchantApprovalStatus.suspended,
                                          ),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 38),
                                        foregroundColor: KuColors.danger,
                                      ),
                                      child: Text(s.t('رفض / تعليق', 'Suspend')),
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

            // Tab 2: Products Moderation
            ws.products.isEmpty
                ? KuEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: s.t('لا توجد منتجات للمراجعة', 'No products to moderate'),
                    subtitle: s.t(
                      'المنتجات التي يرسلها التجار للنشر ستظهر هنا للاعتماد أو الرفض.',
                      'Merchant submitted products will appear here for approval.',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: ws.products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final p = ws.products[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                p.localizedTitle(
                                                    isArabic: s.isArabic),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14.5,
                                                ),
                                              ),
                                            ),
                                            KuStatusChip.warning(
                                              s.isArabic
                                                  ? p.status.labelAr
                                                  : p.status.labelEn,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${p.storeName} • ${KuCurrency.format(p.priceIqd, isArabic: s.isArabic)} • ${s.t('المخزون', 'Stock')}: ${p.stock}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: KuColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .moderateProduct(
                                              p.id, ProductStatus.published),
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        backgroundColor: KuColors.success,
                                      ),
                                      child: Text(s.t('نشر المنتج', 'Approve')),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => ref
                                          .read(adminWorkspaceProvider.notifier)
                                          .moderateProduct(
                                              p.id, ProductStatus.rejected),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        foregroundColor: KuColors.danger,
                                      ),
                                      child: Text(s.t('رفض', 'Reject')),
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
          ],
        ),
      ),
    );
  }
}
