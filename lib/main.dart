import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_env.dart';
import 'core/network/dio_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      defaultDevice: Devices.android.samsungGalaxyS20,
      builder: (context) => ProviderScope(
        overrides: [appEnvProvider.overrideWithValue(AppEnv.dev)],
        child: const ShamaEduErpApp(),
      ),
    ),
  );
}
