import 'cart_repository.dart';

/// Cart of a signed out user (kept on the phone).
/// On sign in its items are copied to the server cart and `clear()` is called.
abstract class GuestCartRepository implements CartRepository {
  Future<void> clear();
}
