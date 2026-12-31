/// Controls which label is emphasized inside each period card/cell.
enum TimetableViewMode {
  /// Teacher personal schedule: emphasizes Class & Section.
  teacher,

  /// Student / Parent class schedule: emphasizes Teacher Name.
  classView,
}

class TimetablePeriod {
  const TimetablePeriod({
    required this.periodId,
    required this.periodNo,
    this.label = '',
    this.startTime = '',
    this.endTime = '',
    this.isBreak = false,
    this.isActive = true,
    this.sortOrder = 0,
  });

  final int periodId;
  final int periodNo;
  final String label;
  final String startTime;
  final String endTime;
  final bool isBreak;
  final bool isActive;
  final int sortOrder;

  String get displayLabel {
    final trimmed = label.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return isBreak ? 'Break' : 'P$periodNo';
  }

  String get compactLabel {
    final trimmed = label.trim();
    if (isBreak) {
      if (trimmed.toLowerCase().contains('lunch')) return 'Lunch';
      if (trimmed.toLowerCase().contains('short')) return 'Break';
      return trimmed.isNotEmpty ? trimmed : 'Break';
    }
    if (trimmed.isNotEmpty && trimmed.length <= 8) return trimmed;
    return 'P$periodNo';
  }

  String get timeRange {
    if (startTime.isEmpty && endTime.isEmpty) return '';
    if (startTime.isEmpty) return endTime;
    if (endTime.isEmpty) return startTime;
    return '$startTime–$endTime';
  }

  int? get startMinutes => _parseMinutes(startTime);
  int? get endMinutes => _parseMinutes(endTime);

  int? get durationMinutes {
    final s = startMinutes;
    final e = endMinutes;
    if (s == null || e == null || e <= s) return null;
    return e - s;
  }

  bool isNowAt(DateTime now) {
    final s = startMinutes;
    final e = endMinutes;
    if (s == null || e == null || e <= s) return false;
    final cur = now.hour * 60 + now.minute;
    return cur >= s && cur < e;
  }

  bool isPastAt(DateTime now) {
    final e = endMinutes;
    if (e == null) return false;
    final cur = now.hour * 60 + now.minute;
    return cur >= e;
  }

  int remainingMinutesAt(DateTime now) {
    final e = endMinutes;
    if (e == null) return 0;
    final cur = now.hour * 60 + now.minute;
    return (e - cur).clamp(0, 999);
  }

  double elapsedFractionAt(DateTime now) {
    final s = startMinutes;
    final e = endMinutes;
    if (s == null || e == null || e <= s) return 0;
    final cur = now.hour * 60 + now.minute;
    return ((cur - s) / (e - s)).clamp(0.0, 1.0);
  }

  factory TimetablePeriod.fromJson(Map<String, dynamic> json) =>
      TimetablePeriod(
        periodId: _toInt(json['periodId'] ?? json['PeriodId']),
        periodNo: _toInt(json['periodNo'] ?? json['PeriodNo']),
        label: (json['label'] ?? json['Label'] ?? '').toString(),
        startTime: _normalizeTime(json['startTime'] ?? json['StartTime']),
        endTime: _normalizeTime(json['endTime'] ?? json['EndTime']),
        isBreak: (json['isBreak'] ?? json['IsBreak']) == true,
        isActive: (json['isActive'] ?? json['IsActive']) != false,
        sortOrder: _toInt(json['sortOrder'] ?? json['SortOrder']),
      );
}

class TimetableEntry {
  const TimetableEntry({
    required this.entryId,
    required this.classId,
    required this.sectionId,
    this.className = '',
    this.sectionName = '',
    required this.dayOfWeek,
    this.dayName = '',
    required this.periodId,
    required this.periodNo,
    this.periodLabel = '',
    this.startTime = '',
    this.endTime = '',
    this.isBreak = false,
    this.subjectId,
    this.subjectName = '',
    this.subjectCode = '',
    this.teacherId,
    this.teacherName = '',
    this.roomNo,
    this.roomName,
    this.roomCode,
    this.entryType = 'REGULAR',
    this.isLocked = false,
    this.notes,
  });

  final int entryId;
  final int classId;
  final int sectionId;
  final String className;
  final String sectionName;
  final int dayOfWeek;
  final String dayName;
  final int periodId;
  final int periodNo;
  final String periodLabel;
  final String startTime;
  final String endTime;
  final bool isBreak;
  final int? subjectId;
  final String subjectName;
  final String subjectCode;
  final int? teacherId;
  final String teacherName;
  final String? roomNo;
  final String? roomName;
  final String? roomCode;
  final String entryType;
  final bool isLocked;
  final String? notes;

  String get classLabel =>
      sectionName.trim().isNotEmpty ? '$className - $sectionName' : className;

  String get compactClassLabel {
    final cls = className
        .replaceAll(RegExp(r'^grade\s*', caseSensitive: false), 'G')
        .replaceAll(RegExp(r'^class\s*', caseSensitive: false), 'C')
        .trim();
    final sec = sectionName
        .replaceAll(RegExp(r'^section\s*', caseSensitive: false), '')
        .trim();
    if (cls.isEmpty) return sec;
    if (sec.isEmpty) return cls;
    return '$cls-$sec';
  }

  String get shortSubjectCode {
    final code = subjectCode.trim();
    if (code.isNotEmpty) return code.toUpperCase();
    final name = subjectName.trim();
    if (name.isEmpty) return 'SUB';
    return name.length <= 4
        ? name.toUpperCase()
        : name.substring(0, 3).toUpperCase();
  }

  String get roomLabel {
    final rc = roomCode?.trim() ?? '';
    if (rc.isNotEmpty) return rc;
    final rn = roomName?.trim() ?? '';
    if (rn.isNotEmpty) return rn;
    return roomNo?.trim() ?? '';
  }

  bool get hasSpecialType {
    final t = entryType.trim().toUpperCase();
    return t.isNotEmpty && t != 'REGULAR';
  }

  String secondaryLabelFor(TimetableViewMode mode) {
    if (mode == TimetableViewMode.classView) {
      if (teacherName.trim().isNotEmpty) return teacherName.trim();
      return classLabel;
    }
    return classLabel;
  }

  String compactSecondaryFor(TimetableViewMode mode) {
    if (mode == TimetableViewMode.classView) {
      final t = teacherName.trim();
      if (t.isNotEmpty) return t;
    }
    return compactClassLabel;
  }

  String get timeRange {
    if (startTime.isEmpty && endTime.isEmpty) return '';
    if (startTime.isEmpty) return endTime;
    if (endTime.isEmpty) return startTime;
    return '$startTime–$endTime';
  }

  factory TimetableEntry.fromJson(Map<String, dynamic> json) => TimetableEntry(
        entryId: _toInt(json['entryId'] ?? json['EntryId']),
        classId: _toInt(json['classId'] ?? json['ClassId']),
        sectionId: _toInt(json['sectionId'] ?? json['SectionId']),
        className: (json['className'] ?? json['ClassName'] ?? '').toString(),
        sectionName:
            (json['sectionName'] ?? json['SectionName'] ?? '').toString(),
        dayOfWeek: _toInt(json['dayOfWeek'] ?? json['DayOfWeek']),
        dayName: (json['dayName'] ?? json['DayName'] ?? '').toString(),
        periodId: _toInt(json['periodId'] ?? json['PeriodId']),
        periodNo: _toInt(json['periodNo'] ?? json['PeriodNo']),
        periodLabel:
            (json['periodLabel'] ?? json['PeriodLabel'] ?? '').toString(),
        startTime: _normalizeTime(json['startTime'] ?? json['StartTime']),
        endTime: _normalizeTime(json['endTime'] ?? json['EndTime']),
        isBreak: (json['isBreak'] ?? json['IsBreak']) == true,
        subjectId: _toNullableInt(json['subjectId'] ?? json['SubjectId']),
        subjectName:
            (json['subjectName'] ?? json['SubjectName'] ?? '').toString(),
        subjectCode:
            (json['subjectCode'] ?? json['SubjectCode'] ?? '').toString(),
        teacherId: _toNullableInt(json['teacherId'] ?? json['TeacherId']),
        teacherName:
            (json['teacherName'] ?? json['TeacherName'] ?? '').toString(),
        roomNo: _toNullableString(json['roomNo'] ?? json['RoomNo']),
        roomName: _toNullableString(json['roomName'] ?? json['RoomName']),
        roomCode: _toNullableString(json['roomCode'] ?? json['RoomCode']),
        entryType:
            (json['entryType'] ?? json['EntryType'] ?? 'REGULAR').toString(),
        isLocked: (json['isLocked'] ?? json['IsLocked']) == true,
        notes: _toNullableString(json['notes'] ?? json['Notes']),
      );
}

class TimetableBundle {
  TimetableBundle({
    required this.periods,
    required this.entries,
    required this.mode,
  }) : _lookup = {
          for (final e in entries) _slotKey(e.dayOfWeek, e.periodId): e,
        };

  final List<TimetablePeriod> periods;
  final List<TimetableEntry> entries;
  final TimetableViewMode mode;
  final Map<String, TimetableEntry> _lookup;

  static String _slotKey(int dayOfWeek, int periodId) => '$dayOfWeek:$periodId';

  TimetableEntry? entryFor(int dayOfWeek, int periodId) =>
      _lookup[_slotKey(dayOfWeek, periodId)];

  /// Returns active bell periods sorted by sortOrder/periodNo.
  /// If the backend returns no period master rows yet but entries exist,
  /// derives rows strictly from those real entries (never mock data).
  List<TimetablePeriod> get effectivePeriods {
    final active = periods.where((p) => p.isActive).toList()
      ..sort((a, b) {
        final cmp = a.sortOrder.compareTo(b.sortOrder);
        return cmp != 0 ? cmp : a.periodNo.compareTo(b.periodNo);
      });
    if (active.isNotEmpty) return active;
    if (entries.isEmpty) return const [];

    final byId = <int, TimetablePeriod>{};
    for (final e in entries) {
      byId.putIfAbsent(
        e.periodId,
        () => TimetablePeriod(
          periodId: e.periodId,
          periodNo: e.periodNo,
          label: e.periodLabel,
          startTime: e.startTime,
          endTime: e.endTime,
          isBreak: e.isBreak,
          sortOrder: e.periodNo,
        ),
      );
    }
    final derived = byId.values.toList()
      ..sort((a, b) => a.periodNo.compareTo(b.periodNo));
    return derived;
  }

  List<TimetablePeriod> get teachingPeriods =>
      effectivePeriods.where((p) => !p.isBreak).toList();

  int entryCountForDay(int dayOfWeek) =>
      entries.where((e) => e.dayOfWeek == dayOfWeek && !e.isBreak).length;

  int freeCountForDay(int dayOfWeek) {
    final total = teachingPeriods.length;
    if (total == 0) return 0;
    final used = entryCountForDay(dayOfWeek);
    return (total - used).clamp(0, total);
  }

  int completedTeachingCountForDay(int dayOfWeek, DateTime now) {
    if (now.weekday != dayOfWeek) return 0;
    return teachingPeriods.where((p) {
      final entry = entryFor(dayOfWeek, p.periodId);
      return entry != null && p.isPastAt(now);
    }).length;
  }

  int get totalWeeklySlots => teachingPeriods.length * 6;

  int get fillPercent {
    final total = totalWeeklySlots;
    if (total <= 0) return 0;
    return ((entries.where((e) => !e.isBreak).length / total) * 100)
        .round()
        .clamp(0, 100);
  }

  TimetablePeriod? currentPeriodAt(DateTime now) {
    if (now.weekday > 6) return null;
    for (final p in effectivePeriods) {
      if (p.isNowAt(now)) return p;
    }
    return null;
  }

  /// Distinct subjects present in the timetable for the highlight filter bar.
  List<({int? subjectId, String label})> get distinctSubjects {
    final seen = <String, ({int? subjectId, String label})>{};
    for (final e in entries) {
      if (e.isBreak) continue;
      final key = e.subjectId != null
          ? 'id:${e.subjectId}'
          : 'name:${e.subjectName.toLowerCase()}';
      if (!seen.containsKey(key)) {
        final label = e.shortSubjectCode.isNotEmpty && e.subjectName.isNotEmpty
            ? '${e.shortSubjectCode} · ${e.subjectName}'
            : (e.subjectName.isNotEmpty ? e.subjectName : e.shortSubjectCode);
        seen[key] = (subjectId: e.subjectId, label: label);
      }
    }
    final list = seen.values.toList()
      ..sort((a, b) => a.label.compareTo(b.label));
    return list;
  }

  bool get isEmpty => effectivePeriods.isEmpty && entries.isEmpty;
}

/// Identifier used by [classTimetableBundleProvider] for student/parent views.
typedef ClassTimetableKey = ({int classId, int sectionId});

int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

int? _toNullableInt(dynamic v) {
  if (v is num) return v.toInt();
  if (v == null) return null;
  return int.tryParse(v.toString());
}

String? _toNullableString(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

String _normalizeTime(dynamic v) {
  final raw = (v ?? '').toString().trim();
  if (raw.isEmpty) return '';
  // Trim seconds if backend sends "HH:mm:ss".
  final parts = raw.split(':');
  if (parts.length >= 2) {
    final hh = parts[0].padLeft(2, '0');
    final mm = parts[1].padLeft(2, '0');
    return '$hh:$mm';
  }
  return raw;
}

int? _parseMinutes(String time) {
  final parts = time.trim().split(':');
  if (parts.length < 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  return h * 60 + m;
}
