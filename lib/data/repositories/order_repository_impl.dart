import '../../core/utils/json_utils.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource _remote;
  const OrderRepositoryImpl(this._remote);

  @override
  Future<List<OrderEntity>> getOrders() => _remote.getOrders();

  @override
  Future<OrderEntity> getOrder(String id) => _remote.getOrder(id);

  @override
  Future<String?> createOrder({
    required String paymentMethod,
    required ShippingAddress shipping,
    required String redirectUrl,
  }) async {
    final body = await _remote.create(
      paymentMethod: paymentMethod,
      shipping: shipping,
      redirectUrl: redirectUrl,
    );
    if (paymentMethod != 'ssl') return null;
    // Look for the payment gateway URL inside the response
    return findString(body, [
      'payment_url',
      'paymentUrl',
      'GatewayPageURL',
      'gateway_url',
      'url',
    ]);
  }

  @override
  Future<void> cancelOrder(String id) => _remote.cancel(id);
}
