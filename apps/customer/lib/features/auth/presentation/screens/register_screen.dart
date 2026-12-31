import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';

class CustomerRegisterScreen extends ConsumerStatefulWidget {
  const CustomerRegisterScreen({super.key});

  @override
  ConsumerState<CustomerRegisterScreen> createState() =>
      _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState
    extends ConsumerState<CustomerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  KuGovernorate _gov = kKuIraqGovernorates.first;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(kuSessionProvider.notifier).clearError();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final normalizedPhone = KuValidators.normalizeIraqPhone(_phoneCtrl.text);
    final ok = await ref.read(kuSessionProvider.notifier).registerWithEmail(
          fullName: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: normalizedPhone,
          password: _passwordCtrl.text,
          defaultGovernorate: _gov.id,
        );
    if (ok && mounted) {
      ref.read(customerStoreProvider.notifier).setGovernorate(_gov);
      await ref.read(customerStoreProvider.notifier).loadUserCommerceData();
      if (mounted) context.go('/home');
    }
  }

  Future<void> _googleSignUp() async {
    final ok = await ref.read(kuSessionProvider.notifier).signInWithGoogle();
    if (ok && mounted) {
      await ref.read(customerStoreProvider.notifier).loadUserCommerceData();
      if (mounted) context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final session = ref.watch(kuSessionProvider);

    return KuAuthScaffold(
      welcomePill: s.t('عضوية عميل كيو شوب المجانية', 'FREE KU SHOP MEMBERSHIP'),
      title: s.register,
      subtitle: s.t(
        'أنشئ حسابك خلال ثوانٍ واحصل على معرّف عميل خاص (KU-C) وكود خصم ترحيبي KU10.',
        'Create your account in seconds and unlock welcome code KU10 & order tracking.',
      ),
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      },
      footer: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.t('لديك حساب بالفعل؟', 'Already have an account?'),
                style: const TextStyle(
                  color: KuColors.textSecondary,
                  fontSize: 13.5,
                ),
              ),
              TextButton(
                onPressed: () => context.pushReplacement('/login'),
                child: Text(
                  s.login,
                  style: const TextStyle(
                    color: KuColors.accent,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () => context.go('/home'),
            icon: const Icon(Icons.storefront_outlined, size: 17),
            label: Text(
              s.t('تصفح المتجر أولاً بدون تسجيل', 'Browse Marketplace First'),
              style: const TextStyle(
                color: KuColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Perks Strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: KuColors.accentSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KuColors.accentBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard_rounded,
                      color: KuColors.accent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.t(
                        'هدية التسجيل: خصم 10% على طلبك الأول بكود KU10',
                        'Welcome Gift: 10% OFF your first order with code KU10',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: KuColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              validator: (v) => KuValidators.requiredField(
                v,
                s.fullName,
                isArabic: s.isArabic,
              ),
              decoration: InputDecoration(
                labelText: s.fullName,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) => KuValidators.email(v, isArabic: s.isArabic),
              decoration: InputDecoration(
                labelText: s.email,
                prefixIcon: const Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    KuValidators.iraqPhone(v, isArabic: s.isArabic),
                decoration: InputDecoration(
                  labelText: s.t('077X XXX XXXX — رقم الهاتف', '077X XXX XXXX'),
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<KuGovernorate>(
              initialValue: _gov,
              decoration: InputDecoration(
                labelText: s.t('المحافظة الافتراضية للتوصيل', 'Governorate'),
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
                if (v != null) setState(() => _gov = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => KuValidators.password(v, isArabic: s.isArabic),
              decoration: InputDecoration(
                labelText: s.password,
                helperText: s.t('8 أحرف أو أرقام على الأقل',
                    'At least 8 characters'),
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            if (session.error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: KuColors.dangerSoft,
                  borderRadius: BorderRadius.circular(KuRadius.sm),
                ),
                child: Text(
                  session.error!.localized(isArabic: s.isArabic),
                  style: const TextStyle(
                    color: KuColors.danger,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: session.isBusy ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: KuColors.accent,
              ),
              child: session.isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Text(s.register),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: session.isBusy ? null : _googleSignUp,
              icon: const Icon(Icons.g_mobiledata_rounded,
                  size: 26, color: KuColors.accent),
              label: Text(
                s.t('التسجيل السريع بحساب Google', 'Sign Up with Google'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
