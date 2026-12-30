import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import '../providers/merchant_workspace_provider.dart';

class MerchantShellNav extends ConsumerWidget {
  final int currentIndex;

  const MerchantShellNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final pendingOrders = ref.watch(merchantWorkspaceProvider).pendingOrdersCount;

    return NavigationBar(
      selectedIndex: currentIndex,
      indicatorColor: KuColors.accentSoft,
      elevation: 0,
      onDestinationSelected: (i) {
        switch (i) {
          case 0:
            context.go('/dashboard');
          case 1:
            context.go('/products');
          case 2:
            context.go('/orders');
          case 3:
            context.go('/profile');
        }
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.analytics_outlined),
          selectedIcon: const Icon(Icons.analytics_rounded, color: KuColors.accent),
          label: s.t('لوحة التحكم', 'Dashboard'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.inventory_2_outlined),
          selectedIcon:
              const Icon(Icons.inventory_2_rounded, color: KuColors.accent),
          label: s.t('المنتجات', 'Products'),
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: pendingOrders > 0,
            backgroundColor: KuColors.accent,
            label: Text('$pendingOrders'),
            child: const Icon(Icons.shopping_bag_outlined),
          ),
          selectedIcon: Badge(
            isLabelVisible: pendingOrders > 0,
            backgroundColor: KuColors.accent,
            label: Text('$pendingOrders'),
            child: const Icon(Icons.shopping_bag_rounded, color: KuColors.accent),
          ),
          label: s.t('الطلبات', 'Orders'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.storefront_outlined),
          selectedIcon:
              const Icon(Icons.storefront_rounded, color: KuColors.accent),
          label: s.t('ملف التاجر', 'Profile'),
        ),
      ],
    );
  }
}
