import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/product_providers.dart';
import '../widgets/async_view.dart';
import '../widgets/product_grid.dart';

/// Category / Brand / Popular-Special-New এর product তালিকা (Electronics পর্দা)
class ProductListScreen extends ConsumerWidget {
  final String title;
  final String? category;
  final String? brand;
  final String? tag;

  const ProductListScreen({
    super.key,
    required this.title,
    this.category,
    this.brand,
    this.tag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tag;
    final query = ProductQuery(category: category, brand: brand, count: 60);
    final products =
        t != null ? ref.watch(homeProductsProvider(t)) : ref.watch(productsProvider(query));

    return Scaffold(
      appBar: AppBar(title: Text(title), leading: const BackButton()),
      body: AsyncView(
        value: products,
        onRetry: () => t != null
            ? ref.invalidate(homeProductsProvider(t))
            : ref.invalidate(productsProvider(query)),
        builder: (list) => list.isEmpty
            ? const Center(child: Text('কোনো product নেই'))
            : ProductGrid(products: list),
      ),
    );
  }
}
