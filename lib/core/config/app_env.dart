import 'package:flutter/foundation.dart';

enum AppFlavor { dev, staging, prod }

class AppEnv {
  const AppEnv._({
    required this.flavor,
    required this.apiBaseUrl,
    required this.appName,
  });

  final AppFlavor flavor;
  final String apiBaseUrl;
  final String appName;

  static String get _devBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;
    if (kIsWeb) return 'http://localhost:5032/api';
    return 'http://10.0.2.2:5032/api';
  }

  /// Uses localhost on Web/desktop and 10.0.2.2 on Android emulator.
  static AppEnv get dev => AppEnv._(
        flavor: AppFlavor.dev,
        apiBaseUrl: _devBaseUrl,
        appName: 'Shama EduERP (Dev)',
      );

  static const AppEnv staging = AppEnv._(
    flavor: AppFlavor.staging,
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://staging-api.shamaeduerp.com/api',
    ),
    appName: 'Shama EduERP (Staging)',
  );

  static const AppEnv prod = AppEnv._(
    flavor: AppFlavor.prod,
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.shamaeduerp.com/api',
    ),
    appName: 'Shama EduERP',
  );
}
