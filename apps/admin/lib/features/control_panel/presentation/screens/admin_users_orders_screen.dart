import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/admin_workspace_provider.dart';
import '../widgets/admin_shell_nav.dart';

/// Sections 7.B & 7.E: User Management (Search/Suspend/Reactivate) & All Orders Monitor.
class AdminUsersOrdersScreen extends ConsumerStatefulWidget {
  const AdminUsersOrdersScreen({super.key});

  @override
  ConsumerState<AdminUsersOrdersScreen> createState() =>
      _AdminUsersOrdersScreenState();
}

class _AdminUsersOrdersScreenState
    extends ConsumerState<AdminUsersOrdersScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final ws = ref.watch(adminWorkspaceProvider);

    final filteredUsers = ws.users.where((u) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.phone.contains(q) ||
          u.publicId.toLowerCase().contains(q);
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        bottomNavigationBar: const AdminShellNav(currentIndex: 2),
        appBar: AppBar(
          title: Text(s.t('المستخدمون والطلبات', 'Users & Orders')),
          bottom: TabBar(
            indicatorColor: KuColors.accent,
            labelColor: KuColors.charcoal,
            tabs: [
              Tab(text: '${s.t('المستخدمون', 'Users')} (${ws.users.length})'),
              Tab(text: '${s.t('الطلبات', 'Orders')} (${ws.orders.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Users
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v.trim()),
                    decoration: InputDecoration(
                      hintText: s.t('ابحث بالاسم أو المعرّف (ID) أو البريد أو الهاتف...',
                          'Search name, ID, email, or phone...'),
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredUsers.isEmpty
                      ? KuEmptyState(
                          icon: Icons.people_outline_rounded,
                          title: s.t('لا يوجد مستخدمون مطابقون', 'No users found'),
                          subtitle: s.t('ستظهر جميع حسابات المنصة هنا.',
                              'Registered platform accounts will appear here.'),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                          itemCount: filteredUsers.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final u = filteredUsers[i];
                            return Card(
                              child: ListTile(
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
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: KuColors.accentSoft,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          u.publicId,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: KuColors.accent,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Text(
                                  '${u.email} • ${s.isArabic ? u.role.labelAr : u.role.labelEn}',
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

            // Tab 2: All Platform Orders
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
