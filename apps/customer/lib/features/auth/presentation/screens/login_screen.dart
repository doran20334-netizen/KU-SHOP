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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(kuSessionProvider.notifier).clearError();
    });
  }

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

  Future<void> _openResetPasswordDialog() async {
    final s = KuStrings.of(context);
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.t('استعادة كلمة المرور', 'Reset Password')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.t(
                'أدخل بريدك الإلكتروني المسجل وسنرسل لك رابطاً فورياً لتعيين كلمة مرور جديدة.',
                'Enter your registered email to receive a password reset link.',
              ),
              style: const TextStyle(
                fontSize: 13,
                color: KuColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: resetEmailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: s.email,
                prefixIcon: const Icon(Icons.mail_outline_rounded),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: KuColors.accent,
              minimumSize: const Size(100, 42),
            ),
            onPressed: () async {
              final email = resetEmailCtrl.text.trim();
              final err = KuValidators.email(email, isArabic: s.isArabic);
              if (err != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(err)),
                );
                return;
              }
              Navigator.of(ctx).pop();
              final ok = await ref
                  .read(kuSessionProvider.notifier)
                  .sendPasswordReset(email);
              if (ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text(
                      s.t(
                        'تم إرسال رابط استعادة كلمة المرور إلى $email',
                        'Password reset link sent to $email',
                      ),
                    ),
                  ),
                );
              }
            },
            child: Text(s.t('إرسال الرابط', 'Send Link')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final session = ref.watch(kuSessionProvider);

    return KuAuthScaffold(
      welcomePill: s.t('أهلاً بعودتك إلى كيو شوب', 'WELCOME BACK TO KU SHOP'),
      title: s.login,
      subtitle: s.t(
        'سجل دخولك لمزامنة سلتك، متابعة طلباتك، والاستفادة من كوبونات الخصم الحصرية.',
        'Sign in to sync your cart, track your orders, and unlock promo codes.',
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
                s.t('ليس لديك حساب؟', "Don't have an account?"),
                style: const TextStyle(
                    color: KuColors.textSecondary, fontSize: 13.5),
              ),
              TextButton(
                onPressed: () => context.pushReplacement('/register'),
                child: Text(
                  s.register,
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
              s.t('المتابعة كزائر لتصفح المتجر', 'Continue as Guest'),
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
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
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
                onPressed: session.isBusy ? null : _openResetPasswordDialog,
                child: Text(
                  s.forgotPassword,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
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
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: KuColors.danger, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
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
                ),
              ),
            ],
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
                  : Text(s.login),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    s.t('أو المتابعة السريعة', 'OR QUICK SIGN IN'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: KuColors.textMuted,
                      fontWeight: FontWeight.w700,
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
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
