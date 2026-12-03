/// All endpoints of the Postman collection in one place
class ApiConstants {
  static const origin = 'https://ecom-rs8e.onrender.com';
  static const baseUrl = '$origin/api';

  /// The order API requires a redirect URL for online payments.
  static const paymentRedirect = 'https://jsonplaceholder.typicode.com/posts';

  // Auth
  static const login = '/auth/login';
  static const signup = '/auth/signup';
  static const verifyOtp = '/auth/verify-otp';
  static const resendOtp = '/auth/resend-otp';
  static const profile = '/auth/profile';

  // Catalog
  static const brands = '/brands'; // POST uses /brand
  static const brand = '/brand';
  static const categories = '/categories'; // POST uses /category
  static const category = '/category';
  static const slides = '/slides'; // POST uses /slide
  static const slide = '/slide';
  static const products = '/products'; // POST uses /product
  static const product = '/product';

  // Review
  static const reviews = '/reviews'; // POST uses /review
  static const review = '/review';

  // Cart, Wishlist, Order
  static const cart = '/cart';
  static const wishlist = '/wishlist';
  static const orders = '/orders'; // POST uses /order
  static const order = '/order';
  static const orderTransaction = '/orders/transaction'; // payment verification
}
