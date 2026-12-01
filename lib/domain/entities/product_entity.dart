class ProductEntity {
  final String id, title, slug, description, brandId;
  final List<String> categoryIds, photos, colors, sizes, tags;
  final double currentPrice, regularPrice, rating;
  final int quantity;

  const ProductEntity({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.brandId,
    required this.categoryIds,
    required this.photos,
    required this.colors,
    required this.sizes,
    required this.tags,
    required this.currentPrice,
    required this.regularPrice,
    required this.rating,
    required this.quantity,
  });

  /// প্রথম photo (card এ দেখানোর জন্য)
  String get image => photos.isNotEmpty ? photos.first : '';
}
