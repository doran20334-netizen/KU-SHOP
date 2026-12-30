import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../control_panel/presentation/providers/admin_workspace_provider.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _autoChecking = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyAdminAndEnter() async {
    final session = ref.read(kuSessionProvider);
    if (!session.isAuthenticated) return;
    if (session.hasAnyRole({KuUserRole.admin, KuUserRole.superAdmin})) {
      await ref.read(adminWorkspaceProvider.notifier).loadPlatformData();
      if (mounted) context.go('/dashboard');
    } else if (mounted) {
      context.go('/access-denied');
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref.read(kuSessionProvider.notifier).signInWithEmail(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
    if (ok) await _verifyAdminAndEnter();
  }

  Future<void> _googleSignIn() async {
    final ok = await ref.read(kuSessionProvider.notifier).signInWithGoogle();
    if (ok) await _verifyAdminAndEnter();
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    final session = ref.watch(kuSessionProvider);

    if (session.isInitializing ||
        (session.isAuthenticated && !_autoChecking && !session.isBusy)) {
      if (session.isAuthenticated && !_autoChecking && !session.isBusy) {
        _autoChecking = true;
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _verifyAdminAndEnter());
      }
      return const Scaffold(
        backgroundColor: KuColors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KuBrandMark(height: 40, badgeLabel: 'ADMIN'),
              SizedBox(height: 18),
              CircularProgressIndicator(color: KuColors.accent),
            ],
          ),
        ),
      );
    }

    return KuAuthScaffold(
      appBadge: s.t('لوحة الإدارة', 'ADMIN'),
      title: s.t('دخول إدارة KU SHOP', 'KU SHOP Admin Sign In'),
      subtitle: s.t(
        'وصول مخصص للمشرفين والمدراء المعتمدين فقط عبر التحقق من الصلاحيات على السيرفر.',
        'Restricted to server-verified platform administrators only.',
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
                prefixIcon: const Icon(Icons.admin_panel_settings_outlined),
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
                  icon: Icon(_obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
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
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: session.isBusy ? null : _googleSignIn,
              icon: const Icon(Icons.g_mobiledata_rounded,
                  size: 26, color: KuColors.accent),
              label: Text(
                s.t('الدخول بحساب Google الإداري', 'Continue with Admin Google'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
