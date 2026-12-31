import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

typedef TokenRefreshCallback = Future<String?> Function(String refreshToken);
typedef UnauthorizedCallback = Future<void> Function();

/// Injects JWT Bearer token and runs a single-flight refresh queue on HTTP 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required SecureStorageService storage,
    required TokenRefreshCallback onRefresh,
    required UnauthorizedCallback onUnauthorized,
  })  : _dio = dio,
        _storage = storage,
        _onRefresh = onRefresh,
        _onUnauthorized = onUnauthorized;

  final Dio _dio;
  final SecureStorageService _storage;
  final TokenRefreshCallback _onRefresh;
  final UnauthorizedCallback _onUnauthorized;

  Completer<String?>? _refreshCompleter;

  bool _isAuthRoute(String path) {
    final lower = path.toLowerCase();
    return lower.contains('/authentication/login') ||
        lower.contains('/authentication/refresh-token') ||
        lower.contains('/authentication/forgot-password') ||
        lower.contains('/authentication/reset-password');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isAuthRoute(options.path)) {
      final token = await _storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final alreadyRetried = request.extra['retried'] == true;

    if (err.response?.statusCode != 401 ||
        alreadyRetried ||
        _isAuthRoute(request.path)) {
      handler.next(err);
      return;
    }

    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _onUnauthorized();
      handler.next(err);
      return;
    }

    String? newAccessToken;
    if (_refreshCompleter != null) {
      newAccessToken = await _refreshCompleter!.future;
    } else {
      _refreshCompleter = Completer<String?>();
      try {
        newAccessToken = await _onRefresh(refreshToken);
        _refreshCompleter!.complete(newAccessToken);
      } catch (_) {
        _refreshCompleter!.complete(null);
      } finally {
        _refreshCompleter = null;
      }
    }

    if (newAccessToken == null || newAccessToken.isEmpty) {
      await _onUnauthorized();
      handler.next(err);
      return;
    }

    try {
      request.headers['Authorization'] = 'Bearer $newAccessToken';
      request.extra['retried'] = true;
      final retryResponse = await _dio.fetch<dynamic>(request);
      handler.resolve(retryResponse);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
