import 'package:flutter/material.dart';

import '../../domain/entities/product_entity.dart';
import 'product_card.dart';

/// ৩ কলামের product grid (Wish List ও Category page এ ব্যবহার হয়)
class ProductGrid extends StatelessWidget {
  final List<ProductEntity> products;

  const ProductGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (_, i) => ProductCard(product: products[i]),
    );
  }
}
