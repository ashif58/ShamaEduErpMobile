import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required Dio dio,
    required SecureStorageService storage,
  })  : _dio = dio,
        _storage = storage;

  final Dio _dio;
  final SecureStorageService _storage;

  String _clamp(String value, int maxLen) =>
      value.length <= maxLen ? value : value.substring(0, maxLen);

  Future<({String id, String name, String type})> _getDeviceMetadata() async {
    final plugin = DeviceInfoPlugin();
    if (kIsWeb) {
      final info = await plugin.webBrowserInfo;
      final browser = info.browserName.name;
      return (
        id: _clamp('web-$browser', 64),
        name: _clamp('Web ($browser)', 100),
        type: 'WEB',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final info = await plugin.androidInfo;
        return (
          id: _clamp(info.id, 64),
          name: _clamp('${info.brand} ${info.model}', 100),
          type: 'ANDROID',
        );
      case TargetPlatform.iOS:
        final info = await plugin.iosInfo;
        return (
          id: _clamp(info.identifierForVendor ?? 'ios-device', 64),
          name: _clamp(info.utsname.machine, 100),
          type: 'IOS',
        );
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return (id: 'mobile-device', name: 'Flutter App', type: 'MOBILE');
    }
  }

  @override
  Future<AuthSession> login({
    required String schoolCode,
    required String userId,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final device = await _getDeviceMetadata();
      final response = await _dio.post<Map<String, dynamic>>(
        '/Authentication/login',
        data: {
          'schoolCode': schoolCode.trim().toUpperCase(),
          'userId': userId.trim(),
          'password': password,
          'deviceId': device.id,
          'deviceName': device.name,
          'deviceType': device.type,
        },
      );

      final data = response.data ?? const <String, dynamic>{};
      final session = AuthSession.fromJson(data);

      await _storage.saveTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      await _storage.saveRememberedLogin(
        schoolCode: schoolCode.trim().toUpperCase(),
        userId: userId.trim(),
        rememberMe: rememberMe,
      );
      return session;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _storage.getRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _dio.post<void>(
          '/Authentication/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } catch (_) {
      // Logout must always clear local tokens even when offline.
    } finally {
      await _storage.clearTokens();
    }
  }

  @override
  Future<void> requestPasswordResetOtp({
    required String schoolCode,
    required String userIdentifier,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/Authentication/forgot-password',
        data: {
          'schoolCode': schoolCode.trim().toUpperCase(),
          'userIdentifier': userIdentifier.trim(),
        },
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  @override
  Future<({String schoolCode, String userId, bool rememberMe})>
      loadRememberedLogin() => _storage.getRememberedLogin();
}
