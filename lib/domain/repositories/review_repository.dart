import '../entities/review_entity.dart';

abstract class ReviewRepository {
  Future<List<ReviewEntity>> getReviews(String productId,
      {int page = 1, int count = 50});
  Future<void> createReview(String productId, String comment, {int? rating});
  Future<void> updateReview(String reviewId, String comment, {int? rating});
  Future<void> deleteReview(String reviewId);
}
