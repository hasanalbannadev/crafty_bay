import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/async_view.dart';
import '../widgets/login_guard.dart';
import '../widgets/primary_button.dart';
import '../widgets/product_grid.dart';
import '../widgets/tab_app_bar.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);
    final loggedIn = ref.watch(authProvider).valueOrNull != null;

    return Scaffold(
      appBar: const TabAppBar(title: 'Wish List'),
      body: !loggedIn
          ? _GuestPrompt(onLogin: () => ensureLoggedIn(context))
          : AsyncView(
              value: wishlist,
              onRetry: () => ref.invalidate(wishlistProvider),
              builder: (items) => items.isEmpty
                  ? const Center(child: Text('Your wish list is empty'))
                  : ProductGrid(products: items.map((w) => w.product).toList()),
            ),
    );
  }
}

/// The wish list needs a login, so guests see a sign in button
class _GuestPrompt extends StatelessWidget {
  final Future<bool> Function() onLogin;

  const _GuestPrompt({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Sign in to see your wish list'),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Login',
            onPressed: () {
              onLogin();
            },
          ),
        ]),
      ),
    );
  }
}
