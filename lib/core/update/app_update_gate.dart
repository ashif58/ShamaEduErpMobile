import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_env.dart';
import '../network/dio_provider.dart';
import 'android_apk_installer.dart';
import 'app_update_dialog.dart';
import 'app_update_service.dart';

class AppUpdateGate extends ConsumerStatefulWidget {
  const AppUpdateGate({
    required this.navigatorKey,
    required this.child,
    super.key,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  ConsumerState<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends ConsumerState<AppUpdateGate>
    with WidgetsBindingObserver {
  static const String _lastCheckPrefKey = 'app_update_last_check_ms';
  static const Duration _resumeCheckInterval = Duration(hours: 6);

  final AndroidApkInstaller _installer = AndroidApkInstaller();
  late final AppUpdateService _updateService = AppUpdateService(dio: Dio());

  bool _isChecking = false;
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_installer.cleanupOldApks());
      unawaited(_checkForUpdate(force: true));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkForUpdate(force: false));
    }
  }

  Future<void> _checkForUpdate({required bool force}) async {
    if (!AndroidApkInstaller.isSupported) return;
    if (_isChecking || _isDialogOpen) return;

    final env = ref.read(appEnvProvider);
    if (env.flavor != AppFlavor.prod) return;

    _isChecking = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (!force) {
        final lastMs = prefs.getInt(_lastCheckPrefKey) ?? 0;
        if (nowMs - lastMs < _resumeCheckInterval.inMilliseconds) {
          return;
        }
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

      final result = await _updateService.checkForAndroidUpdate(
        currentBuildNumber: currentBuild,
      );
      await prefs.setInt(_lastCheckPrefKey, nowMs);

      final info = result.info;
      if (result.status == UpdateStatus.upToDate || info == null) return;

      final navContext = widget.navigatorKey.currentContext;
      if (navContext == null || !navContext.mounted) return;

      _isDialogOpen = true;
      await AppUpdateDialog.show(
        context: navContext,
        info: info,
        isForced: result.status == UpdateStatus.forcedUpdate,
        updateService: _updateService,
        installer: _installer,
      );
    } catch (_) {
      // Fail open so update check issues never block app usage.
    } finally {
      _isChecking = false;
      _isDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
