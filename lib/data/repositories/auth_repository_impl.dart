import '../../core/network/api_exception.dart';
import '../../core/storage/address_storage.dart';
import '../../core/storage/token_storage.dart';
import '../../core/utils/json_utils.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final TokenStorage _storage;
  final AddressStorage _addresses;

  const AuthRepositoryImpl(this._remote, this._storage, this._addresses);

  @override
  bool get hasToken => (_storage.token ?? '').isNotEmpty;

  /// The server has no address field, so fall back to the one saved on the device.
  UserEntity _withLocalAddress(UserEntity user) =>
      user.address.isEmpty ? user.withAddress(_addresses.address) : user;

  @override
  Future<UserEntity> login(String email, String password) async {
    final body = await _remote.login(email, password);
    final token = findString(body, ['token', 'accessToken', 'access_token']);
    if (token == null) {
      throw const ApiException('The login response did not contain a token');
    }
    await _storage.save(token);
    return _withLocalAddress(await _remote.getProfile());
  }

  @override
  Future<void> signup(Map<String, dynamic> data) async {
    final body = Map<String, dynamic>.from(data);
    final address = body.remove('address');
    await _remote.signup(body);
    if (address is String && address.isNotEmpty) await _addresses.save(address);
  }

  @override
  Future<void> verifyOtp(String email, String otp) =>
      _remote.verifyOtp(email, otp);

  @override
  Future<void> resendOtp(String email) => _remote.resendOtp(email);

  @override
  Future<UserEntity> getProfile() async =>
      _withLocalAddress(await _remote.getProfile());

  @override
  Future<UserEntity> updateProfile(Map<String, dynamic> data) async {
    final body = Map<String, dynamic>.from(data);
    final address = body.remove('address');
    if (address is String && address.isNotEmpty) await _addresses.save(address);
    if (body.isNotEmpty) await _remote.updateProfile(body);
    return getProfile();
  }

  @override
  Future<void> logout() async {
    await _storage.clear();
    await _addresses.clear();
  }
}
