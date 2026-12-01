import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remote;
  const ProductRepositoryImpl(this._remote);

  @override
  Future<List<ProductEntity>> getProducts({
    int page = 1,
    int count = 20,
    String? brand,
    String? category,
    String? tag,
  }) =>
      _remote.getProducts(
        page: page,
        count: count,
        brand: brand,
        category: category,
        tag: tag,
      );

  @override
  Future<ProductEntity> getProductById(String id) => _remote.getById(id);

  @override
  Future<ProductEntity> getProductBySlug(String slug) => _remote.getBySlug(slug);
}
