import '../entities/brand_entity.dart';
import '../entities/category_entity.dart';
import '../entities/slide_entity.dart';
import '../repositories/catalog_repository.dart';

class GetSlidesUseCase {
  final CatalogRepository _repo;
  const GetSlidesUseCase(this._repo);
  Future<List<SlideEntity>> call() => _repo.getSlides();
}

class GetCategoriesUseCase {
  final CatalogRepository _repo;
  const GetCategoriesUseCase(this._repo);
  Future<List<CategoryEntity>> call() => _repo.getCategories();
}

class GetCategoryUseCase {
  final CatalogRepository _repo;
  const GetCategoryUseCase(this._repo);
  Future<CategoryEntity> call(String id) => _repo.getCategory(id);
}

class GetBrandsUseCase {
  final CatalogRepository _repo;
  const GetBrandsUseCase(this._repo);
  Future<List<BrandEntity>> call() => _repo.getBrands();
}

class GetBrandUseCase {
  final CatalogRepository _repo;
  const GetBrandUseCase(this._repo);
  Future<BrandEntity> call(String id) => _repo.getBrand(id);
}
