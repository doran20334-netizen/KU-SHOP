import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';
import '../../../storefront/presentation/widgets/customer_shell_nav.dart';

/// Luxury Customer Profile Hub (v1.5.0).
class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  void _showEditProfileDialog(
      BuildContext context, WidgetRef ref, KuUser user, KuStrings s) {
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    KuGovernorate gov = kKuIraqGovernorates.firstWhere(
      (g) => g.id == user.defaultGovernorate,
      orElse: () => kKuIraqGovernorates.first,
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.edit_rounded, color: KuColors.accent, size: 22),
              const SizedBox(width: 8),
              Text(s.t('تعديل الملف الشخصي', 'Edit Profile')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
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
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: s.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<KuGovernorate>(
                  initialValue: gov,
                  decoration: InputDecoration(
                    labelText: s.t('المحافظة', 'Governorate'),
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                  items: kKuIraqGovernorates
                      .map(
                        (g) => DropdownMenuItem(
                          value: g,
                          child: Text(g.label(isArabic: s.isArabic)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => gov = v);
                  },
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
              onPressed: () async {
                final normalizedPhone =
                    KuValidators.normalizeIraqPhone(phoneCtrl.text);
                await ref.read(kuSessionProvider.notifier).updateProfile(
                      fullName: nameCtrl.text.trim(),
                      phone: normalizedPhone,
                      defaultGovernorate: gov.id,
                    );
                ref.read(customerStoreProvider.notifier).setGovernorate(gov);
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
      ),
    );
  }

  void _openAddressesSheet(BuildContext context, WidgetRef ref, KuStrings s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final store = sheetRef.watch(customerStoreProvider);
          final user = sheetRef.watch(kuSessionProvider).user;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${s.t('العناوين المحفوظة', 'Saved Addresses')} (${store.addresses.length})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showQuickAddAddressDialog(
                          ctx, sheetRef, s, user?.phone ?? ''),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(s.t('إضافة عنوان', 'Add New')),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (store.addresses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      s.t('لا توجد عناوين محفوظة بعد. أضف عنوانك الأول للتوصيل السريع.',
                          'No saved addresses yet. Add your first delivery address.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: KuColors.textSecondary),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: store.addresses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final addr = store.addresses[i];
                        final selected = addr.id == store.selectedAddress?.id;
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color:
                                  selected ? KuColors.accent : KuColors.border,
                            ),
                          ),
                          child: ListTile(
                            onTap: () => sheetRef
                                .read(customerStoreProvider.notifier)
                                .selectAddress(addr.id),
                            leading: Icon(
                              Icons.location_on_rounded,
                              color: selected
                                  ? KuColors.accent
                                  : KuColors.textMuted,
                            ),
                            title: Text(addr.label,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            subtitle: Text(
                              '${addr.formatted}${addr.phone.isNotEmpty ? '\n${addr.phone}' : ''}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: KuColors.danger, size: 20),
                              onPressed: () => sheetRef
                                  .read(customerStoreProvider.notifier)
                                  .deleteAddress(addr.id),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showQuickAddAddressDialog(
    BuildContext context,
    WidgetRef ref,
    KuStrings s,
    String initialPhone,
  ) {
    final labelCtrl = TextEditingController(text: s.t('المنزل', 'Home'));
    final districtCtrl = TextEditingController();
    final landmarkCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: initialPhone);
    KuGovernorate gov = ref.read(customerStoreProvider).selectedGovernorate;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.t('إضافة عنوان جديد', 'Add New Address')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelCtrl,
                decoration: InputDecoration(
                    labelText: s.t('التسمية (المنزل / العمل)', 'Label')),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<KuGovernorate>(
                initialValue: gov,
                decoration:
                    InputDecoration(labelText: s.t('المحافظة', 'Governorate')),
                items: kKuIraqGovernorates
                    .map((g) => DropdownMenuItem(
                          value: g,
                          child: Text(g.label(isArabic: s.isArabic)),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) gov = v;
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: districtCtrl,
                decoration: InputDecoration(
                    labelText: s.t('المنطقة / الحي *', 'District *')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: landmarkCtrl,
                decoration: InputDecoration(
                    labelText: s.t('أقرب نقطة دالة *', 'Nearest Landmark *')),
              ),
              const SizedBox(height: 10),
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: '077X XXX XXXX'),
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
              if (districtCtrl.text.trim().isEmpty ||
                  landmarkCtrl.text.trim().isEmpty) {
                return;
              }
              await ref.read(customerStoreProvider.notifier).addAddress(
                    label: labelCtrl.text.trim().isEmpty
                        ? s.t('المنزل', 'Home')
                        : labelCtrl.text.trim(),
                    governorate: gov.label(isArabic: s.isArabic),
                    district: districtCtrl.text.trim(),
                    nearestLandmark: landmarkCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(s.save),
          ),
        ],
      ),
    );
  }

  void _openRecentlyViewedSheet(BuildContext context, WidgetRef ref, KuStrings s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final viewed = sheetRef.watch(customerStoreProvider).recentlyViewed;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${s.t('شوهدت مؤخراً', 'Recently Viewed')} (${viewed.length})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (viewed.isNotEmpty)
                      TextButton(
                        onPressed: () => sheetRef
                            .read(customerStoreProvider.notifier)
                            .clearRecentlyViewed(),
                        child: Text(
                          s.t('مسح السجل', 'Clear'),
                          style: const TextStyle(color: KuColors.danger),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (viewed.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      s.t('لم تقم بعرض أي منتجات مؤخراً بعد.',
                          'You have not viewed any products recently.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: KuColors.textSecondary),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: viewed.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final p = viewed[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: KuProductImage(
                              source: p.imageUrls.isNotEmpty
                                  ? p.imageUrls.first
                                  : null,
                              width: 48,
                              height: 48,
                            ),
                          ),
                          title: Text(
                            p.localizedTitle(isArabic: s.isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            KuCurrency.format(p.priceIqd, isArabic: s.isArabic),
                            style: const TextStyle(
                              color: KuColors.accent,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_left_rounded),
                          onTap: () {
                            Navigator.of(ctx).pop();
                            context.push('/product/${p.id}');
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openSupportCenterSheet(BuildContext context, WidgetRef ref, KuStrings s) {
    final subjectCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    bool sending = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Consumer(
          builder: (ctx, sheetRef, _) {
            final session = sheetRef.watch(kuSessionProvider);
            final tickets = sheetRef.watch(customerStoreProvider).supportTickets;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.t('مركز المساعدة والدعم الفني', 'Help & Support Center'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.t(
                        'فريق دعم كيو شوب متواجد يومياً لمتابعة طلباتك واستفساراتك في كافة محافظات العراق.',
                        'Our support team assists daily with orders & inquiries across Iraq.',
                      ),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: KuColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (!session.isAuthenticated)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KuColors.accent,
                        ),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          context.push('/login');
                        },
                        icon: const Icon(Icons.login_rounded),
                        label: Text(s.t('سجل دخولك لإرسال تذكرة دعم',
                            'Sign in to submit a support ticket')),
                      )
                    else ...[
                      TextField(
                        controller: subjectCtrl,
                        decoration: InputDecoration(
                          labelText:
                              s.t('عنوان الاستفسار أو رقم الطلب', 'Subject'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: msgCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText:
                              s.t('تفاصيل الرسالة...', 'Describe your issue...'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KuColors.accent,
                        ),
                        onPressed: sending
                            ? null
                            : () async {
                                if (subjectCtrl.text.trim().isEmpty ||
                                    msgCtrl.text.trim().isEmpty) {
                                  return;
                                }
                                setModalState(() => sending = true);
                                final ok = await sheetRef
                                    .read(customerStoreProvider.notifier)
                                    .submitSupportTicket(
                                      subject: subjectCtrl.text,
                                      message: msgCtrl.text,
                                    );
                                if (!ctx.mounted) return;
                                setModalState(() {
                                  sending = false;
                                  if (ok) {
                                    subjectCtrl.clear();
                                    msgCtrl.clear();
                                  }
                                });
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      content: Text(
                                        s.t('تم إرسال تذكرة الدعم للإدارة بنجاح',
                                            'Support ticket submitted'),
                                      ),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text(
                            s.t('إرسال لفريق الدعم', 'Submit Support Ticket')),
                      ),
                      if (tickets.isNotEmpty) ...[
                        const Divider(height: 22),
                        Text(
                          s.t('تذاكرك السابقة', 'Your Tickets'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...tickets.take(4).map(
                              (t) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(t.subject,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                subtitle: Text(t.message,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                trailing: t.status == 'open'
                                    ? KuStatusChip.warning(
                                        s.t('مفتوحة', 'Open'))
                                    : KuStatusChip.success(
                                        s.t('تم الحل', 'Resolved')),
                              ),
                            ),
                      ],
                    ],
                  ],
                ),
              ),
            );
          },
        ),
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
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                      if (user != null) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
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
                            if (user.phone.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  user.phone,
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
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

          // 2. Order Status Metrics Strip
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

          // 3. Quick Shortcuts Grid (Wishlist / Cart / Addresses / Recently Viewed)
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
                  onTap: () => _openAddressesSheet(context, ref, s),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickShortcutTile(
                  icon: Icons.history_rounded,
                  color: const Color(0xFF8B5CF6),
                  label: s.t('شوهدت', 'Viewed'),
                  badgeCount: store.recentlyViewed.length,
                  onTap: () => _openRecentlyViewedSheet(context, ref, s),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 4. Preferences Section
          _SectionCard(
            title: s.t('التفضيلات والإعدادات', 'Preferences'),
            children: [
              ListTile(
                leading: const _TintedIconBadge(
                  icon: Icons.dark_mode_outlined,
                  color: Color(0xFF6366F1),
                ),
                title: Text(s.t('الوضع الليلي', 'Dark Mode'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: Switch(
                  activeTrackColor: KuColors.accent,
                  value: store.themeMode == ThemeMode.dark,
                  onChanged: (_) => ref
                      .read(customerStoreProvider.notifier)
                      .toggleThemeMode(),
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
                title:
                    s.t('مركز المساعدة والدعم الفني', 'Help Center & Support'),
                trailingText: store.supportTickets.isNotEmpty
                    ? '${store.supportTickets.length}'
                    : null,
                onTap: () => _openSupportCenterSheet(context, ref, s),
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
                trailingText: 'v1.5.0',
                onTap: () => _showInfoSheet(
                  context,
                  'KU SHOP v1.5.0',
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
