import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/wishlist_provider.dart';
import '../widgets/async_view.dart';
import '../widgets/product_grid.dart';
import '../widgets/tab_app_bar.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: const TabAppBar(title: 'Wish List'),
      body: AsyncView(
        value: wishlist,
        onRetry: () => ref.invalidate(wishlistProvider),
        builder: (items) => items.isEmpty
            ? const Center(child: Text('Wish List খালি'))
            : ProductGrid(products: items.map((w) => w.product).toList()),
      ),
    );
  }
}
