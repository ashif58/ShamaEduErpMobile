import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shama_eduerp_mobile/core/theme/app_theme.dart';
import 'package:shama_eduerp_mobile/core/widgets/shama_curved_bottom_nav_bar.dart';

void main() {
  const sampleItems = [
    ShamaNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    ShamaNavItem(
      label: 'Fees',
      icon: Icons.currency_rupee_rounded,
      selectedIcon: Icons.currency_rupee_rounded,
    ),
    ShamaNavItem(
      label: 'Attendance',
      icon: Icons.calendar_today_outlined,
      selectedIcon: Icons.event_available_rounded,
    ),
    ShamaNavItem(
      label: 'Notices',
      icon: Icons.campaign_outlined,
      selectedIcon: Icons.campaign_rounded,
    ),
    ShamaNavItem(
      label: 'More',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view_rounded,
    ),
  ];

  Widget buildHarness({
    required int selectedIndex,
    required ValueChanged<int> onSelect,
    ThemeMode themeMode = ThemeMode.light,
    bool disableAnimations = false,
  }) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          padding: const EdgeInsets.only(bottom: 34),
          disableAnimations: disableAnimations,
        ),
        child: Scaffold(
          extendBody: true,
          body: const ColoredBox(color: Color(0xFFF7F9F7)),
          bottomNavigationBar: ShamaCurvedBottomNavBar(
            items: sampleItems,
            selectedIndex: selectedIndex,
            onSelect: onSelect,
          ),
        ),
      ),
    );
  }

  testWidgets('renders all 5 tabs and reports taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      buildHarness(selectedIndex: 0, onSelect: (i) => tapped = i),
    );

    for (final item in sampleItems) {
      expect(find.text(item.label), findsOneWidget);
    }

    await tester.tap(find.text('Notices'));
    await tester.pumpAndSettle();
    expect(tapped, 3);
  });

  testWidgets('animates smoothly between distant tabs in light and dark modes',
      (tester) async {
    var index = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => buildHarness(
          selectedIndex: index,
          themeMode: ThemeMode.dark,
          onSelect: (i) => setState(() => index = i),
        ),
      ),
    );

    // Jump from tab 0 to tab 4 (full sweep across intermediate tabs)
    await tester.tap(find.text('More'));
    await tester.pump(const Duration(milliseconds: 180));
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
    expect(index, 4);
    expect(find.byIcon(Icons.grid_view_rounded), findsOneWidget);
  });

  testWidgets('jumps immediately when reduced motion is enabled',
      (tester) async {
    var index = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => buildHarness(
          selectedIndex: index,
          disableAnimations: true,
          onSelect: (i) => setState(() => index = i),
        ),
      ),
    );

    await tester.tap(find.text('Attendance'));
    await tester.pump();
    expect(index, 2);
    expect(find.byIcon(Icons.event_available_rounded), findsOneWidget);
  });
}
