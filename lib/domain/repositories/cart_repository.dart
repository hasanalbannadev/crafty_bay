import '../entities/cart_item_entity.dart';

abstract class CartRepository {
  Future<List<CartItemEntity>> getCart();
  Future<void> addToCart(String productId,
      {int quantity = 1, String? color, String? size});
  Future<void> updateCartItem(String cartItemId, int quantity);
  Future<void> deleteCartItem(String cartItemId);
}
