import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/domain/entities/product_entity.dart';
import 'package:crafty_bay/domain/entities/review_entity.dart';
import 'package:crafty_bay/domain/repositories/product_repository.dart';
import 'package:crafty_bay/domain/repositories/review_repository.dart';

import 'fixtures.dart';

class FakeProductRepository implements ProductRepository {
  List<ProductEntity> items = [product(id: 'p1'), product(id: 'p2')];
  Map<String, String?> lastFilters = {};

  @override
  Future<List<ProductEntity>> getProducts({
    int page = 1,
    int count = 20,
    String? brand,
    String? category,
    String? tag,
  }) async {
    lastFilters = {'brand': brand, 'category': category, 'tag': tag};
    return items
        .where((p) =>
            (tag == null || p.tags.contains(tag)) &&
            (category == null || p.categoryIds.contains(category)))
        .toList();
  }

  @override
  Future<ProductEntity> getProductById(String id) async =>
      items.firstWhere((p) => p.id == id,
          orElse: () => throw const ApiException('Product not found', 404));

  @override
  Future<ProductEntity> getProductBySlug(String slug) async =>
      items.firstWhere((p) => p.slug == slug);
}

class FakeReviewRepository implements ReviewRepository {
  final List<ReviewEntity> items = [
    review('r1', 'u1', 'Great shoe', 4),
    review('r2', 'u2', 'Okay', 3),
  ];
  final List<String> created = []; // "productId|comment"
  final List<String> updated = [];
  final List<String> deleted = [];

  @override
  Future<List<ReviewEntity>> getReviews(String productId,
          {int page = 1, int count = 50}) async =>
      List.of(items);

  @override
  Future<void> createReview(String productId, String comment,
      {int? rating}) async {
    created.add('$productId|$comment');
  }

  @override
  Future<void> updateReview(String reviewId, String comment,
      {int? rating}) async {
    updated.add('$reviewId|$comment');
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    deleted.add(reviewId);
    items.removeWhere((r) => r.id == reviewId);
  }
}
