import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shama_eduerp_mobile/app.dart';

void main() {
  testWidgets('renders Shama Education ERP login screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ShamaEduErpApp()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
