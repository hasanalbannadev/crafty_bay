/// A Home banner slide. It can link to a product, a brand or a category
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
