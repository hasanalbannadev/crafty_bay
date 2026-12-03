import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/ui_utils.dart';
import '../providers/product_providers.dart';
import '../screens/product_list_screen.dart';
import 'async_view.dart';
import 'product_card.dart';
import 'section_header.dart';

/// One product section of Home (Popular / Special / New), scrolls horizontally
class HomeProductSection extends ConsumerWidget {
  final String title;
  final String tag;

  const HomeProductSection({super.key, required this.title, required this.tag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(homeProductsProvider(tag));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(
        title: title,
        onSeeAll: () => pushPage(context, ProductListScreen(title: title, tag: tag)),
      ),
      SizedBox(
        height: 172,
        child: AsyncView(
          value: products,
          onRetry: () => ref.invalidate(homeProductsProvider(tag)),
          builder: (list) => list.isEmpty
              ? const Center(child: Text('No products found'))
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  padding: const EdgeInsets.only(bottom: 6),
                  itemBuilder: (_, i) =>
                      SizedBox(width: 112, child: ProductCard(product: list[i])),
                ),
        ),
      ),
    ]);
  }
}
