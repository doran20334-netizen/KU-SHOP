import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import '../providers/admin_workspace_provider.dart';

class AdminShellNav extends ConsumerWidget {
  final int currentIndex;

  const AdminShellNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final ws = ref.watch(adminWorkspaceProvider);
    final pendingTotal = ws.pendingMerchantApprovals + ws.pendingProductReviews;

    return NavigationBar(
      selectedIndex: currentIndex,
      indicatorColor: KuColors.accentSoft,
      elevation: 0,
      onDestinationSelected: (i) {
        switch (i) {
          case 0:
            context.go('/dashboard');
          case 1:
            context.go('/approvals');
          case 2:
            context.go('/users-orders');
          case 3:
            context.go('/finance');
        }
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.dashboard_outlined),
          selectedIcon: const Icon(Icons.dashboard_rounded, color: KuColors.accent),
          label: s.t('الإدارة', 'Overview'),
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: pendingTotal > 0,
            backgroundColor: KuColors.accent,
            label: Text('$pendingTotal'),
            child: const Icon(Icons.fact_check_outlined),
          ),
          selectedIcon: Badge(
            isLabelVisible: pendingTotal > 0,
            backgroundColor: KuColors.accent,
            label: Text('$pendingTotal'),
            child: const Icon(Icons.fact_check_rounded, color: KuColors.accent),
          ),
          label: s.t('الموافقات', 'Approvals'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.people_outline_rounded),
          selectedIcon: const Icon(Icons.people_rounded, color: KuColors.accent),
          label: s.t('المستخدمون', 'Users'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.account_balance_outlined),
          selectedIcon:
              const Icon(Icons.account_balance_rounded, color: KuColors.accent),
          label: s.t('المالية', 'Finance'),
        ),
      ],
    );
  }
}
