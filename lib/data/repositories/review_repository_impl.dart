import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource _remote;
  const ReviewRepositoryImpl(this._remote);

  @override
  Future<List<ReviewEntity>> getReviews(String productId,
          {int page = 1, int count = 50}) =>
      _remote.getReviews(productId, page, count);

  @override
  Future<void> createReview(String productId, String comment, {int? rating}) =>
      _remote.create(productId, comment, rating);

  @override
  Future<void> updateReview(String reviewId, String comment, {int? rating}) =>
      _remote.update(reviewId, comment, rating);

  @override
  Future<void> deleteReview(String reviewId) => _remote.delete(reviewId);
}
