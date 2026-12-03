import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import 'auth_provider.dart';
import 'cart_provider.dart';
import 'repository_providers.dart';

final ordersProvider = FutureProvider.autoDispose<List<OrderEntity>>((ref) async {
  final userId = ref.watch(authProvider.select((a) => a.valueOrNull?.id));
  if (userId == null) return [];
  return GetOrdersUseCase(ref.watch(orderRepositoryProvider))();
});

final orderDetailProvider =
    FutureProvider.autoDispose.family<OrderEntity, String>(
  (ref, id) => GetOrderUseCase(ref.watch(orderRepositoryProvider))(id),
);

/// The profile has no postal code, so orders use this default.
const defaultPostalCode = '1000';

/// Places a cash-on-delivery order for the signed-in user.
/// The shipping details come from the profile filled in at sign-up.
final placeOrderProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final user = ref.read(authProvider).valueOrNull;
    if (user == null) throw const ApiException('Please sign in first');
    if (user.address.isEmpty) {
      throw const ApiException('Add a shipping address in your profile first');
    }
    await CreateOrderUseCase(ref.read(orderRepositoryProvider))(
      paymentMethod: 'cod',
      shipping: ShippingAddress(
        fullName: user.fullName,
        address: user.address,
        city: user.city,
        postalCode: defaultPostalCode,
        phone: user.phone,
      ),
      redirectUrl: ApiConstants.paymentRedirect,
    );
    ref.invalidate(cartProvider);
    ref.invalidate(ordersProvider);
  };
});
