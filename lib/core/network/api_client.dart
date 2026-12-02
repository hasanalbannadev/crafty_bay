import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Dio এর ছোট wrapper। সব request এ `token` header নিজে থেকে বসে যায়
/// (Postman collection এ header এর নাম `token`, Authorization না)।
class ApiClient {
  final Dio _dio;

  /// `dio` শুধু test এ fake server বসানোর জন্য, app এ দিতে হয় না
  ApiClient(TokenStorage storage, {Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: ApiConstants.baseUrl,
              // Render free server ঘুমিয়ে থাকলে প্রথম call ধীর হয়
              connectTimeout: const Duration(seconds: 40),
              receiveTimeout: const Duration(seconds: 40),
              headers: {'Content-Type': 'application/json'},
            )) {
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: (options, handler) {
        final token = storage.token;
        if (token != null && token.isNotEmpty) {
          options.headers['token'] = token;
        }
        handler.next(options);
      }),
    );
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get(path, queryParameters: _clean(query)));

  Future<dynamic> post(String path, {Object? data}) =>
      _send(() => _dio.post(path, data: data));

  Future<dynamic> patch(String path, {Object? data}) =>
      _send(() => _dio.patch(path, data: data));

  Future<dynamic> delete(String path) => _send(() => _dio.delete(path));

  /// null বা খালি query param বাদ দেয়
  Map<String, dynamic>? _clean(Map<String, dynamic>? query) {
    if (query == null) return null;
    return Map.of(query)
      ..removeWhere((k, v) => v == null || v.toString().isEmpty);
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      return res.data;
    } on DioException catch (e) {
      throw ApiException(_message(e), e.response?.statusCode);
    }
  }

  String _message(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final msg = data['message'] ?? data['error'] ?? data['msg'];
      if (msg != null) return msg.toString();
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'Server সাড়া দিচ্ছে না, আবার চেষ্টা করুন';
      case DioExceptionType.connectionError:
        return 'ইন্টারনেট কানেকশন চেক করুন';
      default:
        return 'কিছু একটা সমস্যা হয়েছে (${e.response?.statusCode ?? '-'})';
    }
  }
}
