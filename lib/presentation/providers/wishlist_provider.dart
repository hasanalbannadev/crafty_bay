import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/wishlist_item_entity.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../../domain/usecases/wishlist_usecases.dart';
import 'auth_provider.dart';
import 'repository_providers.dart';

class WishlistNotifier extends AsyncNotifier<List<WishlistItemEntity>> {
  WishlistRepository get _repo => ref.read(wishlistRepositoryProvider);

  @override
  Future<List<WishlistItemEntity>> build() async {
    // Guests have no wishlist; it reloads by itself on sign in and sign out
    final userId = ref.watch(authProvider.select((a) => a.valueOrNull?.id));
    if (userId == null) return [];
    return GetWishlistUseCase(_repo)();
  }

  /// Removes the product if it is in the wishlist, otherwise adds it
  Future<void> toggle(String productId) async {
    final items = state.valueOrNull ?? [];
    final existing = items.where((w) => w.product.id == productId);

    if (existing.isNotEmpty) {
      await DeleteWishlistItemUseCase(_repo)(existing.first.id);
    } else {
      await AddToWishlistUseCase(_repo)(productId);
    }
    state = AsyncData(await GetWishlistUseCase(_repo)());
  }
}

final wishlistProvider =
    AsyncNotifierProvider<WishlistNotifier, List<WishlistItemEntity>>(
        WishlistNotifier.new);

/// Whether a product is in the wishlist
final isWishedProvider = Provider.family<bool, String>((ref, productId) {
  final items = ref.watch(wishlistProvider).valueOrNull ?? [];
  return items.any((w) => w.product.id == productId);
});
