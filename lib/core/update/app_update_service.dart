import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import 'android_apk_installer.dart';
import 'app_update_manifest.dart';

enum UpdateStatus {
  upToDate,
  optionalUpdate,
  forcedUpdate,
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.status,
    this.info,
  });

  final UpdateStatus status;
  final AndroidUpdateInfo? info;

  static const UpdateCheckResult upToDate = UpdateCheckResult(
    status: UpdateStatus.upToDate,
  );
}

class AppUpdateService {
  const AppUpdateService({required this.dio});

  final Dio dio;

  /// Public releases-only manifest URL (zero source code exposed).
  /// Override at build time with `--dart-define=UPDATE_MANIFEST_URL=...`
  /// if migrating to a custom CDN or backend proxy endpoint later.
  static const String defaultManifestUrl = String.fromEnvironment(
    'UPDATE_MANIFEST_URL',
    defaultValue:
        'https://github.com/ashif58/shama-eduerp-mobile-releases/releases/latest/download/version.json',
  );

  /// Evaluates whether the installed Android build should update.
  ///
  /// Uses integer build numbers instead of string semver parsing to avoid
  /// comparison bugs (e.g. `1.0.10` vs `1.0.2`).
  static UpdateCheckResult evaluateAndroidUpdate({
    required int currentBuildNumber,
    required AndroidUpdateInfo info,
    String? rolloutSeed,
  }) {
    if (info.latestBuildNumber <= 0) {
      return UpdateCheckResult.upToDate;
    }

    if (currentBuildNumber < info.minSupportedBuildNumber) {
      return UpdateCheckResult(
        status: UpdateStatus.forcedUpdate,
        info: info,
      );
    }

    if (currentBuildNumber >= info.latestBuildNumber) {
      return UpdateCheckResult.upToDate;
    }

    if (!isInRolloutBucket(
      rolloutPercentage: info.rolloutPercentage,
      seed: rolloutSeed,
    )) {
      return UpdateCheckResult.upToDate;
    }

    return UpdateCheckResult(
      status: UpdateStatus.optionalUpdate,
      info: info,
    );
  }

  /// Deterministic percentage bucketing (0–99) for staged canary rollouts.
  static bool isInRolloutBucket({
    required int rolloutPercentage,
    String? seed,
  }) {
    if (rolloutPercentage >= 100) return true;
    if (rolloutPercentage <= 0) return false;
    if (seed == null || seed.isEmpty) return true;

    var hash = 0;
    for (final codeUnit in seed.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return (hash % 100) < rolloutPercentage;
  }

  /// Fetches `version.json` and fails open (`upToDate`) if offline or invalid.
  ///
  /// Handles both decoded [Map] responses and raw JSON [String] responses,
  /// because GitHub Releases serves `version.json` with
  /// `Content-Type: application/octet-stream`.
  Future<UpdateCheckResult> checkForAndroidUpdate({
    required int currentBuildNumber,
    String? rolloutSeed,
    String path = defaultManifestUrl,
  }) async {
    try {
      final response = await dio.get<Object?>(
        path,
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: true,
          maxRedirects: 5,
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );

      final raw = response.data;
      final Object? decoded;
      if (raw is String) {
        decoded = jsonDecode(raw);
      } else {
        decoded = raw;
      }

      if (decoded is! Map<Object?, Object?>) {
        return UpdateCheckResult.upToDate;
      }

      final manifest = AppUpdateManifest.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
      final android = manifest.android;
      if (android == null) {
        return UpdateCheckResult.upToDate;
      }

      return evaluateAndroidUpdate(
        currentBuildNumber: currentBuildNumber,
        info: android,
        rolloutSeed: rolloutSeed,
      );
    } catch (_) {
      // Fail open so offline school networks never block app startup.
      return UpdateCheckResult.upToDate;
    }
  }

  /// Downloads the APK into the scoped cache directory and verifies its SHA-256.
  ///
  /// Throws a [FormatException] and deletes the file if integrity check fails.
  Future<String> downloadAndVerifyApk({
    required AndroidUpdateInfo info,
    required String targetDirectory,
    required void Function(int received, int total) onProgress,
    CancelToken? cancelToken,
  }) async {
    if (info.downloadUrl.isEmpty) {
      throw const FormatException('Update download URL is missing.');
    }

    final fileName =
        'shama-eduerp-${info.latestVersion}-b${info.latestBuildNumber}.apk';
    final filePath = '$targetDirectory/$fileName';
    final tempPath = '$filePath.part';
    final tempFile = File(tempPath);

    if (await tempFile.exists()) {
      await tempFile.delete();
    }

    await dio.download(
      info.downloadUrl,
      tempPath,
      cancelToken: cancelToken,
      onReceiveProgress: onProgress,
      options: Options(
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(seconds: 15),
      ),
    );

    final expectedHash = info.sha256.trim().toLowerCase();
    if (expectedHash.isNotEmpty) {
      final actualHash = await AndroidApkInstaller.computeSha256(tempPath);
      if (actualHash != expectedHash) {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
        throw const FormatException(
          'Downloaded update failed integrity verification. Please try again.',
        );
      }
    }

    final finalFile = File(filePath);
    if (await finalFile.exists()) {
      await finalFile.delete();
    }
    await tempFile.rename(filePath);
    return filePath;
  }
}
