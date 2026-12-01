import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts({
    int page = 1,
    int count = 20,
    String? brand,
    String? category,
    String? tag,
  });
  Future<ProductEntity> getProductById(String id);
  Future<ProductEntity> getProductBySlug(String slug);
}
