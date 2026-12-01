import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/brand_model.dart';
import '../models/category_model.dart';
import '../models/slide_model.dart';

class CatalogRemoteDataSource {
  final ApiClient _api;
  const CatalogRemoteDataSource(this._api);

  Future<List<BrandModel>> getBrands(int page, int count) async {
    final body = await _api
        .get(ApiConstants.brands, query: {'page': page, 'count': count});
    return asList(body).map(BrandModel.fromJson).toList();
  }

  Future<BrandModel> getBrand(String id) async {
    final body = await _api.get('${ApiConstants.brands}/$id');
    return BrandModel.fromJson(asMap(body, ['brand']));
  }

  Future<List<CategoryModel>> getCategories(int page, int count) async {
    final body = await _api
        .get(ApiConstants.categories, query: {'page': page, 'count': count});
    return asList(body).map(CategoryModel.fromJson).toList();
  }

  Future<CategoryModel> getCategory(String id) async {
    final body = await _api.get('${ApiConstants.categories}/$id');
    return CategoryModel.fromJson(asMap(body, ['category']));
  }

  Future<List<SlideModel>> getSlides() async {
    final body = await _api.get(ApiConstants.slides);
    return asList(body).map(SlideModel.fromJson).toList();
  }
}
