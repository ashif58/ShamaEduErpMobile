import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AndroidApkInstaller {
  static const MethodChannel _channel = MethodChannel(
    'com.shamaeduerp.mobile/updater',
  );

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<String> getUpdatesCacheDir() async {
    final path = await _channel.invokeMethod<String>('getUpdatesCacheDir');
    if (path == null || path.isEmpty) {
      throw StateError('Updates cache directory unavailable.');
    }
    return path;
  }

  Future<bool> canInstallPackages() async {
    if (!isSupported) return false;
    final allowed = await _channel.invokeMethod<bool>('canInstallPackages');
    return allowed ?? false;
  }

  Future<void> openInstallPermissionSettings() async {
    if (!isSupported) return;
    await _channel.invokeMethod<bool>('openInstallPermissionSettings');
  }

  Future<void> installApk(String filePath) async {
    if (!isSupported) return;
    await _channel.invokeMethod<bool>(
      'installApk',
      <String, Object?>{'path': filePath},
    );
  }

  /// Removes previously downloaded APK files from the scoped updates cache.
  Future<void> cleanupOldApks() async {
    if (!isSupported) return;
    try {
      final dirPath = await getUpdatesCacheDir();
      final dir = Directory(dirPath);
      if (!await dir.exists()) return;
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.apk')) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Non-critical cleanup; ignore errors.
    }
  }

  /// Computes lowercase hex SHA-256 digest of a file on disk.
  static Future<String> computeSha256(String filePath) async {
    final file = File(filePath);
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }
}
