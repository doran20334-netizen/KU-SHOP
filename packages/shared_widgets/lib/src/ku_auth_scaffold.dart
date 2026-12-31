import 'package:flutter/material.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'ku_language_button.dart';

/// Luxury responsive authentication canvas shared by Customer, Merchant, and Admin apps.
class KuAuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? appBadge;
  final String? welcomePill;
  final VoidCallback? onBack;
  final Widget child;
  final Widget? footer;

  const KuAuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.appBadge,
    this.welcomePill,
    this.onBack,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: isDark ? KuColors.darkBg : const Color(0xFFF6F6F9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar
                  Row(
                    children: [
                      if (onBack != null || canPop) ...[
                        Material(
                          color: isDark ? KuColors.darkSurface : KuColors.white,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onBack ?? () => Navigator.of(context).maybePop(),
                            child: Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? KuColors.darkBorder
                                      : KuColors.border,
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 19,
                                color: isDark ? Colors.white : KuColors.charcoal,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: KuBrandMark(height: 34, badgeLabel: appBadge),
                        ),
                      ),
                      const KuLanguageButton(),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Luxury Welcome Header Banner + Auth Card
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: isDark ? KuColors.darkSurface : KuColors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? KuColors.darkBorder : KuColors.border,
                      ),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Dark Luxury Header Strip
                        Container(
                          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                Color(0xFF1E1E24),
                                Color(0xFF131318),
                                Color(0xFF281A14),
                              ],
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: -30,
                                left: -20,
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        KuColors.accent.withValues(alpha: 0.18),
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (welcomePill != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: KuColors.accent
                                            .withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: KuColors.accent
                                              .withValues(alpha: 0.55),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.auto_awesome_rounded,
                                              size: 13,
                                              color: Color(0xFFFBBF24)),
                                          const SizedBox(width: 5),
                                          Text(
                                            welcomePill!,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    subtitle,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.55,
                                      color:
                                          Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Form Body
                        Padding(
                          padding: const EdgeInsets.all(22),
                          child: child,
                        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? KuColors.darkBg : KuColors.white,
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
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : KuColors.charcoal,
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
