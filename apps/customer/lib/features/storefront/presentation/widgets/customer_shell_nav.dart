import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import '../providers/customer_store_provider.dart';

class CustomerShellNav extends ConsumerWidget {
  final int currentIndex;

  const CustomerShellNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = KuStrings.of(context);
    final cartCount = ref.watch(customerStoreProvider).cartCount;

    return NavigationBar(
      selectedIndex: currentIndex,
      backgroundColor: Theme.of(context).colorScheme.surface,
      indicatorColor: KuColors.accentSoft,
      elevation: 0,
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            context.go('/home');
          case 1:
            context.go('/discover');
          case 2:
            context.go('/cart');
          case 3:
            context.go('/orders');
          case 4:
            context.go('/profile');
        }
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded, color: KuColors.accent),
          label: s.home,
        ),
        NavigationDestination(
          icon: const Icon(Icons.grid_view_outlined),
          selectedIcon:
              const Icon(Icons.grid_view_rounded, color: KuColors.accent),
          label: s.categories,
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: cartCount > 0,
            backgroundColor: KuColors.accent,
            label: Text('$cartCount'),
            child: const Icon(Icons.shopping_bag_outlined),
          ),
          selectedIcon: Badge(
            isLabelVisible: cartCount > 0,
            backgroundColor: KuColors.accent,
            label: Text('$cartCount'),
            child:
                const Icon(Icons.shopping_bag_rounded, color: KuColors.accent),
          ),
          label: s.cart,
        ),
        NavigationDestination(
          icon: const Icon(Icons.receipt_long_outlined),
          selectedIcon:
              const Icon(Icons.receipt_long_rounded, color: KuColors.accent),
          label: s.orders,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline_rounded),
          selectedIcon:
              const Icon(Icons.person_rounded, color: KuColors.accent),
          label: s.profile,
        ),
      ],
    );
  }
}
