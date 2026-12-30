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

final GoRouter customerRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: '/login', builder: (_, __) => const CustomerLoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const CustomerRegisterScreen()),
    GoRoute(path: '/home', builder: (_, __) => const CustomerHomeScreen()),
    GoRoute(path: '/discover', builder: (_, __) => const DiscoveryScreen()),
    GoRoute(
      path: '/product/:id',
      builder: (_, state) => ProductDetailsScreen(
        productId: state.pathParameters['id'] ?? '',
      ),
    ),
    GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
    GoRoute(path: '/orders', builder: (_, __) => const OrdersScreen()),
    GoRoute(path: '/wishlist', builder: (_, __) => const WishlistScreen()),
    GoRoute(path: '/profile', builder: (_, __) => const CustomerProfileScreen()),
  ],
);
