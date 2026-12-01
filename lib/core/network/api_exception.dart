/// API call fail করলে এই exception ছোঁড়া হয়, message সরাসরি user কে দেখানো যায়
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}
