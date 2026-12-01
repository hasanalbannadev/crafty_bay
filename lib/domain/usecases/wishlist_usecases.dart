import '../entities/wishlist_item_entity.dart';
import '../repositories/wishlist_repository.dart';

class GetWishlistUseCase {
  final WishlistRepository _repo;
  const GetWishlistUseCase(this._repo);
  Future<List<WishlistItemEntity>> call() => _repo.getWishlist();
}

class AddToWishlistUseCase {
  final WishlistRepository _repo;
  const AddToWishlistUseCase(this._repo);
  Future<void> call(String productId) => _repo.addToWishlist(productId);
}

class DeleteWishlistItemUseCase {
  final WishlistRepository _repo;
  const DeleteWishlistItemUseCase(this._repo);
  Future<void> call(String itemId) => _repo.deleteWishlistItem(itemId);
}
