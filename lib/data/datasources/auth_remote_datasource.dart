import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final ApiClient _api;
  const AuthRemoteDataSource(this._api);

  /// Returns the raw response because the token has to be found inside it
  Future<dynamic> login(String email, String password) => _api
      .post(ApiConstants.login, data: {'email': email, 'password': password});

  Future<void> signup(Map<String, dynamic> data) async {
    await _api.post(ApiConstants.signup, data: data);
  }

  Future<void> verifyOtp(String email, String otp) async {
    await _api.post(ApiConstants.verifyOtp, data: {'email': email, 'otp': otp});
  }

  Future<void> resendOtp(String email) async {
    await _api.post(ApiConstants.resendOtp, data: {'email': email});
  }

  Future<UserModel> getProfile() async {
    final body = await _api.get(ApiConstants.profile);
    return UserModel.fromJson(asMap(body, ['user']));
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    await _api.patch(ApiConstants.profile, data: data);
  }
}
