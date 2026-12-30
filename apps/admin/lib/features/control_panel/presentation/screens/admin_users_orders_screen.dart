import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/admin_workspace_provider.dart';
import '../widgets/admin_shell_nav.dart';

/// Sections 7.B & 7.E: Separated Customers, Merchants, and Platform Orders tabs.
class AdminUsersOrdersScreen extends ConsumerStatefulWidget {
  const AdminUsersOrdersScreen({super.key});

  @override
  ConsumerState<AdminUsersOrdersScreen> createState() =>
      _AdminUsersOrdersScreenState();
}

class _AdminUsersOrdersScreenState
    extends ConsumerState<AdminUsersOrdersScreen> {
  String _customerSearch = '';
  String _merchantSearch = '';

  bool _matchesUser(KuUser u, String q) {
    if (q.isEmpty) return true;
    final lower = q.toLowerCase();
    return u.fullName.toLowerCase().contains(lower) ||
        u.email.toLowerCase().contains(lower) ||
        u.phone.contains(lower) ||
        u.publicId.toLowerCase().contains(lower);
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final ws = ref.watch(adminWorkspaceProvider);

    final storeByOwner = <String, StoreModel>{
      for (final st in ws.stores) st.merchantId: st,
    };

    // Strict separation: Customers vs Merchants
    final allCustomers = ws.users
        .where((u) =>
            u.role == KuUserRole.customer && !storeByOwner.containsKey(u.uid))
        .toList();
    final allMerchants = ws.users
        .where((u) =>
            u.role == KuUserRole.merchant || storeByOwner.containsKey(u.uid))
        .toList();

    final filteredCustomers =
        allCustomers.where((u) => _matchesUser(u, _customerSearch)).toList();
    final filteredMerchants = allMerchants.where((u) {
      if (_merchantSearch.isEmpty) return true;
      final q = _merchantSearch.toLowerCase();
      final store = storeByOwner[u.uid];
      return _matchesUser(u, _merchantSearch) ||
          (store?.nameAr.toLowerCase().contains(q) ?? false) ||
          (store?.publicId.toLowerCase().contains(q) ?? false);
    }).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        bottomNavigationBar: const AdminShellNav(currentIndex: 2),
        appBar: AppBar(
          title: Text(s.t('العملاء والتجار والطلبات', 'Customers, Merchants & Orders')),
          bottom: TabBar(
            indicatorColor: KuColors.accent,
            labelColor: KuColors.charcoal,
            tabs: [
              Tab(text: '${s.t('العملاء', 'Customers')} (${allCustomers.length})'),
              Tab(text: '${s.t('التجار', 'Merchants')} (${allMerchants.length})'),
              Tab(text: '${s.t('الطلبات', 'Orders')} (${ws.orders.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Customers Only
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: TextField(
                    onChanged: (v) => setState(() => _customerSearch = v.trim()),
                    decoration: InputDecoration(
                      hintText: s.t(
                        'ابحث في العملاء بالاسم أو المعرّف (KU-C) أو البريد...',
                        'Search customers by name, ID (KU-C), or email...',
                      ),
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredCustomers.isEmpty
                      ? KuEmptyState(
                          icon: Icons.person_outline_rounded,
                          title: s.t('لا يوجد عملاء مطابقون', 'No customers found'),
                          subtitle: s.t(
                            'حسابات العملاء المسجلين في تطبيق العميل ستظهر هنا بشكل مستقل.',
                            'Customer accounts will appear here separately.',
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                          itemCount: filteredCustomers.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final u = filteredCustomers[i];
                            return Card(
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: KuColors.surfaceSecondary,
                                  child: Icon(Icons.person_outline_rounded,
                                      color: KuColors.charcoal),
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        u.fullName.isEmpty ? u.email : u.fullName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    if (u.publicId.isNotEmpty)
                                      _IdPill(text: u.publicId),
                                  ],
                                ),
                                subtitle: Text(
                                  '${u.email}${u.phone.isNotEmpty ? ' • ${u.phone}' : ''}',
                                ),
                                trailing: TextButton(
                                  onPressed: () => ref
                                      .read(adminWorkspaceProvider.notifier)
                                      .toggleUserSuspension(u),
                                  child: Text(
                                    u.isSuspended
                                        ? s.t('تفعيل', 'Activate')
                                        : s.t('تعليق', 'Suspend'),
                                    style: TextStyle(
                                      color: u.isSuspended
                                          ? KuColors.success
                                          : KuColors.danger,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),

            // Tab 2: Merchants Only
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: TextField(
                    onChanged: (v) => setState(() => _merchantSearch = v.trim()),
                    decoration: InputDecoration(
                      hintText: s.t(
                        'ابحث في التجار باسم المتجر أو المعرّف (KU-M) أو البريد...',
                        'Search merchants by store name, ID (KU-M), or email...',
                      ),
                      prefixIcon: const Icon(Icons.storefront_outlined),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredMerchants.isEmpty
                      ? KuEmptyState(
                          icon: Icons.storefront_outlined,
                          title: s.t('لا يوجد تجار مطابقون', 'No merchants found'),
                          subtitle: s.t(
                            'حسابات التجار وأصحاب المتاجر ستظهر هنا بشكل منفصل عن العملاء.',
                            'Merchant accounts and stores will appear here separately.',
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                          itemCount: filteredMerchants.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final u = filteredMerchants[i];
                            final store = storeByOwner[u.uid];
                            final displayId = (store?.publicId.isNotEmpty ?? false)
                                ? store!.publicId
                                : u.publicId;
                            return Card(
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: KuColors.charcoal,
                                  child: Icon(Icons.storefront_rounded,
                                      color: KuColors.accent, size: 20),
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        store != null
                                            ? '${store.localizedName(isArabic: s.isArabic)} (${u.fullName.isEmpty ? u.email : u.fullName})'
                                            : (u.fullName.isEmpty
                                                ? u.email
                                                : u.fullName),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    if (displayId.isNotEmpty)
                                      _IdPill(text: displayId),
                                  ],
                                ),
                                subtitle: Text(
                                  '${u.email}${store != null ? ' • ${s.isArabic ? store.approvalStatus.labelAr : store.approvalStatus.labelEn}' : ''}',
                                ),
                                trailing: u.role.isAdminLevel
                                    ? KuStatusChip.accent(s.t('إدارة', 'Admin'))
                                    : TextButton(
                                        onPressed: () => ref
                                            .read(adminWorkspaceProvider.notifier)
                                            .toggleUserSuspension(u),
                                        child: Text(
                                          u.isSuspended
                                              ? s.t('تفعيل', 'Activate')
                                              : s.t('تعليق', 'Suspend'),
                                          style: TextStyle(
                                            color: u.isSuspended
                                                ? KuColors.success
                                                : KuColors.danger,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),

            // Tab 3: All Platform Orders
            ws.orders.isEmpty
                ? KuEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: s.t('لا توجد طلبات مسجلة', 'No platform orders'),
                    subtitle: s.t(
                      'جميع طلبات العملاء في المنصة ستظهر هنا للمراقبة ومعالجة النزاعات.',
                      'All marketplace orders will appear here for monitoring.',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: ws.orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final o = ws.orders[i];
                      return Card(
                        child: ListTile(
                          title: Text(
                            '${o.orderNumber} — ${o.storeName}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${o.customerName} • ${KuCurrency.format(o.totalIqd, isArabic: s.isArabic)}',
                          ),
                          trailing: KuStatusChip.accent(
                            o.status.label(isArabic: s.isArabic),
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

class _IdPill extends StatelessWidget {
  final String text;
  const _IdPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: KuColors.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: KuColors.accent,
        ),
      ),
    );
  }
}
