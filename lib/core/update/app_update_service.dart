import 'package:dio/dio.dart';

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

  /// Fetches `/app-version` and fails open (`upToDate`) if offline or invalid.
  Future<UpdateCheckResult> checkForAndroidUpdate({
    required int currentBuildNumber,
    String? rolloutSeed,
    String path = '/app-version',
  }) async {
    try {
      final response = await dio.get<Object?>(
        path,
        options: Options(
          receiveTimeout: const Duration(seconds: 6),
          sendTimeout: const Duration(seconds: 6),
        ),
      );

      final data = response.data;
      if (data is! Map<Object?, Object?>) {
        return UpdateCheckResult.upToDate;
      }

      final manifest = AppUpdateManifest.fromJson(
        data.map((key, value) => MapEntry(key.toString(), value)),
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
}
