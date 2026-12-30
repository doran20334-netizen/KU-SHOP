import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../providers/merchant_workspace_provider.dart';
import '../widgets/merchant_shell_nav.dart';

/// Section 6.G: High-Priority Merchant Profile, Financials & Payouts Center.
class MerchantProfileScreen extends ConsumerWidget {
  const MerchantProfileScreen({super.key});

  void _showPayoutDialog(BuildContext context, WidgetRef ref, KuStrings s, int availableIqd) {
    final amountCtrl = TextEditingController(text: availableIqd.toString());
    final refCtrl = TextEditingController();
    String method = 'Zain Cash';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('طلب سحب أرباح', 'Request Earnings Payout')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${s.t('الرصيد المتاح', 'Available Balance')}: ${KuCurrency.format(availableIqd, isArabic: s.isArabic)}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: KuColors.accent,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: s.t('المبلغ (د.ع)', 'Amount (IQD)')),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: method,
              items: const [
                DropdownMenuItem(value: 'Zain Cash', child: Text('Zain Cash')),
                DropdownMenuItem(value: 'AsiaHawala', child: Text('AsiaHawala')),
                DropdownMenuItem(value: 'Bank Transfer', child: Text('تحويل بنكي')),
              ],
              onChanged: (v) {
                if (v != null) method = v;
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: refCtrl,
              decoration: InputDecoration(
                  labelText: s.t('رقم المحفظة / الحساب', 'Wallet / Account Ref')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final amt = int.tryParse(amountCtrl.text.trim()) ?? 0;
              if (amt <= 0 || refCtrl.text.trim().isEmpty) return;
              await ref.read(merchantWorkspaceProvider.notifier).requestPayout(
                    amountIqd: amt,
                    method: method,
                    accountRef: refCtrl.text,
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(merchantWorkspaceProvider);
    final store = ws.store;
    final user = ref.watch(kuSessionProvider).user;

    return Scaffold(
      bottomNavigationBar: const MerchantShellNav(currentIndex: 3),
      appBar: AppBar(
        title: Text(s.t('ملف التاجر والمالية', 'Merchant Profile & Finance')),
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
          // Store & Verification Identity Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: KuColors.charcoal,
                    child: Icon(Icons.storefront_rounded, color: KuColors.accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store?.localizedName(isArabic: s.isArabic) ??
                              user?.fullName ??
                              'KU Merchant',
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${store?.address ?? ''} • ${store?.workingHours ?? ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: KuColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (store != null)
                              KuStatusChip.success(
                                s.isArabic
                                    ? store.approvalStatus.labelAr
                                    : store.approvalStatus.labelEn,
                              ),
                            if (store != null && store.publicId.isNotEmpty)
                              InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Clipboard.setData(
                                      ClipboardData(text: store.publicId));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        s.t(
                                          'تم نسخ معرّف التاجر: ${store.publicId}',
                                          'Merchant ID copied: ${store.publicId}',
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: KuColors.accentSoft,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: KuColors.accentBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'ID: ${store.publicId}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: KuColors.accent,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.copy_rounded,
                                          size: 12, color: KuColors.accent),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Financial Summary & Payout Request Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    s.t('الملخص المالي وسحب الأرباح', 'Financials & Payouts'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  _FinRow(
                    s.t('صافي الأرباح التقديري', 'Estimated Net Earnings'),
                    KuCurrency.format(ws.estimatedNetEarningsIqd,
                        isArabic: s.isArabic),
                    highlight: KuColors.accent,
                  ),
                  const SizedBox(height: 4),
                  _FinRow(
                    s.t('نسبة عمولة المنصة', 'Platform Commission Rate'),
                    '${((store?.commissionRate ?? 0.08) * 100).toStringAsFixed(0)}%',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: ws.estimatedNetEarningsIqd > 0
                        ? () => _showPayoutDialog(
                            context, ref, s, ws.estimatedNetEarningsIqd)
                        : null,
                    icon: const Icon(Icons.account_balance_wallet_outlined),
                    label: Text(s.t('طلب سحب أرباح', 'Request Payout')),
                  ),
                  if (ws.payouts.isNotEmpty) ...[
                    const Divider(height: 22),
                    Text(
                      s.t('سجل طلبات السحب', 'Payout History'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    ...ws.payouts.map(
                      (p) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          KuCurrency.format(p.amountIqd, isArabic: s.isArabic),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text('${p.payoutMethod} • ${p.accountRef}'),
                        trailing: KuStatusChip.warning(p.status),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Settings & Preferences
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  activeTrackColor: KuColors.accent,
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(s.t('الوضع الليلي', 'Dark Mode'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  value: ws.themeMode == ThemeMode.dark,
                  onChanged: (_) => ref
                      .read(merchantWorkspaceProvider.notifier)
                      .toggleThemeMode(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: KuUpdateAppButton(
                      compact: false,
                      onRefreshData: () => ref
                          .read(merchantWorkspaceProvider.notifier)
                          .loadMerchantData(),
                    ),
                  ),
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

class _FinRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? highlight;

  const _FinRow(this.label, this.value, {this.highlight});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: KuColors.textSecondary)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: highlight ?? KuColors.charcoal,
          ),
        ),
      ],
    );
  }
}
