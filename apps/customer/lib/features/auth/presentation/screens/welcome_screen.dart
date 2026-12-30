import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final session = ref.watch(kuSessionProvider);

    // Auto-restore saved customer session on app startup.
    if (!session.isInitializing && session.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/home');
      });
      return const Scaffold(
        backgroundColor: KuColors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KuBrandMark(height: 44),
              SizedBox(height: 18),
              CircularProgressIndicator(color: KuColors.accent),
            ],
          ),
        ),
      );
    }

    if (session.isInitializing) {
      return const Scaffold(
        backgroundColor: KuColors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KuBrandMark(height: 44),
              SizedBox(height: 18),
              CircularProgressIndicator(color: KuColors.accent),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: KuColors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const KuBrandMark(height: 36),
                      const KuLanguageButton(),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: KuColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: KuColors.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: KuColors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: KuColors.border),
                            boxShadow: KuShadows.card,
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 36,
                            color: KuColors.accent,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          s.t(
                            'تجربة تسوق عراقية فاخرة من متاجر موثوقة',
                            'A refined Iraqi multi-vendor marketplace',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.35,
                            color: KuColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.t(
                            'تصفح آلاف المنتجات الأصلية بالدينار العراقي مع توصيل لكافة المحافظات والدفع عند الاستلام.',
                            'Explore verified stores across Iraq in IQD with reliable delivery and cash on delivery.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.6,
                            color: KuColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () => context.go('/home'),
                    child: Text(s.t('تصفح المتجر الآن', 'Explore Marketplace')),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/login'),
                          child: Text(s.login),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/register'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: KuColors.accent,
                            side: const BorderSide(color: KuColors.accentBorder),
                          ),
                          child: Text(s.register),
                        ),
                      ),
                    ],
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
