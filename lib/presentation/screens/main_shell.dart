import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/nav_provider.dart';
import '../widgets/app_bottom_nav.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'wishlist_screen.dart';

/// Main shell with the bottom navigation: Home, Categories, Cart, Wish
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(navIndexProvider);

    return PopScope(
      // Back on any other tab goes to Home instead of closing the app
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(navIndexProvider.notifier).state = 0;
      },
      child: Scaffold(
        body: IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            CategoriesScreen(),
            CartScreen(),
            WishlistScreen(),
          ],
        ),
        bottomNavigationBar: const AppBottomNav(),
      ),
    );
  }
}
