import 'package:crafty_bay/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes_auth_catalog.dart';
import 'fakes_cart_order.dart';
import 'fakes_shop.dart';

/// All repository fakes in one place, wired into a Riverpod container.
/// Just write `TestEnv()` in a test; the container is disposed automatically.
class TestEnv {
  final auth = FakeAuthRepository();
  final catalog = FakeCatalogRepository();
  final product = FakeProductRepository();
  final review = FakeReviewRepository();
  final cart = FakeCartRepository();
  final guestCart = FakeGuestCartRepository();
  final wishlist = FakeWishlistRepository();
  final order = FakeOrderRepository();

  late final ProviderContainer container;

  TestEnv() {
    container = ProviderContainer(overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      catalogRepositoryProvider.overrideWithValue(catalog),
      productRepositoryProvider.overrideWithValue(product),
      reviewRepositoryProvider.overrideWithValue(review),
      cartRepositoryProvider.overrideWithValue(cart),
      guestCartRepositoryProvider.overrideWithValue(guestCart),
      wishlistRepositoryProvider.overrideWithValue(wishlist),
      orderRepositoryProvider.overrideWithValue(order),
    ]);
    addTearDown(container.dispose);
  }
}
