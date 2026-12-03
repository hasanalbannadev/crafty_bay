import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<List<OrderEntity>> getOrders();
  Future<OrderEntity> getOrder(String id);

  /// Creates an order. Returns the payment page URL for `ssl` and null for `cod`
  Future<String?> createOrder({
    required String paymentMethod,
    required ShippingAddress shipping,
    required String redirectUrl,
  });

  Future<void> cancelOrder(String id);
}
