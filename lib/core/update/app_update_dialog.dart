import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'android_apk_installer.dart';
import 'app_update_manifest.dart';
import 'app_update_service.dart';

enum _DialogStage {
  idle,
  needsPermission,
  downloading,
  verifying,
  error,
}

class AppUpdateDialog extends StatefulWidget {
  const AppUpdateDialog({
    required this.info,
    required this.isForced,
    required this.updateService,
    required this.installer,
    super.key,
  });

  final AndroidUpdateInfo info;
  final bool isForced;
  final AppUpdateService updateService;
  final AndroidApkInstaller installer;

  static Future<void> show({
    required BuildContext context,
    required AndroidUpdateInfo info,
    required bool isForced,
    required AppUpdateService updateService,
    required AndroidApkInstaller installer,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: !isForced,
      builder: (_) => AppUpdateDialog(
        info: info,
        isForced: isForced,
        updateService: updateService,
        installer: installer,
      ),
    );
  }

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog>
    with WidgetsBindingObserver {
  _DialogStage _stage = _DialogStage.idle;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _errorMessage;
  CancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _totalBytes = widget.info.fileSizeBytes;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelToken?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check install permission automatically when returning from Settings.
    if (state == AppLifecycleState.resumed &&
        _stage == _DialogStage.needsPermission) {
      unawaited(_continueAfterPermissionCheck());
    }
  }

  Future<void> _continueAfterPermissionCheck() async {
    final allowed = await widget.installer.canInstallPackages();
    if (!mounted) return;
    if (allowed) {
      await _startDownloadAndInstall();
    }
  }

  Future<void> _handleUpdatePressed() async {
    final allowed = await widget.installer.canInstallPackages();
    if (!mounted) return;

    if (!allowed) {
      setState(() {
        _stage = _DialogStage.needsPermission;
        _errorMessage = null;
      });
      return;
    }

    await _startDownloadAndInstall();
  }

  Future<void> _openPermissionSettings() async {
    try {
      await widget.installer.openInstallPermissionSettings();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stage = _DialogStage.error;
        _errorMessage =
            'Unable to open Android settings. Please enable "Install unknown apps" for Shama EduERP.';
      });
    }
  }

  Future<void> _startDownloadAndInstall() async {
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    setState(() {
      _stage = _DialogStage.downloading;
      _receivedBytes = 0;
      _totalBytes = widget.info.fileSizeBytes;
      _errorMessage = null;
    });

    try {
      final cacheDir = await widget.installer.getUpdatesCacheDir();
      final apkPath = await widget.updateService.downloadAndVerifyApk(
        info: widget.info,
        targetDirectory: cacheDir,
        cancelToken: cancelToken,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _receivedBytes = received;
            if (total > 0) {
              _totalBytes = total;
            }
            if (total > 0 && received >= total) {
              _stage = _DialogStage.verifying;
            }
          });
        },
      );

      if (!mounted) return;
      await widget.installer.installApk(apkPath);

      if (!widget.isForced && mounted) {
        Navigator.of(context).pop();
      } else if (mounted) {
        setState(() {
          _stage = _DialogStage.idle;
        });
      }
    } on DioException catch (e) {
      if (CancelToken.isCancel(e) || !mounted) return;
      setState(() {
        _stage = _DialogStage.error;
        _errorMessage =
            'Download failed. Please check your internet connection and retry.';
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _DialogStage.error;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stage = _DialogStage.error;
        _errorMessage = 'Could not launch the installer. Please try again.';
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final versionLabel = 'v${widget.info.latestVersion}';
    final progress = (_totalBytes > 0 && _receivedBytes > 0)
        ? (_receivedBytes / _totalBytes).clamp(0.0, 1.0)
        : null;
    final isBusy =
        _stage == _DialogStage.downloading || _stage == _DialogStage.verifying;

    return PopScope(
      canPop: !widget.isForced && !isBusy,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              widget.isForced
                  ? Icons.system_security_update_warning_rounded
                  : Icons.system_update_rounded,
              color: widget.isForced ? colorScheme.error : colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.isForced
                    ? 'Update Required ($versionLabel)'
                    : 'Update Available ($versionLabel)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.info.releaseNotes.isNotEmpty) ...[
              Text(
                widget.info.releaseNotes,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
            ],
            if (widget.info.fileSizeBytes > 0 &&
                _stage == _DialogStage.idle) ...[
              Text(
                'Download size: ${_formatBytes(widget.info.fileSizeBytes)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
            if (_stage == _DialogStage.needsPermission) ...[
              Text(
                'To install this update automatically, allow Shama EduERP to install app updates in Android Settings.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (_stage == _DialogStage.downloading ||
                _stage == _DialogStage.verifying) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text(
                _stage == _DialogStage.verifying
                    ? 'Verifying update integrity...'
                    : _totalBytes > 0
                        ? 'Downloading ${_formatBytes(_receivedBytes)} / ${_formatBytes(_totalBytes)}'
                        : 'Downloading update...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (_stage == _DialogStage.error && _errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
              ),
            ],
          ],
        ),
        actions: [
          if (!widget.isForced && !isBusy)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Later'),
            ),
          if (_stage == _DialogStage.needsPermission)
            FilledButton(
              onPressed: () => unawaited(_openPermissionSettings()),
              child: const Text('Allow & Continue'),
            )
          else if (_stage == _DialogStage.idle || _stage == _DialogStage.error)
            FilledButton(
              onPressed: () => unawaited(_handleUpdatePressed()),
              child: Text(
                _stage == _DialogStage.error ? 'Retry' : 'Update Now',
              ),
            ),
        ],
      ),
    );
  }
}
