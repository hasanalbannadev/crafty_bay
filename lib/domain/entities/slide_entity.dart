/// Home এর banner slide। product / brand / category যেকোনো একটার সাথে যুক্ত থাকতে পারে
class SlideEntity {
  final String id, photoUrl, description;
  final String? productId, brandId, categoryId;

  const SlideEntity({
    required this.id,
    required this.photoUrl,
    required this.description,
    this.productId,
    this.brandId,
    this.categoryId,
  });
}
