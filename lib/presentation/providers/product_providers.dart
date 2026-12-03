import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/usecases/product_usecases.dart';
import '../../domain/usecases/review_usecases.dart';
import 'repository_providers.dart';

/// Filter for the product list. It has ==/hashCode because it is used as a family provider key
class ProductQuery {
  final String? category, brand, tag;
  final int page, count;

  const ProductQuery({
    this.category,
    this.brand,
    this.tag,
    this.page = 1,
    this.count = 20,
  });

  @override
  bool operator ==(Object other) =>
      other is ProductQuery &&
      other.category == category &&
      other.brand == brand &&
      other.tag == tag &&
      other.page == page &&
      other.count == count;

  @override
  int get hashCode => Object.hash(category, brand, tag, page, count);
}

final productsProvider =
    FutureProvider.family<List<ProductEntity>, ProductQuery>((ref, q) {
  return GetProductsUseCase(ref.watch(productRepositoryProvider))(
    page: q.page,
    count: q.count,
    brand: q.brand,
    category: q.category,
    tag: q.tag,
  );
});

/// Popular / Special / New sections on Home.
/// Looks products up by tag and shows all products when none has that tag.
final homeProductsProvider =
    FutureProvider.family<List<ProductEntity>, String>((ref, tag) async {
  final tagged = await ref.watch(
    productsProvider(ProductQuery(tag: tag, count: 10)).future,
  );
  if (tagged.isNotEmpty) return tagged;
  return ref.watch(productsProvider(const ProductQuery(count: 10)).future);
});

/// For the product details page (read-product-by-id)
final productDetailProvider = FutureProvider.family<ProductEntity, String>(
  (ref, id) => GetProductByIdUseCase(ref.watch(productRepositoryProvider))(id),
);

final reviewsProvider = FutureProvider.family<List<ReviewEntity>, String>(
  (ref, productId) =>
      GetReviewsUseCase(ref.watch(reviewRepositoryProvider))(productId),
);
