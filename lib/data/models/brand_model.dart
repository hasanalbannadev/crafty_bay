import '../../core/utils/json_utils.dart';
import '../../domain/entities/brand_entity.dart';

class BrandModel extends BrandEntity {
  const BrandModel({
    required super.id,
    required super.title,
    required super.slug,
    required super.description,
    required super.icon,
  });

  factory BrandModel.fromJson(Map<String, dynamic> j) => BrandModel(
        id: idOf(j) ?? '',
        title: str(j['title']),
        slug: str(j['slug']),
        description: str(j['description']),
        icon: firstImage(j, ['icon', 'image', 'logo', 'photo', 'photo_url']),
      );
}
