import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/guest_cart_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/local_cart_datasource.dart';

class GuestCartRepositoryImpl implements GuestCartRepository {
  static int _counter = 0;
  final LocalCartDataSource _local;
  final ProductRepository _products;
  const GuestCartRepositoryImpl(this._local, this._products);

  @override
  Future<List<CartItemEntity>> getCart() async {
    final items = <CartItemEntity>[];
    for (final l in _local.read()) {
      try {
        final p = await _products.getProductById(l.productId);
        items.add(CartItemEntity(
            id: l.id, product: p, quantity: l.quantity, color: l.color, size: l.size));
      } catch (_) {
        // The product no longer exists or could not be loaded: skip the line
      }
    }
    return items;
  }

  @override
  Future<void> addToCart(String productId,
      {int quantity = 1, String? color, String? size}) async {
    final lines = _local.read();
    final c = color ?? '', s = size ?? '';
    final i = lines.indexWhere(
        (l) => l.productId == productId && l.color == c && l.size == s);
    if (i >= 0) {
      lines[i] = lines[i].withQuantity(lines[i].quantity + quantity);
    } else {
      lines.add(LocalCartLine(
        // The counter keeps ids unique even when the clock is coarse (Windows)
        id: 'g${DateTime.now().microsecondsSinceEpoch}_${_counter++}',
        productId: productId,
        quantity: quantity,
        color: c,
        size: s,
      ));
    }
    await _local.write(lines);
  }

  @override
  Future<void> updateCartItem(String cartItemId, int quantity) async {
    final lines = _local
        .read()
        .map((l) => l.id == cartItemId ? l.withQuantity(quantity) : l)
        .toList();
    await _local.write(lines);
  }

  @override
  Future<void> deleteCartItem(String cartItemId) async {
    await _local.write(_local.read().where((l) => l.id != cartItemId).toList());
  }

  @override
  Future<void> clear() => _local.clear();
}
