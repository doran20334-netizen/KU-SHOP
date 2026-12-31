import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../../storefront/presentation/providers/customer_store_provider.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final PageController _pageCtrl = PageController();
  Timer? _slideTimer;
  int _slideIndex = 0;

  @override
  void initState() {
    super.initState();
    _slideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageCtrl.hasClients) return;
      final next = (_slideIndex + 1) % 3;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutQuart,
      );
    });
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _quickGoogleSignIn() async {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Auto-restore saved customer session on app startup.
    if (!session.isInitializing && session.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/home');
      });
      return Scaffold(
        backgroundColor: isDark ? KuColors.darkBg : KuColors.white,
        body: const Center(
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
      return Scaffold(
        backgroundColor: isDark ? KuColors.darkBg : KuColors.white,
        body: const Center(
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

    final slides = [
      (
        badge: s.t('أهلاً بك في كيو شوب العراق', 'WELCOME TO KU SHOP IRAQ'),
        title: s.t(
          'تجربة تسوق عراقية فاخرة من متاجر موثوقة',
          'A refined Iraqi multi-vendor marketplace',
        ),
        subtitle: s.t(
          'تصفح آلاف المنتجات الأصلية بالدينار العراقي من متاجر عراقية معتمدة ومختارة بعناية.',
          'Shop 100% authentic products in IQD directly from verified Iraqi stores.',
        ),
        icon: Icons.local_mall_rounded,
        accent: KuColors.accent,
      ),
      (
        badge: s.t('تغطية شاملة لـ 18 محافظة', 'ALL 18 GOVERNORATES'),
        title: s.t(
          'توصيل سريع من بغداد وأربيل والبصرة لكل العراق',
          'Fast nationwide delivery across all of Iraq',
        ),
        subtitle: s.t(
          'تتبع فوري لحالة طلبك خطوة بخطوة مع خيارات التوصيل العادي والسريع خلال 24 ساعة.',
          'Live step-by-step order tracking with standard and 24-hour express shipping.',
        ),
        icon: Icons.local_shipping_rounded,
        accent: const Color(0xFFF59E0B),
      ),
      (
        badge: s.t('ضمان وأمان تام', 'BUYER PROTECTION'),
        title: s.t(
          'ادفع نقداً عند الاستلام مع كود خصم ترحيبي KU10',
          'Cash on Delivery + 10% Welcome Code KU10',
        ),
        subtitle: s.t(
          'افحص منتجك عند الاستلام مع ضمان استبدال واسترجاع مجاني خلال 7 أيام.',
          'Inspect your order on delivery with free 7-day returns & exchanges.',
        ),
        icon: Icons.verified_user_rounded,
        accent: const Color(0xFF38BDF8),
      ),
    ];

    return Scaffold(
      backgroundColor: isDark ? KuColors.darkBg : const Color(0xFFF7F7FA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Top Header Bar
                  Row(
                    children: [
                      const KuBrandMark(height: 34),
                      const Spacer(),
                      const KuLanguageButton(),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2. Luxury Dark-Gradient Interactive Onboarding Showcase
                  Container(
                    height: 256,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          Color(0xFF1F1F26),
                          Color(0xFF121217),
                          Color(0xFF281913),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -40,
                          left: -30,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: KuColors.accent.withValues(alpha: 0.16),
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Expanded(
                              child: PageView.builder(
                                controller: _pageCtrl,
                                itemCount: slides.length,
                                onPageChanged: (i) =>
                                    setState(() => _slideIndex = i),
                                itemBuilder: (_, i) {
                                  final slide = slides[i];
                                  return Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        22, 20, 22, 8),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 44,
                                              height: 44,
                                              decoration: BoxDecoration(
                                                color: slide.accent
                                                    .withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: slide.accent
                                                      .withValues(alpha: 0.55),
                                                ),
                                              ),
                                              child: Icon(
                                                slide.icon,
                                                color: slide.accent,
                                                size: 23,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Flexible(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 11,
                                                  vertical: 5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  slide.badge,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          slide.title,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 19.5,
                                            fontWeight: FontWeight.w900,
                                            height: 1.32,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          slide.subtitle,
                                          textAlign: TextAlign.center,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            height: 1.55,
                                            color: Colors.white
                                                .withValues(alpha: 0.78),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            // Slide Indicators
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  slides.length,
                                  (i) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 280),
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    height: 6,
                                    width: _slideIndex == i ? 24 : 6,
                                    decoration: BoxDecoration(
                                      color: _slideIndex == i
                                          ? KuColors.accent
                                          : Colors.white.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. Trust Micro-Highlights Row
                  Row(
                    children: [
                      Expanded(
                        child: _WelcomeTrustChip(
                          icon: Icons.verified_outlined,
                          label: s.t('متاجر موثقة', 'Verified Stores'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _WelcomeTrustChip(
                          icon: Icons.payments_outlined,
                          label: s.t('دفع عند الاستلام', 'Cash on Delivery'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _WelcomeTrustChip(
                          icon: Icons.card_giftcard_rounded,
                          label: s.t('كود خصم KU10', 'Code: KU10'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 4. Primary CTA: Explore Marketplace Immediately
                  ElevatedButton.icon(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.storefront_rounded, size: 20),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KuColors.accent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    label: Text(
                      s.t('تصفح المتجر الآن', 'Explore Marketplace'),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 5. Login & Register Gateway Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? KuColors.darkSurface : KuColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? KuColors.darkBorder : KuColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => context.push('/login'),
                                icon: const Icon(Icons.login_rounded, size: 18),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 46),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                label: Text(s.login),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => context.push('/register'),
                                icon: const Icon(
                                    Icons.person_add_alt_1_rounded,
                                    size: 18),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: KuColors.charcoal,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 46),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                label: Text(s.register),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: session.isBusy ? null : _quickGoogleSignIn,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 46),
                            side: BorderSide(
                              color: isDark
                                  ? KuColors.darkBorder
                                  : KuColors.accentBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: session.isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: KuColors.accent,
                                  ),
                                )
                              : const Icon(Icons.g_mobiledata_rounded,
                                  size: 26, color: KuColors.accent),
                          label: Text(
                            s.t('الدخول السريع بحساب Google',
                                'Quick Continue with Google'),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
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

class _WelcomeTrustChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _WelcomeTrustChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: isDark ? KuColors.darkSurface : KuColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: isDark ? KuColors.darkBorder : KuColors.border,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: KuColors.accent),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
