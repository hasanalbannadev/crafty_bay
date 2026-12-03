import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/cart_item_model.dart';
import 'product_remote_datasource.dart';

class CartRemoteDataSource {
  final ApiClient _api;
  final ProductRemoteDataSource _products;
  const CartRemoteDataSource(this._api, this._products);

  Future<List<CartItemModel>> getCart() async {
    final body = await _api.get(ApiConstants.cart);
    final items = asList(body).map(CartItemModel.fromJson).toList();
    // The server may send only a product id; load the full product then.
    return Future.wait(items.map((i) async => i.product.title.isNotEmpty
        ? i
        : CartItemModel(
            id: i.id,
            product: await _products.getById(i.product.id),
            quantity: i.quantity,
            color: i.color,
            size: i.size,
          )));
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
