import '../entities/cart_item_entity.dart';
import '../repositories/cart_repository.dart';

class GetCartUseCase {
  final CartRepository _repo;
  const GetCartUseCase(this._repo);
  Future<List<CartItemEntity>> call() => _repo.getCart();
}

class AddToCartUseCase {
  final CartRepository _repo;
  const AddToCartUseCase(this._repo);
  Future<void> call(String productId,
          {int quantity = 1, String? color, String? size}) =>
      _repo.addToCart(productId, quantity: quantity, color: color, size: size);
}

class UpdateCartItemUseCase {
  final CartRepository _repo;
  const UpdateCartItemUseCase(this._repo);
  Future<void> call(String cartItemId, int quantity) =>
      _repo.updateCartItem(cartItemId, quantity);
}

class DeleteCartItemUseCase {
  final CartRepository _repo;
  const DeleteCartItemUseCase(this._repo);
  Future<void> call(String cartItemId) => _repo.deleteCartItem(cartItemId);
}
