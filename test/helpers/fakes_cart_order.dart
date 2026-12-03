import 'package:crafty_bay/data/models/wishlist_item_model.dart';
import 'package:crafty_bay/domain/entities/cart_item_entity.dart';
import 'package:crafty_bay/domain/entities/order_entity.dart';
import 'package:crafty_bay/domain/entities/wishlist_item_entity.dart';
import 'package:crafty_bay/domain/repositories/cart_repository.dart';
import 'package:crafty_bay/domain/repositories/guest_cart_repository.dart';
import 'package:crafty_bay/domain/repositories/order_repository.dart';
import 'package:crafty_bay/domain/repositories/wishlist_repository.dart';

import 'fixtures.dart';

class FakeCartRepository implements CartRepository {
  final List<CartItemEntity> items = [];
  int _n = 0;

  @override
  Future<List<CartItemEntity>> getCart() async => List.of(items);

  @override
  Future<void> addToCart(String productId,
      {int quantity = 1, String? color, String? size}) async {
    items.add(CartItemEntity(
      id: 'ci${_n++}',
      product: product(id: productId),
      quantity: quantity,
      color: color ?? '',
      size: size ?? '',
    ));
  }

  @override
  Future<void> updateCartItem(String cartItemId, int quantity) async {
    final i = items.indexWhere((e) => e.id == cartItemId);
    final old = items[i];
    items[i] = CartItemEntity(
      id: old.id,
      product: old.product,
      quantity: quantity,
      color: old.color,
      size: old.size,
    );
  }

  @override
  Future<void> deleteCartItem(String cartItemId) async {
    items.removeWhere((e) => e.id == cartItemId);
  }
}

/// Cart of a signed out user (on the phone), kept apart from the server cart
class FakeGuestCartRepository extends FakeCartRepository
    implements GuestCartRepository {
  int clears = 0;

  @override
  Future<void> clear() async {
    clears++;
    items.clear();
  }
}

class FakeWishlistRepository implements WishlistRepository {
  final List<WishlistItemEntity> items = [];
  int _n = 0;

  @override
  Future<List<WishlistItemEntity>> getWishlist() async => List.of(items);

  @override
  Future<void> addToWishlist(String productId) async {
    items.add(WishlistItemModel(id: 'w${_n++}', product: product(id: productId)));
  }

  @override
  Future<void> deleteWishlistItem(String wishlistItemId) async {
    items.removeWhere((e) => e.id == wishlistItemId);
  }
}

class FakeOrderRepository implements OrderRepository {
  List<OrderEntity> orders = [];
  String? paymentUrl;
  final List<String> created = []; // "method|city|postalCode"
  final List<String> cancelled = [];

  @override
  Future<List<OrderEntity>> getOrders() async => List.of(orders);

  @override
  Future<OrderEntity> getOrder(String id) async =>
      orders.firstWhere((o) => o.id == id);

  @override
  Future<String?> createOrder({
    required String paymentMethod,
    required ShippingAddress shipping,
    required String redirectUrl,
  }) async {
    created.add('$paymentMethod|${shipping.city}|${shipping.postalCode}');
    return paymentMethod == 'ssl' ? paymentUrl : null;
  }

  @override
  Future<void> cancelOrder(String id) async {
    cancelled.add(id);
    orders = orders
        .map((o) => o.id == id ? _withStatus(o, 'canceled') : o)
        .toList();
  }

  OrderEntity _withStatus(OrderEntity o, String status) => OrderEntity(
        id: o.id,
        status: status,
        paymentMethod: o.paymentMethod,
        createdAt: o.createdAt,
        totalAmount: o.totalAmount,
        itemLines: o.itemLines,
        shipping: o.shipping,
        transactionId: o.transactionId,
      );
}
