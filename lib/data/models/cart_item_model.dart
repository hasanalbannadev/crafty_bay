import '../../core/utils/json_utils.dart';
import '../../domain/entities/cart_item_entity.dart';
import 'product_model.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.id,
    required super.product,
    required super.quantity,
    required super.color,
    required super.size,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> j) {
    final qty = toInt(j['quantity']);
    return CartItemModel(
      id: idOf(j) ?? '',
      product: ProductModel.fromJson(j['product']),
      quantity: qty < 1 ? 1 : qty,
      color: str(j['color']),
      size: str(j['size']),
    );
  }
}
