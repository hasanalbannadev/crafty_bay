import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import 'auth_provider.dart';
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
