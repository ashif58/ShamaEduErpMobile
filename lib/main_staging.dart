import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_env.dart';
import 'core/network/dio_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [appEnvProvider.overrideWithValue(AppEnv.staging)],
      child: const ShamaEduErpApp(),
    ),
  );
}
