import '../../domain/entities/brand_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/slide_entity.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_datasource.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource _remote;
  const CatalogRepositoryImpl(this._remote);

  @override
  Future<List<BrandEntity>> getBrands({int page = 1, int count = 20}) =>
      _remote.getBrands(page, count);

  @override
  Future<BrandEntity> getBrand(String id) => _remote.getBrand(id);

  @override
  Future<List<CategoryEntity>> getCategories({int page = 1, int count = 50}) =>
      _remote.getCategories(page, count);

  @override
  Future<CategoryEntity> getCategory(String id) => _remote.getCategory(id);

  @override
  Future<List<SlideEntity>> getSlides() => _remote.getSlides();
}
