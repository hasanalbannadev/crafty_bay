import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';

/// Admin এর create / update / delete call গুলো
class AdminRemoteDataSource {
  final ApiClient _api;
  const AdminRemoteDataSource(this._api);

  Future<void> _post(String path, Map<String, dynamic> d) async =>
      _api.post(path, data: d);
  Future<void> _patch(String path, Map<String, dynamic> d) async =>
      _api.patch(path, data: d);
  Future<void> _delete(String path) async => _api.delete(path);

  // Brand
  Future<void> createBrand(Map<String, dynamic> d) => _post(ApiConstants.brand, d);
  Future<void> updateBrand(String id, Map<String, dynamic> d) =>
      _patch('${ApiConstants.brands}/$id', d);
  Future<void> deleteBrand(String id) => _delete('${ApiConstants.brands}/$id');

  // Category
  Future<void> createCategory(Map<String, dynamic> d) =>
      _post(ApiConstants.category, d);
  Future<void> updateCategory(String id, Map<String, dynamic> d) =>
      _patch('${ApiConstants.categories}/$id', d);
  Future<void> deleteCategory(String id) =>
      _delete('${ApiConstants.categories}/$id');

  // Product
  Future<void> createProduct(Map<String, dynamic> d) =>
      _post(ApiConstants.product, d);
  Future<void> updateProduct(String id, Map<String, dynamic> d) =>
      _patch('${ApiConstants.products}/$id', d);
  Future<void> deleteProduct(String id) =>
      _delete('${ApiConstants.products}/$id');

  // Slide
  Future<void> createSlide(Map<String, dynamic> d) => _post(ApiConstants.slide, d);
  Future<void> deleteSlide(String id) => _delete('${ApiConstants.slides}/$id');

  // Order
  Future<void> confirmTransaction({
    required String status,
    required String tranId,
    required num amount,
  }) =>
      _post(ApiConstants.orderTransaction, {
        'status': status,
        'tran_id': tranId,
        'amount': amount % 1 == 0 ? amount.toInt().toString() : '$amount',
      });

  Future<void> updateOrder(String id, Map<String, dynamic> d) =>
      _patch('${ApiConstants.orders}/$id', d);
  Future<void> deleteOrder(String id) => _delete('${ApiConstants.orders}/$id');
}
