import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  final ApiClient _api;
  const ProductRemoteDataSource(this._api);

  Future<List<ProductModel>> getProducts({
    required int page,
    required int count,
    String? brand,
    String? category,
    String? tag,
  }) async {
    final body = await _api.get(ApiConstants.products, query: {
      'page': page,
      'count': count,
      'brand': brand,
      'category': category,
      'tag': tag,
    });
    return asList(body).map(ProductModel.fromJson).toList();
  }

  Future<ProductModel> getById(String id) async {
    final body = await _api.get('${ApiConstants.products}/id/$id');
    return ProductModel.fromJson(asMap(body, ['product']));
  }

  Future<ProductModel> getBySlug(String slug) async {
    final body = await _api.get('${ApiConstants.products}/$slug');
    return ProductModel.fromJson(asMap(body, ['product']));
  }
}
