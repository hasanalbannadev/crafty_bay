import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the shipping address typed on the Complete Profile screen.
/// The signup API has no address field, so it is stored on the device
/// and used when an order is placed.
class AddressStorage {
  static const _key = 'shipping_address';
  final SharedPreferences _prefs;

  const AddressStorage(this._prefs);

  String get address => _prefs.getString(_key) ?? '';

  Future<void> save(String address) => _prefs.setString(_key, address);

  Future<void> clear() => _prefs.remove(_key);
}
