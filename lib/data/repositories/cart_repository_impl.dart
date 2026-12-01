import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource _remote;
  const CartRepositoryImpl(this._remote);

  @override
  Future<List<CartItemEntity>> getCart() => _remote.getCart();

  @override
  Future<void> addToCart(String productId,
          {int quantity = 1, String? color, String? size}) =>
      _remote.add(productId, quantity: quantity, color: color, size: size);

  @override
  Future<void> updateCartItem(String cartItemId, int quantity) =>
      _remote.update(cartItemId, quantity);

  @override
  Future<void> deleteCartItem(String cartItemId) => _remote.delete(cartItemId);
}
