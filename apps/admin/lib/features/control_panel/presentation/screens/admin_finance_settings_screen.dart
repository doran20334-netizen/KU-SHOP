import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/admin_workspace_provider.dart';
import '../widgets/admin_shell_nav.dart';

/// Sections 7.F, 7.G, 7.H: Platform Commission, Payout Requests, & Admin Settings.
class AdminFinanceSettingsScreen extends ConsumerWidget {
  const AdminFinanceSettingsScreen({super.key});

  void _editCommission(BuildContext context, WidgetRef ref, KuStrings s, double current) {
    final ctrl = TextEditingController(text: (current * 100).toStringAsFixed(0));
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('تعديل نسبة عمولة المنصة (%)', 'Platform Commission (%)')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: '%'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final pct = double.tryParse(ctrl.text.trim());
              if (pct == null || pct < 0 || pct > 50) return;
              await ref
                  .read(adminWorkspaceProvider.notifier)
                  .updateCommissionRate(pct / 100);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(96, 40)),
            child: Text(s.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(adminWorkspaceProvider);
    final user = ref.watch(kuSessionProvider).user;

    return Scaffold(
      bottomNavigationBar: const AdminShellNav(currentIndex: 3),
      appBar: AppBar(
        title: Text(s.t('المالية وإعدادات المنصة', 'Finance & Settings')),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: KuLanguageButton()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Platform Commission Config Card
          Card(
            child: ListTile(
              leading: const Icon(Icons.percent_rounded, color: KuColors.accent),
              title: Text(
                s.t('نسبة عمولة المنصة الحالية', 'Current Platform Commission'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${(ws.platformCommissionRate * 100).toStringAsFixed(0)}% ${s.t('على مبيعات المتاجر', 'on merchant sales')}',
              ),
              trailing: TextButton(
                onPressed: () => _editCommission(
                    context, ref, s, ws.platformCommissionRate),
                child: Text(s.t('تعديل', 'Edit')),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Merchant Payout Requests
          Text(
            s.t('طلبات سحب أرباح التجار', 'Merchant Payout Requests'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          if (ws.payouts.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  s.t('لا توجد طلبات سحب معلّقة حالياً.',
                      'No pending payout requests.'),
                  style: const TextStyle(color: KuColors.textSecondary),
                ),
              ),
            )
          else
            ...ws.payouts.map(
              (p) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            p.storeName,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          KuStatusChip.warning(p.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${KuCurrency.format(p.amountIqd, isArabic: s.isArabic)} • ${p.payoutMethod} (${p.accountRef})',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: KuColors.textSecondary,
                        ),
                      ),
                      if (p.status == 'pending') ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => ref
                                    .read(adminWorkspaceProvider.notifier)
                                    .updatePayoutStatus(p.id, 'paid'),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 36),
                                  backgroundColor: KuColors.success,
                                ),
                                child: Text(s.t('تأكيد التحويل', 'Mark Paid')),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => ref
                                    .read(adminWorkspaceProvider.notifier)
                                    .updatePayoutStatus(p.id, 'rejected'),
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
                    ],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Admin Profile & Theme
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: Text(
                    user?.fullName ?? 'KU Admin',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(user?.email ?? ''),
                ),
                SwitchListTile(
                  activeTrackColor: KuColors.accent,
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(s.t('الوضع الليلي', 'Dark Mode'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  value: ws.themeMode == ThemeMode.dark,
                  onChanged: (_) => ref
                      .read(adminWorkspaceProvider.notifier)
                      .toggleThemeMode(),
                ),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: KuColors.danger),
                  title: Text(
                    s.logout,
                    style: const TextStyle(
                      color: KuColors.danger,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onTap: () async {
                    await ref.read(kuSessionProvider.notifier).signOut();
                    if (context.mounted) context.go('/');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
