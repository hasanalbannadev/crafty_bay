class ReviewEntity {
  final String id, productId, userId, userName, comment;
  final double rating;

  const ReviewEntity({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    required this.comment,
    required this.rating,
  });
}
