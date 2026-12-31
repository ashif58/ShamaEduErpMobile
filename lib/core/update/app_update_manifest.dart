enum UpdateDistributionMode {
  directApk,
  playStore;

  static UpdateDistributionMode fromJson(String? value) {
    if (value == 'play_store') {
      return UpdateDistributionMode.playStore;
    }
    return UpdateDistributionMode.directApk;
  }
}

class AndroidUpdateInfo {
  const AndroidUpdateInfo({
    required this.latestVersion,
    required this.latestBuildNumber,
    required this.minSupportedBuildNumber,
    required this.distributionMode,
    required this.downloadUrl,
    required this.playStoreUrl,
    required this.sha256,
    required this.fileSizeBytes,
    required this.releaseNotes,
    required this.rolloutPercentage,
  });

  final String latestVersion;
  final int latestBuildNumber;
  final int minSupportedBuildNumber;
  final UpdateDistributionMode distributionMode;
  final String downloadUrl;
  final String playStoreUrl;
  final String sha256;
  final int fileSizeBytes;
  final String releaseNotes;
  final int rolloutPercentage;

  factory AndroidUpdateInfo.fromJson(Map<String, Object?> json) {
    return AndroidUpdateInfo(
      latestVersion: (json['latestVersion'] as String?) ?? '',
      latestBuildNumber: (json['latestBuildNumber'] as num?)?.toInt() ?? 0,
      minSupportedBuildNumber:
          (json['minSupportedBuildNumber'] as num?)?.toInt() ?? 0,
      distributionMode: UpdateDistributionMode.fromJson(
        json['distributionMode'] as String?,
      ),
      downloadUrl: (json['downloadUrl'] as String?) ?? '',
      playStoreUrl: (json['playStoreUrl'] as String?) ?? '',
      sha256: (json['sha256'] as String?) ?? '',
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
      releaseNotes: (json['releaseNotes'] as String?) ?? '',
      rolloutPercentage:
          ((json['rolloutPercentage'] as num?)?.toInt() ?? 100).clamp(0, 100),
    );
  }
}

class AppUpdateManifest {
  const AppUpdateManifest({
    required this.schemaVersion,
    required this.updatedAt,
    this.android,
  });

  final int schemaVersion;
  final DateTime? updatedAt;
  final AndroidUpdateInfo? android;

  factory AppUpdateManifest.fromJson(Map<String, Object?> json) {
    final androidRaw = json['android'];
    final updatedAtRaw = json['updatedAt'] as String?;

    return AppUpdateManifest(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      updatedAt: updatedAtRaw != null ? DateTime.tryParse(updatedAtRaw) : null,
      android: androidRaw is Map<Object?, Object?>
          ? AndroidUpdateInfo.fromJson(
              androidRaw.map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            )
          : null,
    );
  }
}
