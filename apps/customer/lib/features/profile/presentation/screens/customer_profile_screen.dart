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

/// Luxury Customer Profile Hub (v1.4.0).
class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  void _showEditProfileDialog(
      BuildContext context, WidgetRef ref, KuUser user, KuStrings s) {
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.edit_rounded, color: KuColors.accent, size: 22),
            const SizedBox(width: 8),
            Text(s.t('تعديل الملف الشخصي', 'Edit Profile')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: s.fullName,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: s.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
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
            onPressed: () async {
              await ref.read(kuSessionProvider.notifier).updateProfile(
                    fullName: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    defaultGovernorate: user.defaultGovernorate,
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KuColors.accent,
              minimumSize: const Size(96, 42),
            ),
            child: Text(s.save),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountConfirm(
      BuildContext context, WidgetRef ref, KuStrings s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.t('تأكيد حذف الحساب', 'Confirm Account Deletion')),
        content: Text(
          s.t(
            'هل أنت متأكد من حذف حسابك نهائياً؟ لا يمكن التراجع عن هذا الإجراء.',
            'Are you sure you want to permanently delete your account? This cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: KuColors.danger),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final deleted =
                  await ref.read(kuSessionProvider.notifier).deleteAccount();
              if (deleted && context.mounted) context.go('/');
            },
            child: Text(s.deleteAccount),
          ),
        ],
      ),
    );
  }

  void _showInfoSheet(BuildContext context, String title, String body) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: KuColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Text(title,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(body, style: const TextStyle(height: 1.7, fontSize: 13.5)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
      backgroundColor:
          isDark ? const Color(0xFF121216) : const Color(0xFFF6F6F9),
      bottomNavigationBar: const CustomerShellNav(currentIndex: 4),
      appBar: AppBar(
        title: Text(
          s.profile,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: KuLanguageButton()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Luxury Gradient Member Identity Card
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color(0xFF1E1E24),
                  Color(0xFF111116),
                  Color(0xFF241914),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Subtle decorative accent glow
                Positioned(
                  top: -36,
                  left: -26,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: KuColors.accent.withValues(alpha: 0.18),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -44,
                  right: -24,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Double-ringed Luxury Avatar
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [KuColors.accent, Color(0xFFF59E0B)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: KuColors.accent.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: const Color(0xFF1A1A20),
                              child: Text(
                                (user?.fullName.isNotEmpty ?? false)
                                    ? user!.fullName.characters.first
                                    : 'K',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user?.fullName ??
                                            s.t('زائر كيو شوب',
                                                'KU SHOP Guest'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    if (user != null) ...[
                                      const SizedBox(width: 6),
                                      const Icon(Icons.verified_rounded,
                                          size: 16, color: Color(0xFF38BDF8)),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  user?.email.isNotEmpty == true
                                      ? user!.email
                                      : s.t(
                                          'سجل دخولك لإدارة طلباتك وعناوينك',
                                          'Sign in to sync orders & addresses'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.74),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (user != null)
                            Material(
                              color: Colors.white.withValues(alpha: 0.12),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: s.t('تعديل الحساب', 'Edit Account'),
                                icon: const Icon(Icons.edit_outlined,
                                    color: Colors.white, size: 19),
                                onPressed: () => _showEditProfileDialog(
                                    context, ref, user, s),
                              ),
                            )
                          else
                            ElevatedButton(
                              onPressed: () => context.push('/login'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: KuColors.accent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                minimumSize: const Size(0, 36),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(s.login,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5)),
                            ),
                        ],
                      ),
                      // Bottom metadata pills (ID + Governorate + Phone)
                      if (user != null) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            if (user.publicId.isNotEmpty)
                              InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () {
                                  Clipboard.setData(
                                      ClipboardData(text: user.publicId));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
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
                                      horizontal: 11, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: KuColors.accent
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.badge_outlined,
                                          size: 13, color: KuColors.accent),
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
                                      Icon(Icons.copy_rounded,
                                          size: 12,
                                          color: Colors.white
                                              .withValues(alpha: 0.78)),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 13, color: Color(0xFFFBBF24)),
                                  const SizedBox(width: 4),
                                  Text(
                                    store.selectedGovernorate
                                        .label(isArabic: s.isArabic),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Order Status Metrics Strip (with icons & soft shadow)
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.local_shipping_outlined,
                  count: '$pendingCount',
                  label: s.t('قيد التنفيذ', 'Active'),
                  color: KuColors.accent,
                  onTap: () => context.go('/orders'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle_outline_rounded,
                  count: '$completedCount',
                  label: s.t('مكتملة', 'Completed'),
                  color: KuColors.success,
                  onTap: () => context.go('/orders'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.cancel_outlined,
                  count: '$cancelledCount',
                  label: s.t('ملغية', 'Cancelled'),
                  color: KuColors.textSecondary,
                  onTap: () => context.go('/orders'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 3. Quick Shortcuts Grid (Wishlist / Cart / Orders / Addresses)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, right: 6, left: 6),
            child: Text(
              s.t('التسوق وحسابي', 'Shopping & Account'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: KuColors.textSecondary,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _QuickShortcutTile(
                  icon: Icons.favorite_rounded,
                  color: const Color(0xFFEF4444),
                  label: s.wishlist,
                  badgeCount: store.wishlistIds.length,
                  onTap: () => context.push('/wishlist'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickShortcutTile(
                  icon: Icons.shopping_bag_rounded,
                  color: KuColors.accent,
                  label: s.cart,
                  badgeCount: store.cartCount,
                  onTap: () => context.go('/cart'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickShortcutTile(
                  icon: Icons.location_on_rounded,
                  color: const Color(0xFF0EA5E9),
                  label: s.t('العناوين', 'Addresses'),
                  badgeCount: store.addresses.length,
                  onTap: () => context.push('/checkout'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickShortcutTile(
                  icon: Icons.history_rounded,
                  color: const Color(0xFF8B5CF6),
                  label: s.t('شوهدت', 'Viewed'),
                  badgeCount: store.recentlyViewed.length,
                  onTap: () => context.go('/discover'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 4. Preferences Section (Language, Theme & Instant App Update)
          _SectionCard(
            title: s.t('التفضيلات والإعدادات', 'Preferences'),
            children: [
              ListTile(
                leading: _TintedIconBadge(
                  icon: Icons.dark_mode_outlined,
                  color: const Color(0xFF6366F1),
                ),
                title: Text(s.t('الوضع الليلي', 'Dark Mode'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: Switch(
                  activeTrackColor: KuColors.accent,
                  value: store.themeMode == ThemeMode.dark,
                  onChanged: (_) =>
                      ref.read(customerStoreProvider.notifier).toggleThemeMode(),
                ),
              ),
              const Divider(height: 1, indent: 64),
              _ProfileTile(
                icon: Icons.translate_rounded,
                iconColor: const Color(0xFF0EA5E9),
                title: s.t('اللغة (العربية / English)', 'Language (AR / EN)'),
                trailingText: s.isArabic ? 'العربية' : 'English',
                onTap: () => ref.read(kuLocaleProvider.notifier).toggle(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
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

          const SizedBox(height: 16),

          // 5. Support & Legal Section
          _SectionCard(
            title: s.t('المساعدة والمعلومات القانونية', 'Support & Legal'),
            children: [
              _ProfileTile(
                icon: Icons.support_agent_rounded,
                iconColor: KuColors.success,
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
              const Divider(height: 1, indent: 64),
              _ProfileTile(
                icon: Icons.shield_outlined,
                iconColor: const Color(0xFFF59E0B),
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
              const Divider(height: 1, indent: 64),
              _ProfileTile(
                icon: Icons.info_outline_rounded,
                iconColor: KuColors.accent,
                title: s.t('عن KU SHOP', 'About KU SHOP'),
                trailingText: 'v1.4.0',
                onTap: () => _showInfoSheet(
                  context,
                  'KU SHOP v1.4.0',
                  s.t(
                    'منصة تسوق إلكتروني عراقية متعددة البائعين تربط المتاجر الموثوقة بالمشترين في كافة محافظات العراق.',
                    'A commercial Iraqi multi-vendor marketplace connecting verified stores with customers nationwide.',
                  ),
                ),
              ),
            ],
          ),

          if (user != null) ...[
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(kuSessionProvider.notifier).signOut();
                if (context.mounted) context.go('/');
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                s.logout,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _showDeleteAccountConfirm(context, ref, s),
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
  final IconData icon;
  final String count;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? KuColors.darkBorder : KuColors.border,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.035),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              count,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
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

class _QuickShortcutTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int badgeCount;
  final VoidCallback onTap;

  const _QuickShortcutTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? KuColors.darkBorder : KuColors.border,
          ),
        ),
        child: Column(
          children: [
            Badge(
              isLabelVisible: badgeCount > 0,
              backgroundColor: color,
              label: Text('$badgeCount', style: const TextStyle(fontSize: 10)),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 6, left: 6),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: KuColors.textSecondary,
            ),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? KuColors.darkBorder : KuColors.border,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(children: children),
          ),
        ),
      ],
    );
  }
}

class _TintedIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _TintedIconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor = KuColors.accent,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: _TintedIconBadge(icon: icon, color: iconColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                trailingText!,
                style: TextStyle(
                  color: iconColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_left_rounded, color: KuColors.textMuted),
        ],
      ),
    );
  }
}
