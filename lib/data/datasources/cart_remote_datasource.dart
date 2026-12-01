import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/cart_item_model.dart';

class CartRemoteDataSource {
  final ApiClient _api;
  const CartRemoteDataSource(this._api);

  Future<List<CartItemModel>> getCart() async {
    final body = await _api.get(ApiConstants.cart);
    return asList(body).map(CartItemModel.fromJson).toList();
  }

  Future<void> add(String productId,
      {required int quantity, String? color, String? size}) async {
    final data = <String, dynamic>{'product': productId, 'quantity': quantity};
    if (color != null && color.isNotEmpty) data['color'] = color;
    if (size != null && size.isNotEmpty) data['size'] = size;
    await _api.post(ApiConstants.cart, data: data);
  }

  Future<void> update(String id, int quantity) async {
    await _api.patch('${ApiConstants.cart}/$id', data: {'quantity': quantity});
  }

  Future<void> delete(String id) async {
    await _api.delete('${ApiConstants.cart}/$id');
  }
}
