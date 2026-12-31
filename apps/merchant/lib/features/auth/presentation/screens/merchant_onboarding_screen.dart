import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../workspace/presentation/providers/merchant_workspace_provider.dart';

/// Section 6.A: Merchant Onboarding, Store Creation & Admin Approval Workflow.
class MerchantOnboardingScreen extends ConsumerStatefulWidget {
  const MerchantOnboardingScreen({super.key});

  @override
  ConsumerState<MerchantOnboardingScreen> createState() =>
      _MerchantOnboardingScreenState();
}

class _MerchantOnboardingScreenState
    extends ConsumerState<MerchantOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameArCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  KuGovernorate _gov = kKuIraqGovernorates.first;
  bool _submitting = false;

  @override
  void dispose() {
    _nameArCtrl.dispose();
    _nameEnCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _licenseCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitApplication(KuStrings s) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(merchantWorkspaceProvider.notifier)
          .submitMerchantApplication(
            nameAr: _nameArCtrl.text,
            nameEn: _nameEnCtrl.text,
            description: _descCtrl.text,
            governorate: _gov.id,
            address: _addressCtrl.text,
            phone: KuValidators.normalizeIraqPhone(_phoneCtrl.text),
            businessLicenseRef: _licenseCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            s.t(
              'تم إرسال طلب فتح المتجر للإدارة بنجاح — بانتظار الاعتماد',
              'Merchant application submitted for Admin approval',
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t('تعذر إرسال الطلب حالياً، يرجى المحاولة مجدداً',
                'Could not submit application right now'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final ws = ref.watch(merchantWorkspaceProvider);
    final store = ws.store;

    return Scaffold(
      appBar: AppBar(
        title: const KuBrandMark(height: 30, badgeLabel: 'MERCHANT'),
        actions: [
          const Center(child: KuLanguageButton()),
          IconButton(
            tooltip: s.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(kuSessionProvider.notifier).signOut();
              if (context.mounted) context.go('/');
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (store != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: store.approvalStatus == MerchantApprovalStatus.approved
                        ? KuColors.successSoft
                        : KuColors.accentSoft,
                    borderRadius: BorderRadius.circular(KuRadius.lg),
                    border: Border.all(
                      color: store.approvalStatus ==
                              MerchantApprovalStatus.approved
                          ? KuColors.success
                          : KuColors.accentBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            store.approvalStatus ==
                                    MerchantApprovalStatus.approved
                                ? Icons.verified_rounded
                                : Icons.hourglass_top_rounded,
                            color: store.approvalStatus ==
                                    MerchantApprovalStatus.approved
                                ? KuColors.success
                                : KuColors.accent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${s.t('حالة المتجر', 'Store Status')}: ${s.isArabic ? store.approvalStatus.labelAr : store.approvalStatus.labelEn}',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        store.approvalStatus == MerchantApprovalStatus.approved
                            ? s.t(
                                'تم اعتماد متجرك "${store.nameAr}" بنجاح! يمكنك الآن إدارة منتجاتك وطلباتك.',
                                'Your store "${store.nameEn}" is approved and active!',
                              )
                            : s.t(
                                'طلبك لمتجر "${store.nameAr}" قيد المراجعة من قبل إدارة KU SHOP. لا يمكن البيع الفعلي قبل الاعتماد الرسمي.',
                                'Your application for "${store.nameAr}" is pending Admin verification before selling is enabled.',
                              ),
                        style: const TextStyle(fontSize: 13.5, height: 1.55),
                      ),
                      const SizedBox(height: 14),
                      if (store.approvalStatus == MerchantApprovalStatus.approved)
                        ElevatedButton(
                          onPressed: () => context.go('/dashboard'),
                          child: Text(s.t('الدخول إلى لوحة التاجر', 'Open Merchant Dashboard')),
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: () => ref
                              .read(merchantWorkspaceProvider.notifier)
                              .loadMerchantData(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(s.t('تحديث حالة الاعتماد', 'Refresh Approval Status')),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              if (store == null ||
                  store.approvalStatus == MerchantApprovalStatus.rejected)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            s.t('تسجيل متجر جديد في KU SHOP',
                                'Register Your Store on KU SHOP'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.t(
                              'أكمل بيانات متجرك ووثائق التوثيق لمراجعتها واعتمادها من الإدارة.',
                              'Complete your business details for Admin verification.',
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              color: KuColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameArCtrl,
                            validator: (v) => KuValidators.requiredField(
                                v, s.t('اسم المتجر بالعربية', 'Arabic Store Name'),
                                isArabic: s.isArabic),
                            decoration: InputDecoration(
                              labelText: s.t('اسم المتجر (عربي)', 'Store Name (Arabic)'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nameEnCtrl,
                            decoration: InputDecoration(
                              labelText: s.t('اسم المتجر (إنجليزي)', 'Store Name (English)'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 2,
                            validator: (v) => KuValidators.requiredField(
                                v, s.t('وصف المتجر', 'Description'),
                                isArabic: s.isArabic),
                            decoration: InputDecoration(
                              labelText: s.t('وصف المتجر والنشاط التجاري',
                                  'Store & Business Description'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<KuGovernorate>(
                            initialValue: _gov,
                            decoration: InputDecoration(
                              labelText: s.t('المحافظة', 'Governorate'),
                            ),
                            items: kKuIraqGovernorates
                                .map((g) => DropdownMenuItem(
                                      value: g,
                                      child: Text(g.label(isArabic: s.isArabic)),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _gov = v);
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _addressCtrl,
                            validator: (v) => KuValidators.requiredField(
                                v, s.t('عنوان المتجر', 'Store Address'),
                                isArabic: s.isArabic),
                            decoration: InputDecoration(
                              labelText: s.t('عنوان المتجر الكامل', 'Full Store Address'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextFormField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              validator: (v) =>
                                  KuValidators.iraqPhone(v, isArabic: s.isArabic),
                              decoration: const InputDecoration(
                                labelText: '+964 7XX XXX XXXX',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _licenseCtrl,
                            validator: (v) => KuValidators.requiredField(
                                v, s.t('رقم الإجازة أو الهوية التجارية', 'Business ID / License'),
                                isArabic: s.isArabic),
                            decoration: InputDecoration(
                              labelText: s.t('رقم السجل التجاري / وثيقة التوثيق',
                                  'Business License / Verification ID'),
                            ),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: _submitting
                                ? null
                                : () => _submitApplication(s),
                            child: _submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(s.t('إرسال طلب فتح المتجر', 'Submit Store Application')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
