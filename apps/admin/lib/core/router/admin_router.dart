import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_localization/ku_localization.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'package:ku_shared_widgets/ku_shared_widgets.dart';
import '../../features/auth/presentation/screens/admin_login_screen.dart';
import '../../features/control_panel/presentation/screens/admin_approvals_screen.dart';
import '../../features/control_panel/presentation/screens/admin_dashboard_screen.dart';
import '../../features/control_panel/presentation/screens/admin_finance_settings_screen.dart';
import '../../features/control_panel/presentation/screens/admin_users_orders_screen.dart';

final GoRouter adminRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const AdminLoginScreen()),
    GoRoute(
      path: '/access-denied',
      builder: (context, __) => Consumer(
        builder: (context, ref, _) {
          final s = KuStrings.of(context);
          return KuRoleAccessDeniedView(
            title: s.t('وصول غير مصرح به', 'Unauthorized Access'),
            message: s.t(
              'هذا الحساب لا يملك صلاحيات إدارية (admin / super_admin) موثقة على السيرفر.',
              'This account does not have server-verified admin privileges.',
            ),
            signOutLabel: s.logout,
            onSignOut: () async {
              await ref.read(kuSessionProvider.notifier).signOut();
              if (context.mounted) context.go('/');
            },
          );
        },
      ),
    ),
    GoRoute(path: '/dashboard', builder: (_, __) => const AdminDashboardScreen()),
    GoRoute(path: '/approvals', builder: (_, __) => const AdminApprovalsScreen()),
    GoRoute(
        path: '/users-orders',
        builder: (_, __) => const AdminUsersOrdersScreen()),
    GoRoute(
        path: '/finance',
        builder: (_, __) => const AdminFinanceSettingsScreen()),
  ],
);
