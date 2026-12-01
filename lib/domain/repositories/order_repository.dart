import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<List<OrderEntity>> getOrders();
  Future<OrderEntity> getOrder(String id);

  /// Order তৈরি করে। `ssl` payment হলে payment page এর URL ফেরত দেয়, `cod` হলে null
  Future<String?> createOrder({
    required String paymentMethod,
    required ShippingAddress shipping,
    required String redirectUrl,
  });

  Future<void> cancelOrder(String id);
}
