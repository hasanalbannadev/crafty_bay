import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Small Dio wrapper. Every request gets the `token` header automatically
/// (the Postman collection names the header `token`, not Authorization).
class ApiClient {
  final Dio _dio;

  /// `dio` is only for injecting a fake in tests; the app does not pass it
  ApiClient(TokenStorage storage, {Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: ApiConstants.baseUrl,
              // A sleeping Render free server makes the first call slow
              connectTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(seconds: 60),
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

  /// Drops null or empty query parameters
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
        return 'The server is not responding, please try again';
      case DioExceptionType.connectionError:
        return 'Check your internet connection';
      default:
        return 'Something went wrong (${e.response?.statusCode ?? '-'})';
    }
  }
}
