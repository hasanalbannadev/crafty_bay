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
    // Guest এর wishlist নেই; login/logout হলে নিজে থেকে নতুন করে আসে
    final userId = ref.watch(authProvider.select((a) => a.valueOrNull?.id));
    if (userId == null) return [];
    return GetWishlistUseCase(_repo)();
  }

  /// Wishlist এ থাকলে সরায়, না থাকলে যোগ করে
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

/// কোনো product wishlist এ আছে কিনা
final isWishedProvider = Provider.family<bool, String>((ref, productId) {
  final items = ref.watch(wishlistProvider).valueOrNull ?? [];
  return items.any((w) => w.product.id == productId);
});
