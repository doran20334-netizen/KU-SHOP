import 'package:flutter/material.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'ku_language_button.dart';

/// Clean, responsive authentication canvas shared by Customer, Merchant, and Admin apps.
class KuAuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? appBadge;
  final Widget child;
  final Widget? footer;

  const KuAuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.appBadge,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuColors.surfaceSecondary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      KuBrandMark(height: 36, badgeLabel: appBadge),
                      const KuLanguageButton(),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: KuColors.white,
                      borderRadius: BorderRadius.circular(KuRadius.xl),
                      border: Border.all(color: KuColors.border),
                      boxShadow: KuShadows.card,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: KuColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color: KuColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 22),
                        child,
                      ],
                    ),
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 16),
                    footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Security screen shown when a signed-in account lacks the required server role.
class KuRoleAccessDeniedView extends StatelessWidget {
  final String title;
  final String message;
  final String signOutLabel;
  final VoidCallback onSignOut;

  const KuRoleAccessDeniedView({
    super.key,
    required this.title,
    required this.message,
    required this.signOutLabel,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuColors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: KuColors.dangerSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.gpp_bad_outlined,
                      size: 40,
                      color: KuColors.danger,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: KuColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.6,
                      color: KuColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton.icon(
                    onPressed: onSignOut,
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(signOutLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
