import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/merchant_login_screen.dart';
import '../../features/auth/presentation/screens/merchant_onboarding_screen.dart';
import '../../features/workspace/presentation/screens/merchant_dashboard_screen.dart';
import '../../features/workspace/presentation/screens/merchant_orders_screen.dart';
import '../../features/workspace/presentation/screens/merchant_products_screen.dart';
import '../../features/workspace/presentation/screens/merchant_profile_screen.dart';

final GoRouter merchantRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const MerchantLoginScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const MerchantOnboardingScreen()),
    GoRoute(path: '/dashboard', builder: (_, __) => const MerchantDashboardScreen()),
    GoRoute(path: '/products', builder: (_, __) => const MerchantProductsScreen()),
    GoRoute(path: '/orders', builder: (_, __) => const MerchantOrdersScreen()),
    GoRoute(path: '/profile', builder: (_, __) => const MerchantProfileScreen()),
  ],
);
