import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/utils/passwordless.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'repository_providers.dart';

/// What the OTP step found out about the email.
enum OtpResult { signedIn, needsProfile }

/// State = the signed-in user (null means signed out)
class AuthNotifier extends AsyncNotifier<UserEntity?> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<UserEntity?> build() async {
    if (!_repo.hasToken) return null;
    try {
      return await GetProfileUseCase(_repo)();
    } on ApiException catch (e) {
      // A bad or expired token signs the user out; a network problem shows an error
      if (e.statusCode == 401 || e.statusCode == 403 || e.statusCode == 404) {
        await _repo.logout();
        return null;
      }
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    final user = await LoginUseCase(_repo)(email, password);
    state = AsyncData(user);
  }

  /// Called on the OTP screen. Existing users are signed in right away;
  /// a new email has to fill in the profile first.
  Future<OtpResult> confirmOtp(String email, String otp) async {
    final password = derivedPassword(email);
    try {
      await login(email, password);
      return OtpResult.signedIn;
    } on ApiException catch (e) {
      if (e.statusCode == null) rethrow; // no connection, not a login failure
      if (e.message.toLowerCase().contains('verif')) {
        await verifyOtp(email, otp);
        await login(email, password);
        return OtpResult.signedIn;
      }
      return OtpResult.needsProfile;
    }
  }

  /// Complete Profile: create the account, verify the OTP, sign in.
  Future<void> register(Map<String, dynamic> profile, String otp) async {
    final email = '${profile['email']}';
    final password = derivedPassword(email);
    await SignupUseCase(_repo)({...profile, 'password': password});
    await verifyOtp(email, otp);
    await login(email, password);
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
    state = const AsyncData(null);
  }
}

final authProvider =
    AsyncNotifierProvider<AuthNotifier, UserEntity?>(AuthNotifier.new);

/// Keeps the splash screen visible for at least 1.5 seconds
final splashDelayProvider = FutureProvider<void>(
  (ref) => Future<void>.delayed(const Duration(milliseconds: 1500)),
);
