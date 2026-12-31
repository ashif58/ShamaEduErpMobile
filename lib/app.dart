import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/network/dio_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/update/app_update_gate.dart';

class ShamaEduErpApp extends ConsumerWidget {
  const ShamaEduErpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvProvider);
    final router = ref.watch(appRouterProvider);
    final themeState = ref.watch(themeControllerProvider);
    final tenantTheme = themeState.tenantTheme;

    return MaterialApp.router(
      title: env.appName,
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: (context, child) {
        final previewed = DevicePreview.appBuilder(context, child);
        return Directionality(
          textDirection: tenantTheme.textDirection,
          child: AppUpdateGate(
            navigatorKey: rootNavigatorKey,
            child: previewed,
          ),
        );
      },
      theme: AppTheme.light(tenantTheme: tenantTheme),
      darkTheme: AppTheme.dark(tenantTheme: tenantTheme),
      themeMode: themeState.themeMode,
      routerConfig: router,
    );
  }
}
