import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'cart_provider.dart';
import 'order_provider.dart';
import 'repository_providers.dart';
import 'wishlist_provider.dart';

/// State = এখন login করা user (null মানে login নেই)
class AuthNotifier extends AsyncNotifier<UserEntity?> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<UserEntity?> build() async {
    if (!_repo.hasToken) return null;
    try {
      return await GetProfileUseCase(_repo)();
    } on ApiException catch (e) {
      // token ভুল/মেয়াদ শেষ হলে logout, নেটওয়ার্ক সমস্যা হলে error দেখাবে
      if (e.statusCode == 401 || e.statusCode == 403 || e.statusCode == 404) {
        await _repo.logout();
        return null;
      }
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    final user = await LoginUseCase(_repo)(email, password);
    _resetUserData();
    state = AsyncData(user);
  }

  Future<void> signup(Map<String, dynamic> data) => SignupUseCase(_repo)(data);

  Future<void> verifyOtp(String email, String otp) =>
      VerifyOtpUseCase(_repo)(email, otp);

  Future<void> resendOtp(String email) => ResendOtpUseCase(_repo)(email);

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final user = await UpdateProfileUseCase(_repo)(data);
    state = AsyncData(user);
  }

  Future<void> logout() async {
    await LogoutUseCase(_repo)();
    _resetUserData();
    state = const AsyncData(null);
  }

  /// আগের user এর cart/wishlist/order যেন নতুন user এ না দেখায়
  void _resetUserData() {
    ref.invalidate(cartProvider);
    ref.invalidate(wishlistProvider);
    ref.invalidate(ordersProvider);
  }
}

final authProvider =
    AsyncNotifierProvider<AuthNotifier, UserEntity?>(AuthNotifier.new);

/// Splash কমপক্ষে ১.৫ সেকেন্ড দেখানোর জন্য
final splashDelayProvider = FutureProvider<void>(
  (ref) => Future<void>.delayed(const Duration(milliseconds: 1500)),
);
