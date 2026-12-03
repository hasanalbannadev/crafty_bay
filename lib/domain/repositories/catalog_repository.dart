import '../entities/brand_entity.dart';
import '../entities/category_entity.dart';
import '../entities/slide_entity.dart';

/// Brands, categories and slides (public read APIs)
abstract class CatalogRepository {
  Future<List<BrandEntity>> getBrands({int page = 1, int count = 20});
  Future<BrandEntity> getBrand(String id);
  Future<List<CategoryEntity>> getCategories({int page = 1, int count = 50});
  Future<CategoryEntity> getCategory(String id);
  Future<List<SlideEntity>> getSlides();
}
