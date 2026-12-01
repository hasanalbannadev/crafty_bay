import '../../domain/entities/wishlist_item_entity.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/wishlist_remote_datasource.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  final WishlistRemoteDataSource _remote;
  const WishlistRepositoryImpl(this._remote);

  @override
  Future<List<WishlistItemEntity>> getWishlist() => _remote.getWishlist();

  @override
  Future<void> addToWishlist(String productId) => _remote.add(productId);

  @override
  Future<void> deleteWishlistItem(String wishlistItemId) =>
      _remote.delete(wishlistItemId);
}
