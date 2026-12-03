import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/product_providers.dart';
import '../widgets/async_view.dart';
import '../widgets/product_grid.dart';

/// Search screen. The API has no search parameter, so products are loaded and filtered by name
class SearchScreen extends ConsumerStatefulWidget {
  final String initialQuery;

  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery);
  late String _query = widget.initialQuery;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const all = ProductQuery(count: 100);
    final products = ref.watch(productsProvider(all));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: widget.initialQuery.isEmpty,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Search product',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
      body: AsyncView(
        value: products,
        onRetry: () => ref.invalidate(productsProvider(all)),
        builder: (list) {
          final q = _query.trim().toLowerCase();
          final result = q.isEmpty
              ? list
              : list.where((p) => p.title.toLowerCase().contains(q)).toList();
          return result.isEmpty
              ? const Center(child: Text('Nothing found'))
              : ProductGrid(products: result);
        },
      ),
    );
  }
}
