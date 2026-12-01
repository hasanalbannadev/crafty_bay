import '../../core/utils/json_utils.dart';
import '../../domain/entities/review_entity.dart';

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.productId,
    required super.userId,
    required super.userName,
    required super.comment,
    required super.rating,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> j) {
    final user = j['user'];
    var name = 'User';
    if (user is Map) {
      final full = '${str(user['first_name'])} ${str(user['last_name'])}'.trim();
      if (full.isNotEmpty) name = full;
    }
    return ReviewModel(
      id: idOf(j) ?? '',
      productId: idOf(j['product']) ?? '',
      userId: idOf(user) ?? '',
      userName: name,
      comment: str(j['comment']),
      rating: toDouble(j['rating']),
    );
  }
}
