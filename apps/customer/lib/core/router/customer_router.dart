import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/checkout/presentation/screens/cart_screen.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/checkout/presentation/screens/orders_screen.dart';
import '../../features/profile/presentation/screens/customer_profile_screen.dart';
import '../../features/profile/presentation/screens/wishlist_screen.dart';
import '../../features/storefront/presentation/screens/customer_home_screen.dart';
import '../../features/storefront/presentation/screens/discovery_screen.dart';
import '../../features/storefront/presentation/screens/product_details_screen.dart';

/// Smooth ~1s luxury glide + fade transition for main tabs & sections.
CustomTransitionPage<void> _luxuryTabPage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 950),
    reverseTransitionDuration: const Duration(milliseconds: 700),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuart,
        reverseCurve: Curves.easeInCubic,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.035),
        end: Offset.zero,
      ).animate(curved);
      final scale = Tween<double>(begin: 0.98, end: 1.0).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: slide,
          child: ScaleTransition(
            scale: scale,
            child: child,
          ),
        ),
      );
    },
  );
}

/// Cinematic ~1.05s slide-up + scale + fade transition for detail & modal pages.
CustomTransitionPage<void> _luxuryDetailPage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 1050),
    reverseTransitionDuration: const Duration(milliseconds: 750),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutExpo,
        reverseCurve: Curves.easeInQuart,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(curved);
      final scale = Tween<double>(begin: 0.955, end: 1.0).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: slide,
          child: ScaleTransition(
            scale: scale,
            child: child,
          ),
        ),
      );
    },
  );
}

final GoRouter customerRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (_, state) => _luxuryTabPage(state, const WelcomeScreen()),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (_, state) =>
          _luxuryDetailPage(state, const CustomerLoginScreen()),
    ),
    GoRoute(
      path: '/register',
      pageBuilder: (_, state) =>
          _luxuryDetailPage(state, const CustomerRegisterScreen()),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (_, state) =>
          _luxuryTabPage(state, const CustomerHomeScreen()),
    ),
    GoRoute(
      path: '/discover',
      pageBuilder: (_, state) =>
          _luxuryTabPage(state, const DiscoveryScreen()),
    ),
    GoRoute(
      path: '/product/:id',
      pageBuilder: (_, state) => _luxuryDetailPage(
        state,
        ProductDetailsScreen(
          productId: state.pathParameters['id'] ?? '',
        ),
      ),
    ),
    GoRoute(
      path: '/cart',
      pageBuilder: (_, state) => _luxuryTabPage(state, const CartScreen()),
    ),
    GoRoute(
      path: '/checkout',
      pageBuilder: (_, state) =>
          _luxuryDetailPage(state, const CheckoutScreen()),
    ),
    GoRoute(
      path: '/orders',
      pageBuilder: (_, state) => _luxuryTabPage(state, const OrdersScreen()),
    ),
    GoRoute(
      path: '/wishlist',
      pageBuilder: (_, state) =>
          _luxuryDetailPage(state, const WishlistScreen()),
    ),
    GoRoute(
      path: '/profile',
      pageBuilder: (_, state) =>
          _luxuryTabPage(state, const CustomerProfileScreen()),
    ),
  ],
);
