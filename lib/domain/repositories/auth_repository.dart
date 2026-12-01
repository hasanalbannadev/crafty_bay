import '../entities/user_entity.dart';

abstract class AuthRepository {
  bool get hasToken;

  Future<UserEntity> login(String email, String password);
  Future<void> signup(Map<String, dynamic> data);
  Future<void> verifyOtp(String email, String otp);
  Future<void> resendOtp(String email);
  Future<UserEntity> getProfile();
  Future<UserEntity> updateProfile(Map<String, dynamic> data);
  Future<void> logout();
}
