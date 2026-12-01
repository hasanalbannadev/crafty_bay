import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repo;
  const LoginUseCase(this._repo);
  Future<UserEntity> call(String email, String password) =>
      _repo.login(email, password);
}

class SignupUseCase {
  final AuthRepository _repo;
  const SignupUseCase(this._repo);
  Future<void> call(Map<String, dynamic> data) => _repo.signup(data);
}

class VerifyOtpUseCase {
  final AuthRepository _repo;
  const VerifyOtpUseCase(this._repo);
  Future<void> call(String email, String otp) => _repo.verifyOtp(email, otp);
}

class ResendOtpUseCase {
  final AuthRepository _repo;
  const ResendOtpUseCase(this._repo);
  Future<void> call(String email) => _repo.resendOtp(email);
}

class GetProfileUseCase {
  final AuthRepository _repo;
  const GetProfileUseCase(this._repo);
  Future<UserEntity> call() => _repo.getProfile();
}

class UpdateProfileUseCase {
  final AuthRepository _repo;
  const UpdateProfileUseCase(this._repo);
  Future<UserEntity> call(Map<String, dynamic> data) =>
      _repo.updateProfile(data);
}

class LogoutUseCase {
  final AuthRepository _repo;
  const LogoutUseCase(this._repo);
  Future<void> call() => _repo.logout();
}
