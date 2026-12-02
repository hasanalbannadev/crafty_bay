import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_providers.dart';
import '../providers/product_providers.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/async_view.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/option_selectors.dart';
import '../widgets/primary_button.dart';
import '../widgets/product_gallery.dart';
import '../widgets/qty_stepper.dart';
import '../widgets/wishlist_button.dart';
import 'reviews_screen.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productDetailProvider(productId));

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details'), leading: const BackButton()),
      bottomNavigationBar: const AppBottomNav(current: 2, detail: true),
      body: AsyncView<ProductEntity>(
        value: product,
        onRetry: () => ref.invalidate(productDetailProvider(productId)),
        builder: (p) => _DetailsBody(product: p),
      ),
    );
  }
}

class _DetailsBody extends ConsumerStatefulWidget {
  final ProductEntity product;

  const _DetailsBody({required this.product});

  @override
  ConsumerState<_DetailsBody> createState() => _DetailsBodyState();
}

class _DetailsBodyState extends ConsumerState<_DetailsBody> {
  int _qty = 1;
  late String _color = widget.product.colors.firstOrNull ?? '';
  late String _size = widget.product.sizes.firstOrNull ?? '';

  Future<void> _addToCart() async {
    await ref.read(cartProvider.notifier).add(widget.product.id,
        quantity: _qty, color: _color, size: _size);
    if (mounted) showMessage(context, 'Cart এ যোগ হয়েছে');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final reviews = ref.watch(reviewsProvider(p.id)).valueOrNull;
    final rating = (reviews != null && reviews.isNotEmpty)
        ? reviews.fold<double>(0, (sum, r) => sum + r.rating) / reviews.length
        : p.rating;
    final brand = p.brandId.isEmpty ? null : ref.watch(brandProvider(p.brandId)).valueOrNull;

    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

    return Column(children: [
      Expanded(
        child: ListView(children: [
          ProductGallery(photos: p.photos),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Text(p.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                QtyStepper(qty: _qty, onChanged: (v) => setState(() => _qty = v)),
              ]),
              if (brand != null && brand.title.isNotEmpty)
                Text(brand.title,
                    style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.star, size: 16, color: AppColors.star),
                const SizedBox(width: 4),
                Text(rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => pushPage(context, ReviewsScreen(productId: p.id)),
                  child: const Text('Reviews',
                      style: TextStyle(fontSize: 12, color: AppColors.primary)),
                ),
                const SizedBox(width: 12),
                WishlistButton(productId: p.id, size: 20),
              ]),
              if (p.colors.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Color', style: label),
                const SizedBox(height: 8),
                ColorSelector(
                  colors: p.colors,
                  selected: _color,
                  onChanged: (v) => setState(() => _color = v),
                ),
              ],
              if (p.sizes.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Size', style: label),
                const SizedBox(height: 8),
                SizeSelector(
                  sizes: p.sizes,
                  selected: _size,
                  onChanged: (v) => setState(() => _size = v),
                ),
              ],
              const SizedBox(height: 16),
              const Text('Description', style: label),
              const SizedBox(height: 6),
              Text(p.description, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
            ]),
          ),
        ]),
      ),
      BottomActionBar(
        left: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Price', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
          Text(
            money(p.currentPrice * _qty),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ]),
        right: SizedBox(
          width: 130,
          child: PrimaryButton(label: 'Add To Cart', onPressed: _addToCart),
        ),
      ),
    ]);
  }
}
