/// Postman collection এর সব endpoint এক জায়গায়
class ApiConstants {
  static const baseUrl = 'https://ecom-rs8e.onrender.com/api';

  // Auth
  static const login = '/auth/login';
  static const signup = '/auth/signup';
  static const verifyOtp = '/auth/verify-otp';
  static const resendOtp = '/auth/resend-otp';
  static const profile = '/auth/profile';

  // Catalog
  static const brands = '/brands'; // POST এর জন্য /brand
  static const brand = '/brand';
  static const categories = '/categories'; // POST এর জন্য /category
  static const category = '/category';
  static const slides = '/slides'; // POST এর জন্য /slide
  static const slide = '/slide';
  static const products = '/products'; // POST এর জন্য /product
  static const product = '/product';

  // Review
  static const reviews = '/reviews'; // POST এর জন্য /review
  static const review = '/review';

  // Cart, Wishlist, Order
  static const cart = '/cart';
  static const wishlist = '/wishlist';
  static const orders = '/orders'; // POST এর জন্য /order
  static const order = '/order';
  static const orderTransaction = '/orders/transaction'; // payment যাচাই
}
