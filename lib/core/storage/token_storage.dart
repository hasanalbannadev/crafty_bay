import 'package:shared_preferences/shared_preferences.dart';

/// Saves the login token on the phone so the user stays signed in after a restart
class TokenStorage {
  static const _key = 'auth_token';
  final SharedPreferences _prefs;

  TokenStorage(this._prefs);

  String? get token => _prefs.getString(_key);

  Future<void> save(String token) => _prefs.setString(_key, token);

  Future<void> clear() => _prefs.remove(_key);
}
