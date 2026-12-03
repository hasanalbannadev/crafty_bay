import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../../domain/entities/order_entity.dart';
import '../models/order_model.dart';

class OrderRemoteDataSource {
  final ApiClient _api;
  const OrderRemoteDataSource(this._api);

  Future<List<OrderModel>> getOrders() async {
    final body = await _api.get(ApiConstants.orders);
    return asList(body).map(OrderModel.fromJson).toList();
  }

  Future<OrderModel> getOrder(String id) async {
    final body = await _api.get('${ApiConstants.orders}/$id');
    return OrderModel.fromJson(asMap(body, ['order']));
  }

  /// Returns the raw response (it holds the payment URL for SSL orders)
  Future<dynamic> create({
    required String paymentMethod,
    required ShippingAddress shipping,
    required String redirectUrl,
  }) {
    return _api.post(ApiConstants.order, data: {
      'payment_method': paymentMethod,
      'shipping_address': {
        'full_name': shipping.fullName,
        'address': shipping.address,
        'city': shipping.city,
        'postal_code': shipping.postalCode,
        'phone': shipping.phone,
      },
      'redirect_url': redirectUrl,
    });
  }

  Future<void> cancel(String id) async {
    await _api.patch('${ApiConstants.orders}/$id/cancel');
  }
}
