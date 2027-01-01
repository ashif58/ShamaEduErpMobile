import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shama_eduerp_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:shama_eduerp_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:shama_eduerp_mobile/features/auth/presentation/screens/login_screen.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

Future<void> _loadRealTestFonts() async {
  const fontsDir = r'C:\src\flutter\bin\cache\artifacts\material_fonts';
  if (!Directory(fontsDir).existsSync()) return;

  Future<void> loadFont(String family, List<String> files) async {
    final loader = FontLoader(family);
    var loadedAny = false;
    for (final file in files) {
      final f = File('$fontsDir\\$file');
      if (f.existsSync()) {
        final bytes = f.readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
        loadedAny = true;
      }
    }
    if (loadedAny) await loader.load();
  }

  await loadFont('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]);
  await loadFont('MaterialIcons', ['materialicons-regular.otf']);
}

Widget _buildHarness(_MockAuthRepository repo, GlobalKey? repaintKey) {
  final screen = ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const LoginScreen(),
    ),
  );

  if (repaintKey == null) return screen;
  return RepaintBoundary(key: repaintKey, child: screen);
}

void main() {
  late _MockAuthRepository repo;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadRealTestFonts();
  });

  setUp(() {
    repo = _MockAuthRepository();
    when(() => repo.loadRememberedLogin()).thenAnswer(
      (_) async => (schoolCode: '', userId: '', rememberMe: true),
    );
  });

  testWidgets('displays required elements and handles interactions',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 849));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildHarness(repo, null));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Sign in to your school account'), findsOneWidget);
    expect(find.text('School Code *'), findsOneWidget);
    expect(find.text('Username *'), findsOneWidget);
    expect(find.text('Password *'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Powered by Shama Edu ERP'), findsOneWidget);

    // Validation on empty submit
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('School code is required.'), findsOneWidget);
    expect(find.text('Username is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    // Password visibility toggle
    final passwordField = find.byType(TextField).at(2);
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

    // Remember me toggle
    await tester.tap(find.text('Remember me'));
    await tester.pumpAndSettle();
  });

  testWidgets('renders without overflow on small Android screen (360x640)',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildHarness(repo, null));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('captures login screen preview when CAPTURE_PATH is provided',
      (tester) async {
    const capturePath = String.fromEnvironment('CAPTURE_PATH');
    if (capturePath.isEmpty) return;

    await _loadRealTestFonts();
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(780, 1698); // 390x849 @ 2x
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(_buildHarness(repo, boundaryKey));
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(Image));
      await precacheImage(
        const AssetImage('assets/images/classroom_illustration.png'),
        ctx,
      );
    });
    await tester.pumpAndSettle();

    final boundary =
        boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image =
        await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
    final bytes = await tester
        .runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
    File(capturePath).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
