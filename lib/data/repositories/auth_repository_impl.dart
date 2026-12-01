import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../../core/utils/json_utils.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final TokenStorage _storage;

  const AuthRepositoryImpl(this._remote, this._storage);

  @override
  bool get hasToken => (_storage.token ?? '').isNotEmpty;

  @override
  Future<UserEntity> login(String email, String password) async {
    final body = await _remote.login(email, password);
    final token = findString(body, ['token', 'accessToken', 'access_token']);
    if (token == null) {
      throw const ApiException('Login response এ token পাওয়া যায়নি');
    }
    await _storage.save(token);
    return _remote.getProfile();
  }

  @override
  Future<void> signup(Map<String, dynamic> data) => _remote.signup(data);

  @override
  Future<void> verifyOtp(String email, String otp) =>
      _remote.verifyOtp(email, otp);

  @override
  Future<void> resendOtp(String email) => _remote.resendOtp(email);

  @override
  Future<UserEntity> getProfile() => _remote.getProfile();

  @override
  Future<UserEntity> updateProfile(Map<String, dynamic> data) async {
    await _remote.updateProfile(data);
    return _remote.getProfile(); // update এর পর নতুন data আবার নিয়ে আসি
  }

  @override
  Future<void> logout() => _storage.clear();
}
