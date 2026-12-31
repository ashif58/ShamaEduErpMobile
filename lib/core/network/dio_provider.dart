import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_env.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.dev);

final dioProvider = Provider<Dio>((ref) {
  final env = ref.watch(appEnvProvider);
  final storage = ref.watch(secureStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 15),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      storage: storage,
      onRefresh: (refreshToken) async {
        final remembered = await storage.getRememberedLogin();
        final refreshClient = Dio(BaseOptions(baseUrl: env.apiBaseUrl));
        final response = await refreshClient.post<Map<String, dynamic>>(
          '/Authentication/refresh-token',
          data: {
            'refreshToken': refreshToken,
            'schoolCode': remembered.schoolCode,
          },
        );
        final data = response.data;
        if (data == null) return null;
        final newAccess = data['accessToken'] as String?;
        final newRefresh = data['refreshToken'] as String?;
        if (newAccess == null || newAccess.isEmpty) return null;
        await storage.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh ?? refreshToken,
        );
        return newAccess;
      },
      onUnauthorized: () async {
        await storage.clearTokens();
      },
    ),
  );

  return dio;
});
