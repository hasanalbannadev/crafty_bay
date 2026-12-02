import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/review_model.dart';

class ReviewRemoteDataSource {
  final ApiClient _api;
  const ReviewRemoteDataSource(this._api);

  Future<List<ReviewModel>> getReviews(String productId, int page, int count) async {
    final body = await _api.get(ApiConstants.reviews,
        query: {'product': productId, 'page': page, 'count': count});
    return asList(body).map(ReviewModel.fromJson).toList();
  }

  Future<void> create(String productId, String comment, int? rating) async {
    await _api.post(ApiConstants.review, data: {
      'product': productId,
      'comment': comment,
      if (rating != null) 'rating': rating,
    });
  }

  Future<void> update(String id, String comment, int? rating) async {
    await _api.patch('${ApiConstants.reviews}/$id', data: {
      'comment': comment,
      if (rating != null) 'rating': rating,
    });
  }

  Future<void> delete(String id) async {
    await _api.delete('${ApiConstants.reviews}/$id');
  }
}
