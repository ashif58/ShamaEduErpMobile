/// Matches `PlatformBroadcast` returned by `GET api/platform/active-broadcasts`.
class PlatformBroadcast {
  const PlatformBroadcast({
    required this.broadcastId,
    required this.title,
    required this.message,
    required this.severity,
    required this.isDismissible,
    this.startsAtUtc,
    this.expiresAtUtc,
  });

  final String broadcastId;
  final String title;
  final String message;
  final String severity;
  final bool isDismissible;
  final DateTime? startsAtUtc;
  final DateTime? expiresAtUtc;

  factory PlatformBroadcast.fromJson(Map<String, dynamic> json) {
    return PlatformBroadcast(
      broadcastId:
          (json['broadcastId'] ?? json['BroadcastId'] ?? '').toString(),
      title: (json['title'] ?? json['Title'] ?? 'Announcement').toString(),
      message: (json['message'] ?? json['Message'] ?? '').toString(),
      severity: (json['severity'] ?? json['Severity'] ?? 'info')
          .toString()
          .toLowerCase(),
      isDismissible: (json['isDismissible'] ?? json['IsDismissible']) != false,
      startsAtUtc: _parseUtc(json['startsAtUtc'] ?? json['StartsAtUtc']),
      expiresAtUtc: _parseUtc(json['expiresAtUtc'] ?? json['ExpiresAtUtc']),
    );
  }

  static DateTime? _parseUtc(dynamic raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;
    return parsed.isUtc ? parsed : parsed.toUtc();
  }
}

/// Matches `PlatformMaintenanceState` returned by `GET api/platform/status`.
class PlatformMaintenanceState {
  const PlatformMaintenanceState({
    this.isEnabled = false,
    this.noticeMessage = '',
    this.estimatedEndTimeUtc,
  });

  final bool isEnabled;
  final String noticeMessage;
  final DateTime? estimatedEndTimeUtc;

  factory PlatformMaintenanceState.fromJson(Map<String, dynamic> json) {
    final rawEnd = json['estimatedEndTimeUtc'] ?? json['EstimatedEndTimeUtc'];
    return PlatformMaintenanceState(
      isEnabled: (json['isEnabled'] ?? json['IsEnabled']) == true,
      noticeMessage:
          (json['noticeMessage'] ?? json['NoticeMessage'] ?? '').toString(),
      estimatedEndTimeUtc:
          rawEnd is String ? DateTime.tryParse(rawEnd)?.toUtc() : null,
    );
  }
}
