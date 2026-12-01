import 'product_entity.dart';

class CartItemEntity {
  final String id, color, size;
  final ProductEntity product;
  final int quantity;

  const CartItemEntity({
    required this.id,
    required this.product,
    required this.quantity,
    required this.color,
    required this.size,
  });

  double get total => product.currentPrice * quantity;
}
