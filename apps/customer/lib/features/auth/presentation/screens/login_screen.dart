import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';

class CustomerLoginScreen extends ConsumerStatefulWidget {
  const CustomerLoginScreen({super.key});

  @override
  ConsumerState<CustomerLoginScreen> createState() =>
      _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends ConsumerState<CustomerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref.read(kuSessionProvider.notifier).signInWithEmail(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
    if (ok && mounted) {
      await ref.read(customerStoreProvider.notifier).loadUserCommerceData();
      if (mounted) context.go('/home');
    }
  }

  Future<void> _googleSignIn() async {
    final ok = await ref.read(kuSessionProvider.notifier).signInWithGoogle();
    if (ok && mounted) {
      await ref.read(customerStoreProvider.notifier).loadUserCommerceData();
      if (mounted) context.go('/home');
    }
  }

  Future<void> _resetPassword() async {
    final s = KuStrings.of(context);
    final email = _emailCtrl.text.trim();
    if (KuValidators.email(email, isArabic: s.isArabic) != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              'أدخل بريدك الإلكتروني أولاً لإرسال رابط الاستعادة',
              'Enter your email address first to reset password',
            ),
          ),
        ),
      );
      return;
    }
    final ok =
        await ref.read(kuSessionProvider.notifier).sendPasswordReset(email);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              'تم إرسال رابط استعادة كلمة المرور إلى بريدك الإلكتروني',
              'Password reset link sent to your email',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final session = ref.watch(kuSessionProvider);

    return KuAuthScaffold(
      title: s.login,
      subtitle: s.t(
        'مرحباً بعودتك إلى كيو شوب. سجل دخولك لمتابعة طلباتك ومفضلتك.',
        'Welcome back to KU SHOP. Sign in to manage your orders and wishlist.',
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            s.t('ليس لديك حساب؟', "Don't have an account?"),
            style: const TextStyle(color: KuColors.textSecondary, fontSize: 13.5),
          ),
          TextButton(
            onPressed: () => context.push('/register'),
            child: Text(
              s.register,
              style: const TextStyle(
                color: KuColors.accent,
                fontWeight: FontWeight.w800,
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
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => KuValidators.email(v, isArabic: s.isArabic),
              decoration: InputDecoration(
                labelText: s.email,
                prefixIcon: const Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              validator: (v) => KuValidators.password(v, isArabic: s.isArabic),
              decoration: InputDecoration(
                labelText: s.password,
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
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: session.isBusy ? null : _resetPassword,
                child: Text(
                  s.forgotPassword,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: KuColors.accent,
                  ),
                ),
              ),
            ),
            if (session.error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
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
                  : Text(s.login),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    s.t('أو', 'OR'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: KuColors.textMuted,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: session.isBusy ? null : _googleSignIn,
              icon: const Icon(Icons.g_mobiledata_rounded,
                  size: 26, color: KuColors.accent),
              label: Text(
                s.t('المتابعة بحساب Google', 'Continue with Google'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
