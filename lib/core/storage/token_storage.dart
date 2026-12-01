import 'package:shared_preferences/shared_preferences.dart';

/// Login token ফোনে save করে রাখে, যাতে app বন্ধ করে খুললেও login থাকে
class TokenStorage {
  static const _key = 'auth_token';
  final SharedPreferences _prefs;

  TokenStorage(this._prefs);

  String? get token => _prefs.getString(_key);

  Future<void> save(String token) => _prefs.setString(_key, token);

  Future<void> clear() => _prefs.remove(_key);
}
