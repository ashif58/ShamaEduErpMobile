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
import 'package:shama_eduerp_mobile/features/auth/presentation/screens/forgot_password_screen.dart';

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
      home: const ForgotPasswordScreen(),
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
    when(
      () => repo.requestPasswordResetOtp(
        schoolCode: any(named: 'schoolCode'),
        userIdentifier: any(named: 'userIdentifier'),
      ),
    ).thenAnswer((_) async {});
  });

  testWidgets('renders Forgot Password UI, validates, and sends OTP',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 849));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildHarness(repo, null));
    await tester.pumpAndSettle();

    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(
      find.text('Enter your details to receive a 6-digit OTP'),
      findsOneWidget,
    );
    expect(find.text('School Code *'), findsOneWidget);
    expect(find.text('Username or Email *'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Back to Login'), findsOneWidget);
    expect(find.text('Powered by Shama Edu ERP'), findsOneWidget);

    // Empty submit validation
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(find.text('School code is required.'), findsOneWidget);
    expect(find.text('Username or email is required.'), findsOneWidget);

    // Valid submit shows OTP sent banner
    await tester.enterText(find.byType(TextField).at(0), 'SHAMA001');
    await tester.enterText(find.byType(TextField).at(1), 'user@school.edu');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'OTP sent! Please check your registered email or mobile number.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders without overflow on small Android screen (360x640)',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildHarness(repo, null));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Send OTP'), findsOneWidget);
  });

  testWidgets('captures forgot password preview when CAPTURE_PATH is provided',
      (tester) async {
    const capturePath = String.fromEnvironment('CAPTURE_PATH');
    if (capturePath.isEmpty) return;

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(780, 1698);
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
