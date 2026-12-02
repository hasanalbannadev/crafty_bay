import '../entities/review_entity.dart';
import '../repositories/review_repository.dart';

class GetReviewsUseCase {
  final ReviewRepository _repo;
  const GetReviewsUseCase(this._repo);
  Future<List<ReviewEntity>> call(String productId) =>
      _repo.getReviews(productId);
}

class CreateReviewUseCase {
  final ReviewRepository _repo;
  const CreateReviewUseCase(this._repo);
  Future<void> call(String productId, String comment, {int? rating}) =>
      _repo.createReview(productId, comment, rating: rating);
}

class UpdateReviewUseCase {
  final ReviewRepository _repo;
  const UpdateReviewUseCase(this._repo);
  Future<void> call(String reviewId, String comment, {int? rating}) =>
      _repo.updateReview(reviewId, comment, rating: rating);
}

class DeleteReviewUseCase {
  final ReviewRepository _repo;
  const DeleteReviewUseCase(this._repo);
  Future<void> call(String reviewId) => _repo.deleteReview(reviewId);
}
