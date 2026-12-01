import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/usecases/product_usecases.dart';
import '../../domain/usecases/review_usecases.dart';
import 'repository_providers.dart';

/// Product list এর filter। family provider এ key হিসেবে লাগে বলে ==/hashCode আছে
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

/// Home এর Popular / Special / New section।
/// tag দিয়ে খোঁজে, কোনো product এ ঐ tag না থাকলে সব product দেখায়।
final homeProductsProvider =
    FutureProvider.family<List<ProductEntity>, String>((ref, tag) async {
  final tagged = await ref.watch(
    productsProvider(ProductQuery(tag: tag, count: 10)).future,
  );
  if (tagged.isNotEmpty) return tagged;
  return ref.watch(productsProvider(const ProductQuery(count: 10)).future);
});

/// Product details page এর জন্য (read-product-by-id)
final productDetailProvider = FutureProvider.family<ProductEntity, String>(
  (ref, id) => GetProductByIdUseCase(ref.watch(productRepositoryProvider))(id),
);

final reviewsProvider = FutureProvider.family<List<ReviewEntity>, String>(
  (ref, productId) =>
      GetReviewsUseCase(ref.watch(reviewRepositoryProvider))(productId),
);
