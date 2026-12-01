import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/wishlist_item_model.dart';

class WishlistRemoteDataSource {
  final ApiClient _api;
  const WishlistRemoteDataSource(this._api);

  Future<List<WishlistItemModel>> getWishlist() async {
    final body = await _api.get(ApiConstants.wishlist);
    return asList(body).map(WishlistItemModel.fromJson).toList();
  }

  Future<void> add(String productId) async {
    await _api.post(ApiConstants.wishlist, data: {'product': productId});
  }

  Future<void> delete(String id) async {
    await _api.delete('${ApiConstants.wishlist}/$id');
  }
}
