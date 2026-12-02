import 'cart_repository.dart';

/// Login ছাড়া user এর cart (ফোনে জমা থাকে)।
/// Login করলে এর জিনিসগুলো server এর cart এ তুলে দিয়ে `clear()` করা হয়।
abstract class GuestCartRepository implements CartRepository {
  Future<void> clear();
}
