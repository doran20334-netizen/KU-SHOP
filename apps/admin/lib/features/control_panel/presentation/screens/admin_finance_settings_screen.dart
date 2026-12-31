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

/// Sections 7.F, 7.G, 7.H: Platform Commission, Coupons, Support Tickets, Payout Requests, & Admin Settings.
class AdminFinanceSettingsScreen extends ConsumerWidget {
  const AdminFinanceSettingsScreen({super.key});

  void _editCommission(
      BuildContext context, WidgetRef ref, KuStrings s, double current) {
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

  void _showAddCouponDialog(BuildContext context, WidgetRef ref, KuStrings s) {
    final codeCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final percentCtrl = TextEditingController(text: '10');
    final minOrderCtrl = TextEditingController(text: '25000');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('إضافة كوبون خصم جديد', 'Create Promo Coupon')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: s.t('رمز الكوبون (مثال: EID20)', 'Code (e.g. EID20)'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: s.t('عنوان العرض', 'Coupon Description'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: percentCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: s.t('نسبة الخصم (%)', 'Discount Percent (%)'),
                  suffixText: '%',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: minOrderCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: s.t('الحد الأدنى للطلب (د.ع)', 'Min Order (IQD)'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: KuColors.accent,
              minimumSize: const Size(96, 40),
            ),
            onPressed: () async {
              final code = codeCtrl.text.trim().toUpperCase();
              final pct = int.tryParse(percentCtrl.text.trim()) ?? 0;
              final minOrder = int.tryParse(minOrderCtrl.text.trim()) ?? 0;
              if (code.isEmpty || pct <= 0 || pct > 90) return;
              await ref.read(adminWorkspaceProvider.notifier).createCoupon(
                    code: code,
                    titleAr: titleCtrl.text.trim().isEmpty
                        ? 'خصم $pct% بكود $code'
                        : titleCtrl.text.trim(),
                    percentDiscount: pct,
                    minOrderIqd: minOrder,
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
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
        title: Text(s.t('المالية والكوبونات والإعدادات', 'Finance & Settings')),
        actions: const [
          Padding(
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
            // 1. Platform Commission Config Card
            Card(
              child: ListTile(
                leading:
                    const Icon(Icons.percent_rounded, color: KuColors.accent),
                title: Text(
                  s.t('نسبة عمولة المنصة الحالية',
                      'Current Platform Commission'),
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

            const SizedBox(height: 16),

            // 2. Promo Coupons Management
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${s.t('كوبونات الخصم الفعالة', 'Active Promo Coupons')} (${ws.coupons.length})',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w900),
                ),
                TextButton.icon(
                  onPressed: () => _showAddCouponDialog(context, ref, s),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(s.t('إضافة كوبون', 'New Coupon')),
                ),
              ],
            ),
            if (ws.coupons.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    s.t('لا توجد كوبونات خصم مضافة حالياً.',
                        'No coupons configured yet.'),
                    style: const TextStyle(color: KuColors.textSecondary),
                  ),
                ),
              )
            else
              ...ws.coupons.map(
                (c) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.local_offer_outlined,
                        color: KuColors.accent),
                    title: Text(
                      c.code,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    subtitle: Text(
                      '${c.titleAr} • ${s.t('الحد الأدنى', 'Min')}: ${KuCurrency.format(c.minOrderIqd, isArabic: s.isArabic)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: KuColors.danger),
                      onPressed: () => ref
                          .read(adminWorkspaceProvider.notifier)
                          .deleteCoupon(c.code),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // 3. Merchant Payout Requests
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
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            p.status == 'paid'
                                ? KuStatusChip.success(p.status)
                                : KuStatusChip.warning(p.status),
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
                                  child: Text(
                                      s.t('تأكيد التحويل', 'Mark Paid')),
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

            // 4. Customer Support Tickets
            if (ws.supportTickets.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                '${s.t('تذاكر الدعم الفني للعملاء', 'Customer Support Tickets')} (${ws.supportTickets.length})',
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              ...ws.supportTickets.map(
                (t) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.support_agent_rounded,
                        color: KuColors.accent),
                    title: Text(t.subject,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(t.message),
                    trailing: t.status == 'open'
                        ? TextButton(
                            onPressed: () => ref
                                .read(adminWorkspaceProvider.notifier)
                                .resolveSupportTicket(t.id),
                            child: Text(
                              s.t('تم الحل', 'Resolve'),
                              style: const TextStyle(
                                color: KuColors.success,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        : KuStatusChip.success(s.t('محلولة', 'Resolved')),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // 5. Admin Profile, Update Button & Theme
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: KuUpdateAppButton(
                        compact: false,
                        onRefreshData: () => ref
                            .read(adminWorkspaceProvider.notifier)
                            .loadPlatformData(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded,
                        color: KuColors.danger),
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
      ),
    );
  }
}
