import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class GetProductsUseCase {
  final ProductRepository _repo;
  const GetProductsUseCase(this._repo);
  Future<List<ProductEntity>> call({
    int page = 1,
    int count = 20,
    String? brand,
    String? category,
    String? tag,
  }) =>
      _repo.getProducts(
        page: page,
        count: count,
        brand: brand,
        category: category,
        tag: tag,
      );
}

class GetProductByIdUseCase {
  final ProductRepository _repo;
  const GetProductByIdUseCase(this._repo);
  Future<ProductEntity> call(String id) => _repo.getProductById(id);
}

class GetProductBySlugUseCase {
  final ProductRepository _repo;
  const GetProductBySlugUseCase(this._repo);
  Future<ProductEntity> call(String slug) => _repo.getProductBySlug(slug);
}
