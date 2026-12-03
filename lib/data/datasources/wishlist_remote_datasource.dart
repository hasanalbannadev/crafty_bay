import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/wishlist_item_model.dart';
import 'product_remote_datasource.dart';

class WishlistRemoteDataSource {
  final ApiClient _api;
  final ProductRemoteDataSource _products;
  const WishlistRemoteDataSource(this._api, this._products);

  Future<List<WishlistItemModel>> getWishlist() async {
    final body = await _api.get(ApiConstants.wishlist);
    final items = asList(body).map(WishlistItemModel.fromJson).toList();
    // The server may send only a product id; load the full product then.
    return Future.wait(items.map((i) async => i.product.title.isNotEmpty
        ? i
        : WishlistItemModel(
            id: i.id, product: await _products.getById(i.product.id))));
  }

  Future<void> add(String productId) async {
    await _api.post(ApiConstants.wishlist, data: {'product': productId});
  }

  Future<void> delete(String id) async {
    await _api.delete('${ApiConstants.wishlist}/$id');
  }
}
