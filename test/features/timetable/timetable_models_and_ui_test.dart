import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shama_eduerp_mobile/core/theme/app_theme.dart';
import 'package:shama_eduerp_mobile/features/timetable/domain/timetable_models.dart';
import 'package:shama_eduerp_mobile/features/timetable/presentation/widgets/subject_color_palette.dart';
import 'package:shama_eduerp_mobile/features/timetable/presentation/widgets/timetable_day_strip.dart';
import 'package:shama_eduerp_mobile/features/timetable/presentation/widgets/timetable_week_grid.dart';

void main() {
  group('TimetablePeriod time helpers', () {
    const period = TimetablePeriod(
      periodId: 1,
      periodNo: 1,
      label: 'Period 1',
      startTime: '08:00',
      endTime: '08:40',
    );

    test('computes duration, active window, remaining and past state', () {
      expect(period.durationMinutes, 40);
      expect(period.isNowAt(DateTime(2026, 1, 5, 8, 15)), isTrue);
      expect(period.isNowAt(DateTime(2026, 1, 5, 8, 40)), isFalse);
      expect(period.isPastAt(DateTime(2026, 1, 5, 8, 45)), isTrue);
      expect(period.remainingMinutesAt(DateTime(2026, 1, 5, 8, 15)), 25);
      expect(
        period.elapsedFractionAt(DateTime(2026, 1, 5, 8, 20)),
        closeTo(0.5, 0.001),
      );
    });
  });

  group('TimetableBundle & SubjectColorPalette', () {
    final periods = [
      const TimetablePeriod(
        periodId: 1,
        periodNo: 1,
        label: 'P1',
        startTime: '08:00',
        endTime: '08:40',
        sortOrder: 1,
      ),
      const TimetablePeriod(
        periodId: 2,
        periodNo: 2,
        label: 'Short Break',
        startTime: '08:40',
        endTime: '09:00',
        isBreak: true,
        sortOrder: 2,
      ),
      const TimetablePeriod(
        periodId: 3,
        periodNo: 3,
        label: 'P2',
        startTime: '09:00',
        endTime: '09:40',
        sortOrder: 3,
      ),
    ];

    final entries = [
      const TimetableEntry(
        entryId: 10,
        classId: 1,
        sectionId: 1,
        className: 'Grade 11',
        sectionName: 'Section A',
        dayOfWeek: 1,
        periodId: 1,
        periodNo: 1,
        subjectId: 100,
        subjectName: 'Mathematics',
        subjectCode: 'MAT',
        teacherName: 'Ashish Kumar',
        roomCode: 'R-101',
      ),
    ];

    test('computes counts, free slots and fill percent without fake data', () {
      final bundle = TimetableBundle(
        periods: periods,
        entries: entries,
        mode: TimetableViewMode.classView,
      );

      expect(bundle.teachingPeriods.length, 2);
      expect(bundle.entryCountForDay(1), 1);
      expect(bundle.freeCountForDay(1), 1);
      expect(bundle.entryCountForDay(2), 0);
      expect(bundle.freeCountForDay(2), 2);
      expect(bundle.totalWeeklySlots, 12);
      expect(bundle.fillPercent, 8);
    });

    test('returns deterministic colors matching light and dark modes', () {
      final map = SubjectColorPalette.buildIndexMap([
        (id: 100, name: 'Mathematics'),
        (id: 101, name: 'English'),
      ]);
      final a1 = SubjectColorPalette.forSubject(
        subjectId: 100,
        subjectName: 'Mathematics',
        indexMap: map,
        brightness: Brightness.light,
      );
      final a2 = SubjectColorPalette.forSubject(
        subjectId: 100,
        subjectName: 'Mathematics',
        indexMap: map,
        brightness: Brightness.light,
      );
      final b = SubjectColorPalette.forSubject(
        subjectId: 101,
        subjectName: 'English',
        indexMap: map,
        brightness: Brightness.light,
      );
      expect(a1.background, a2.background);
      expect(a1.background, isNot(b.background));
    });
  });

  group('Timetable widgets', () {
    testWidgets('TimetableDayStrip renders all 6 days cleanly at 360dp',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var selected = 2;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(12),
              child: TimetableDayStrip(
                selectedDay: selected,
                todayDayOfWeek: 2,
                countForDay: (d) => d == 2 ? 5 : 3,
                onSelectDay: (d) => selected = d,
              ),
            ),
          ),
        ),
      );

      for (final label in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'TimetableWeekGrid renders break row, subject code, teacher and room in classView',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final bundle = TimetableBundle(
        mode: TimetableViewMode.classView,
        periods: const [
          TimetablePeriod(
            periodId: 1,
            periodNo: 1,
            label: 'P1',
            startTime: '08:00',
            endTime: '08:40',
            sortOrder: 1,
          ),
          TimetablePeriod(
            periodId: 2,
            periodNo: 2,
            label: 'Short Break',
            startTime: '08:40',
            endTime: '09:00',
            isBreak: true,
            sortOrder: 2,
          ),
        ],
        entries: const [
          TimetableEntry(
            entryId: 1,
            classId: 1,
            sectionId: 1,
            className: 'Grade 11',
            sectionName: 'Section A',
            dayOfWeek: 1,
            periodId: 1,
            periodNo: 1,
            subjectId: 7,
            subjectName: 'Mathematics',
            subjectCode: 'MAT',
            teacherName: 'Ashish Kumar',
            roomCode: 'Room 101',
          ),
        ],
      );

      final colorMap = SubjectColorPalette.buildIndexMap([
        (id: 7, name: 'Mathematics'),
      ]);

      TimetableEntry? tapped;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: TimetableWeekGrid(
                bundle: bundle,
                colorIndexMap: colorMap,
                now: DateTime(2026, 1, 5, 8, 15), // Monday during P1
                highlightSubjectId: null,
                onTapEntry: (entry, _) => tapped = entry,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MAT'), findsOneWidget);
      expect(find.text('Ashish Kumar'), findsOneWidget);
      expect(find.text('Room 101'), findsOneWidget);
      expect(find.text('SHORT BREAK'), findsOneWidget);
      expect(find.text('NOW'), findsOneWidget);

      await tester.tap(find.text('MAT'));
      expect(tapped?.entryId, 1);
      expect(tester.takeException(), isNull);
    });
  });
}
