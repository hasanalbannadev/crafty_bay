import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/core_providers.dart';
import '../../data/datasources/admin_remote_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/cart_remote_datasource.dart';
import '../../data/datasources/local_cart_datasource.dart';
import '../../data/datasources/catalog_remote_datasource.dart';
import '../../data/datasources/order_remote_datasource.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/datasources/review_remote_datasource.dart';
import '../../data/datasources/wishlist_remote_datasource.dart';
import '../../data/repositories/admin_repository_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../data/repositories/catalog_repository_impl.dart';
import '../../data/repositories/guest_cart_repository_impl.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/repositories/review_repository_impl.dart';
import '../../data/repositories/wishlist_repository_impl.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/repositories/guest_cart_repository.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/repositories/wishlist_repository.dart';

/// এখানে data layer কে domain এর interface এর সাথে জোড়া লাগানো হয়
/// (UI শুধু interface চেনে, Impl চেনে না)

final authRepositoryProvider = Provider<AuthRepository>((ref) =>
    AuthRepositoryImpl(
      AuthRemoteDataSource(ref.watch(apiClientProvider)),
      ref.watch(tokenStorageProvider),
    ));

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) =>
    CatalogRepositoryImpl(CatalogRemoteDataSource(ref.watch(apiClientProvider))));

final productRepositoryProvider = Provider<ProductRepository>((ref) =>
    ProductRepositoryImpl(ProductRemoteDataSource(ref.watch(apiClientProvider))));

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) =>
    ReviewRepositoryImpl(ReviewRemoteDataSource(ref.watch(apiClientProvider))));

final cartRepositoryProvider = Provider<CartRepository>((ref) =>
    CartRepositoryImpl(CartRemoteDataSource(ref.watch(apiClientProvider))));

/// Login ছাড়া user এর cart (ফোনে)
final guestCartRepositoryProvider = Provider<GuestCartRepository>((ref) =>
    GuestCartRepositoryImpl(
      LocalCartDataSource(ref.watch(sharedPrefsProvider)),
      ref.watch(productRepositoryProvider),
    ));

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) =>
    WishlistRepositoryImpl(
        WishlistRemoteDataSource(ref.watch(apiClientProvider))));

final orderRepositoryProvider = Provider<OrderRepository>((ref) =>
    OrderRepositoryImpl(OrderRemoteDataSource(ref.watch(apiClientProvider))));

final adminRepositoryProvider = Provider<AdminRepository>((ref) =>
    AdminRepositoryImpl(AdminRemoteDataSource(ref.watch(apiClientProvider))));
