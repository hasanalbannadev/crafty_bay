import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/usecases/cart_usecases.dart';
import 'repository_providers.dart';

class CartNotifier extends AsyncNotifier<List<CartItemEntity>> {
  CartRepository get _repo => ref.read(cartRepositoryProvider);

  @override
  Future<List<CartItemEntity>> build() => GetCartUseCase(_repo)();

  /// Server এ পরিবর্তন করার পর cart আবার নিয়ে আসি
  Future<void> _reload() async {
    state = AsyncData(await GetCartUseCase(_repo)());
  }

  Future<void> add(String productId,
      {int quantity = 1, String? color, String? size}) async {
    await AddToCartUseCase(_repo)(productId,
        quantity: quantity, color: color, size: size);
    await _reload();
  }

  Future<void> updateQty(String itemId, int quantity) async {
    await UpdateCartItemUseCase(_repo)(itemId, quantity);
    await _reload();
  }

  Future<void> remove(String itemId) async {
    await DeleteCartItemUseCase(_repo)(itemId);
    await _reload();
  }
}

final cartProvider =
    AsyncNotifierProvider<CartNotifier, List<CartItemEntity>>(CartNotifier.new);
