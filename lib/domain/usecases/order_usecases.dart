import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class GetOrdersUseCase {
  final OrderRepository _repo;
  const GetOrdersUseCase(this._repo);
  Future<List<OrderEntity>> call() => _repo.getOrders();
}

class GetOrderUseCase {
  final OrderRepository _repo;
  const GetOrderUseCase(this._repo);
  Future<OrderEntity> call(String id) => _repo.getOrder(id);
}

class CreateOrderUseCase {
  final OrderRepository _repo;
  const CreateOrderUseCase(this._repo);
  Future<String?> call({
    required String paymentMethod,
    required ShippingAddress shipping,
    required String redirectUrl,
  }) =>
      _repo.createOrder(
        paymentMethod: paymentMethod,
        shipping: shipping,
        redirectUrl: redirectUrl,
      );
}

class CancelOrderUseCase {
  final OrderRepository _repo;
  const CancelOrderUseCase(this._repo);
  Future<void> call(String id) => _repo.cancelOrder(id);
}
