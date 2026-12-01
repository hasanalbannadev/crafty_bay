import '../entities/wishlist_item_entity.dart';

abstract class WishlistRepository {
  Future<List<WishlistItemEntity>> getWishlist();
  Future<void> addToWishlist(String productId);
  Future<void> deleteWishlistItem(String wishlistItemId);
}
