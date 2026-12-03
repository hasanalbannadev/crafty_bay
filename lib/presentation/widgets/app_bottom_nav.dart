import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_provider.dart';

/// Home, Categories, Cart, Wish bar, shared by the main shell and the detail screens.
/// With `detail: true` a tap closes the open screens and jumps to that tab.
class AppBottomNav extends ConsumerWidget {
  final int? current;
  final bool detail;

  const AppBottomNav({super.key, this.current, this.detail = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navIndex = ref.watch(navIndexProvider);
    final int index = current ?? navIndex;
    final cartCount = ref.watch(cartProvider).valueOrNull?.length ?? 0;

    return BottomNavigationBar(
      currentIndex: index,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textLight,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      onTap: (i) {
        ref.read(navIndexProvider.notifier).state = i;
        if (detail) Navigator.of(context).popUntil((r) => r.isFirst);
      },
      items: [
        const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), label: 'Home'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined), label: 'Categories'),
        BottomNavigationBarItem(
          icon: Badge(
            isLabelVisible: cartCount > 0,
            label: Text('$cartCount'),
            child: const Icon(Icons.shopping_basket_outlined),
          ),
          label: 'Cart',
        ),
        const BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard_outlined), label: 'Wish'),
      ],
    );
  }
}
