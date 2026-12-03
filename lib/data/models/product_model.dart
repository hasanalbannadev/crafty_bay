import '../../core/utils/json_utils.dart';
import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.title,
    required super.slug,
    required super.description,
    required super.brandId,
    required super.categoryIds,
    required super.photos,
    required super.colors,
    required super.sizes,
    required super.tags,
    required super.currentPrice,
    required super.regularPrice,
    required super.rating,
    required super.quantity,
  });

  static List<String> _photos(Map<String, dynamic> j) {
    final list = imageList(j['photos'] ?? j['images'] ?? j['gallery']);
    if (list.isNotEmpty) return list;
    return imageList(j['thumbnail'] ?? j['photo'] ?? j['image']);
  }

  /// `raw` is a Map, or just an id String when the server did not populate it
  factory ProductModel.fromJson(dynamic raw) {
    final j = raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{'_id': raw};
    final current = toDouble(j['current_price']);
    final cats = j['categories'];

    return ProductModel(
      id: idOf(j) ?? '',
      title: str(j['title']),
      slug: str(j['slug']),
      description: str(j['description']),
      brandId: idOf(j['brand']) ?? '',
      categoryIds: cats is List
          ? cats.map((e) => idOf(e) ?? '').toList()
          : <String>[],
      photos: _photos(j),
      colors: toStringList(j['colors']),
      sizes: toStringList(j['sizes']),
      tags: toStringList(j['tags']),
      currentPrice: current,
      regularPrice:
          j['regular_price'] == null ? current : toDouble(j['regular_price']),
      rating: toDouble(j['rating'] ?? j['avg_rating']),
      quantity: toInt(j['quantity']),
    );
  }
}
