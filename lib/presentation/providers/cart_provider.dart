import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/usecases/cart_usecases.dart';
import 'auth_provider.dart';
import 'repository_providers.dart';

/// Without a login the cart lives on the phone (guest); with a login it lives on the server.
/// When the user signs in, the guest cart items are copied to the server.
class CartNotifier extends AsyncNotifier<List<CartItemEntity>> {
  bool get _loggedIn => ref.read(authProvider).valueOrNull != null;

  CartRepository get _repo => _loggedIn
      ? ref.read(cartRepositoryProvider)
      : ref.read(guestCartRepositoryProvider);

  @override
  Future<List<CartItemEntity>> build() async {
    final userId = ref.watch(authProvider.select((a) => a.valueOrNull?.id));
    if (userId == null) return GetCartUseCase(_repo)();
    await _syncGuestCart();
    return GetCartUseCase(ref.read(cartRepositoryProvider))();
  }

  Future<void> _syncGuestCart() async {
    final guest = ref.read(guestCartRepositoryProvider);
    final server = ref.read(cartRepositoryProvider);
    final lines = await guest.getCart();
    if (lines.isEmpty) return;
    for (final l in lines) {
      await server.addToCart(l.product.id,
          quantity: l.quantity, color: l.color, size: l.size);
    }
    await guest.clear();
  }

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
