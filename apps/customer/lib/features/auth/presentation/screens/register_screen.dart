import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';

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
    final cleanPhone = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    final ok = await ref.read(kuSessionProvider.notifier).registerWithEmail(
          fullName: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: '+964$cleanPhone',
          password: _passwordCtrl.text,
          defaultGovernorate: _gov.id,
        );
    if (ok && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final session = ref.watch(kuSessionProvider);

    return KuAuthScaffold(
      title: s.register,
      subtitle: s.t(
        'أنشئ حسابك الجديد للتسوق من أفضل المتاجر العراقية.',
        'Create your account to shop from verified Iraqi stores.',
      ),
      footer: TextButton(
        onPressed: () => context.pop(),
        child: Text(
          s.t('لديك حساب بالفعل؟ تسجيل الدخول', 'Already have an account? Sign In'),
          style: const TextStyle(
            color: KuColors.charcoal,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameCtrl,
              validator: (v) =>
                  KuValidators.requiredField(v, s.fullName, isArabic: s.isArabic),
              decoration: InputDecoration(
                labelText: s.fullName,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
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
                validator: (v) =>
                    KuValidators.iraqPhone(v, isArabic: s.isArabic),
                decoration: const InputDecoration(
                  labelText: '+964 7XX XXX XXXX',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<KuGovernorate>(
              initialValue: _gov,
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
                if (v != null) setState(() => _gov = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: true,
              validator: (v) => KuValidators.password(v, isArabic: s.isArabic),
              decoration: InputDecoration(
                labelText: s.password,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
              ),
            ),
            if (session.error != null) ...[
              const SizedBox(height: 12),
              Text(
                session.error!.localized(isArabic: s.isArabic),
                style: const TextStyle(
                  color: KuColors.danger,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: session.isBusy ? null : _submit,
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
          ],
        ),
      ),
    );
  }
}
