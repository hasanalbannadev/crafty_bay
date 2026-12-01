import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/catalog_providers.dart';
import '../providers/nav_provider.dart';
import '../providers/product_providers.dart';
import '../widgets/async_view.dart';
import '../widgets/category_item.dart';
import '../widgets/home_banner.dart';
import '../widgets/home_header.dart';
import '../widgets/home_product_section.dart';
import '../widgets/section_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          // নিচে টেনে refresh করলে সব data আবার আসে
          onRefresh: () async {
            ref.invalidate(slidesProvider);
            ref.invalidate(categoriesProvider);
            ref.invalidate(productsProvider);
            ref.invalidate(homeProductsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const HomeHeader(),
              const SizedBox(height: 14),
              const HomeBanner(),
              SectionHeader(
                title: 'All Categories',
                onSeeAll: () => ref.read(navIndexProvider.notifier).state = 1,
              ),
              SizedBox(
                height: 92,
                child: AsyncView(
                  value: categories,
                  onRetry: () => ref.invalidate(categoriesProvider),
                  builder: (list) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: list
                        .take(4)
                        .map((c) => Expanded(child: CategoryItem(category: c)))
                        .toList(),
                  ),
                ),
              ),
              const HomeProductSection(title: 'Popular', tag: 'popular'),
              const HomeProductSection(title: 'Special', tag: 'special'),
              const HomeProductSection(title: 'New', tag: 'new'),
            ],
          ),
        ),
      ),
    );
  }
}
