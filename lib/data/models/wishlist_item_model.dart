import '../../core/utils/json_utils.dart';
import '../../domain/entities/wishlist_item_entity.dart';
import 'product_model.dart';

class WishlistItemModel extends WishlistItemEntity {
  const WishlistItemModel({required super.id, required super.product});

  factory WishlistItemModel.fromJson(Map<String, dynamic> j) =>
      WishlistItemModel(
        id: idOf(j) ?? '',
        product: ProductModel.fromJson(j['product']),
      );
}
