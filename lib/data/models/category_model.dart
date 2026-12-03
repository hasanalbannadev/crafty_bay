import '../../core/utils/json_utils.dart';
import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.title,
    required super.slug,
    required super.description,
    required super.icon,
    super.parentId,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id: idOf(j) ?? '',
        title: str(j['title']),
        slug: str(j['slug']),
        description: str(j['description']),
        icon: firstImage(j, ['icon', 'image', 'photo', 'photo_url', 'thumbnail']),
        parentId: idOf(j['parent']),
      );
}
