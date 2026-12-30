import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';
import '../../../storefront/presentation/widgets/customer_shell_nav.dart';

/// HIGH-PRIORITY Premium Customer Profile Screen (Section 5.I).
class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context, WidgetRef ref, KuUser user, KuStrings s) {
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('تعديل الملف الشخصي', 'Edit Profile')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: s.fullName),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              decoration: InputDecoration(labelText: s.phone),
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
              await ref.read(kuSessionProvider.notifier).updateProfile(
                    fullName: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    defaultGovernorate: user.defaultGovernorate,
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(96, 40)),
            child: Text(s.save),
          ),
        ],
      ),
    );
  }

  void _showInfoSheet(BuildContext context, String title, String body) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(body, style: const TextStyle(height: 1.65, fontSize: 13.5)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final session = ref.watch(kuSessionProvider);
    final store = ref.watch(customerStoreProvider);
    final user = session.user;

    final pendingCount = store.orders
        .where((o) =>
            o.status == OrderStatus.pending ||
            o.status == OrderStatus.confirmed ||
            o.status == OrderStatus.preparing ||
            o.status == OrderStatus.shipped)
        .length;
    final completedCount =
        store.orders.where((o) => o.status == OrderStatus.delivered).length;
    final cancelledCount = store.orders
        .where((o) =>
            o.status == OrderStatus.cancelled ||
            o.status == OrderStatus.refunded)
        .length;

    return Scaffold(
      bottomNavigationBar: const CustomerShellNav(currentIndex: 4),
      appBar: AppBar(
        title: Text(s.profile),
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
          // 1. Premium Identity Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: KuColors.charcoal,
              borderRadius: BorderRadius.circular(KuRadius.xl),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: KuColors.accent,
                  child: Text(
                    (user?.fullName.isNotEmpty ?? false)
                        ? user!.fullName.characters.first
                        : 'K',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? s.t('زائر كيو شوب', 'KU SHOP Guest'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email.isNotEmpty == true
                            ? user!.email
                            : s.t('سجل دخولك لإدارة طلباتك وعناوينك',
                                'Sign in to sync orders & addresses'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12.5,
                        ),
                      ),
                      if (user != null && user.publicId.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: user.publicId));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  s.t(
                                    'تم نسخ معرّف العميل: ${user.publicId}',
                                    'Customer ID copied: ${user.publicId}',
                                  ),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: KuColors.accent.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  size: 13,
                                  color: KuColors.accent,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'ID: ${user.publicId}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Icons.copy_rounded,
                                  size: 12,
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (user != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    onPressed: () =>
                        _showEditProfileDialog(context, ref, user, s),
                  )
                else
                  TextButton(
                    onPressed: () => context.push('/login'),
                    style: TextButton.styleFrom(
                      foregroundColor: KuColors.accent,
                    ),
                    child: Text(s.login,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Order Status Summary Metrics
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  count: '$pendingCount',
                  label: s.t('قيد التنفيذ', 'Active'),
                  color: KuColors.accent,
                  onTap: () => context.go('/orders'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  count: '$completedCount',
                  label: s.t('مكتملة', 'Completed'),
                  color: KuColors.success,
                  onTap: () => context.go('/orders'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  count: '$cancelledCount',
                  label: s.t('ملغية', 'Cancelled'),
                  color: KuColors.textSecondary,
                  onTap: () => context.go('/orders'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 3. Shopping & Account Section
          _SectionCard(
            title: s.t('التسوق وحسابي', 'Shopping & Account'),
            children: [
              _ProfileTile(
                icon: Icons.favorite_border_rounded,
                title: s.wishlist,
                trailingText: '${store.wishlistIds.length}',
                onTap: () => context.push('/wishlist'),
              ),
              _ProfileTile(
                icon: Icons.location_on_outlined,
                title: s.t('العناوين المحفوظة', 'Saved Addresses'),
                trailingText: '${store.addresses.length}',
                onTap: () => context.push('/checkout'),
              ),
              _ProfileTile(
                icon: Icons.history_rounded,
                title: s.t('شوهدت مؤخراً', 'Recently Viewed'),
                trailingText: '${store.recentlyViewed.length}',
                onTap: () => context.go('/discover'),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 4. Preferences Section (Language, Theme & Instant App Update)
          _SectionCard(
            title: s.t('التفضيلات والإعدادات', 'Preferences'),
            children: [
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: Text(s.t('الوضع الليلي', 'Dark Mode'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                trailing: Switch(
                  activeTrackColor: KuColors.accent,
                  value: store.themeMode == ThemeMode.dark,
                  onChanged: (_) =>
                      ref.read(customerStoreProvider.notifier).toggleThemeMode(),
                ),
              ),
              _ProfileTile(
                icon: Icons.translate_rounded,
                title: s.t('اللغة (العربية / English)', 'Language (AR / EN)'),
                trailingText: s.isArabic ? 'العربية' : 'English',
                onTap: () => ref.read(kuLocaleProvider.notifier).toggle(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: SizedBox(
                  width: double.infinity,
                  child: KuUpdateAppButton(
                    compact: false,
                    onRefreshData: () =>
                        ref.read(customerStoreProvider.notifier).loadCatalog(),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 5. Support & Legal Section
          _SectionCard(
            title: s.t('المساعدة والمعلومات القانونية', 'Support & Legal'),
            children: [
              _ProfileTile(
                icon: Icons.help_outline_rounded,
                title: s.t('مركز المساعدة والدعم الفني', 'Help Center & Support'),
                onTap: () => _showInfoSheet(
                  context,
                  s.t('مركز المساعدة — كيو شوب', 'KU SHOP Help Center'),
                  s.t(
                    'فريق الدعم الفني متواجد يومياً لمساعدتك في متابعة الطلبات والمرتجعات في جميع محافظات العراق.',
                    'Our support team is available daily to assist with orders and returns across Iraq.',
                  ),
                ),
              ),
              _ProfileTile(
                icon: Icons.privacy_tip_outlined,
                title: s.t('سياسة الخصوصية والشروط', 'Privacy Policy & Terms'),
                onTap: () => _showInfoSheet(
                  context,
                  s.t('الخصوصية والشروط', 'Privacy & Terms'),
                  s.t(
                    'نحمي بياناتك الشخصية وعناوينك بأعلى معايير الأمان ولا نشاركها إلا مع مندوب التوصيل لإتمام طلبك.',
                    'Your personal data and addresses are encrypted and strictly protected.',
                  ),
                ),
              ),
              _ProfileTile(
                icon: Icons.info_outline_rounded,
                title: s.t('عن KU SHOP', 'About KU SHOP'),
                trailingText: 'v1.2.0',
                onTap: () => _showInfoSheet(
                  context,
                  'KU SHOP',
                  s.t(
                    'منصة تسوق إلكتروني عراقية متعددة البائعين تربط المتاجر الموثوقة بالمشترين في كافة محافظات العراق.',
                    'A commercial Iraqi multi-vendor marketplace connecting verified stores with customers nationwide.',
                  ),
                ),
              ),
            ],
          ),

          if (user != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(kuSessionProvider.notifier).signOut();
                if (context.mounted) context.go('/');
              },
              icon: const Icon(Icons.logout_rounded),
              label: Text(s.logout),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                final deleted =
                    await ref.read(kuSessionProvider.notifier).deleteAccount();
                if (deleted && context.mounted) context.go('/');
              },
              child: Text(
                s.deleteAccount,
                style: const TextStyle(
                  color: KuColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String count;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.count,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(KuRadius.md),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(KuRadius.md),
          border: Border.all(color: KuColors.border),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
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

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 4, left: 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: KuColors.textSecondary,
            ),
          ),
        ),
        Card(
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText!,
              style: const TextStyle(
                color: KuColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_left_rounded, color: KuColors.textMuted),
        ],
      ),
    );
  }
}
