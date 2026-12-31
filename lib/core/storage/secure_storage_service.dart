import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const String _kAccessToken = 'access_token';
  static const String _kRefreshToken = 'refresh_token';
  static const String _kSchoolCode = 'school_code';
  static const String _kUserId = 'last_user_id';
  static const String _kRememberMe = 'remember_me';
  static const String _kBiometricEnabled = 'biometric_enabled';
  static const String _kDeviceId = 'device_id';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() => _storage.read(key: _kAccessToken);

  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
    ]);
  }

  Future<void> saveRememberedLogin({
    required String schoolCode,
    required String userId,
    required bool rememberMe,
  }) async {
    await _storage.write(key: _kRememberMe, value: rememberMe.toString());
    if (rememberMe) {
      await Future.wait([
        _storage.write(key: _kSchoolCode, value: schoolCode),
        _storage.write(key: _kUserId, value: userId),
      ]);
    } else {
      await Future.wait([
        _storage.delete(key: _kSchoolCode),
        _storage.delete(key: _kUserId),
      ]);
    }
  }

  Future<({String schoolCode, String userId, bool rememberMe})>
      getRememberedLogin() async {
    final values = await Future.wait([
      _storage.read(key: _kSchoolCode),
      _storage.read(key: _kUserId),
      _storage.read(key: _kRememberMe),
    ]);
    return (
      schoolCode: values[0] ?? '',
      userId: values[1] ?? '',
      rememberMe: values[2] == 'true',
    );
  }

  Future<void> setBiometricEnabled(bool enabled) =>
      _storage.write(key: _kBiometricEnabled, value: enabled.toString());

  Future<bool> isBiometricEnabled() async =>
      (await _storage.read(key: _kBiometricEnabled)) == 'true';

  Future<String?> getDeviceId() => _storage.read(key: _kDeviceId);

  Future<void> saveDeviceId(String id) =>
      _storage.write(key: _kDeviceId, value: id);
}
