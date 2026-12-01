import '../../core/utils/json_utils.dart';
import '../../domain/entities/slide_entity.dart';

class SlideModel extends SlideEntity {
  const SlideModel({
    required super.id,
    required super.photoUrl,
    required super.description,
    super.productId,
    super.brandId,
    super.categoryId,
  });

  factory SlideModel.fromJson(Map<String, dynamic> j) => SlideModel(
        id: idOf(j) ?? '',
        photoUrl: str(j['photo_url']),
        description: str(j['description']),
        productId: idOf(j['product']),
        brandId: idOf(j['brand']),
        categoryId: idOf(j['category']),
      );
}
