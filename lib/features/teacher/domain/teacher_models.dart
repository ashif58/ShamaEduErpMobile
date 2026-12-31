class TeacherClassSection {
  const TeacherClassSection({
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
    this.isClassTeacher = false,
    this.subjectIds = const [],
  });

  final int classId;
  final String className;
  final int sectionId;
  final String sectionName;
  final bool isClassTeacher;
  final List<int> subjectIds;

  String get displayLabel =>
      sectionName.trim().isNotEmpty ? '$className - $sectionName' : className;

  factory TeacherClassSection.fromJson(Map<String, dynamic> json) =>
      TeacherClassSection(
        classId: _toInt(json['classId'] ?? json['ClassId']),
        className: (json['className'] ?? json['ClassName'] ?? '').toString(),
        sectionId: _toInt(json['sectionId'] ?? json['SectionId']),
        sectionName:
            (json['sectionName'] ?? json['SectionName'] ?? '').toString(),
        isClassTeacher:
            (json['isClassTeacher'] ?? json['IsClassTeacher']) == true,
        subjectIds: _toIntList(json['subjectIds'] ?? json['SubjectIds']),
      );
}

class TeacherScope {
  const TeacherScope({
    required this.teacherId,
    required this.personId,
    this.isClassTeacher = false,
    this.classTeacherOfClassId,
    this.classTeacherOfSectionId,
    this.classTeacherClassName,
    this.classTeacherSectionName,
    this.authorizedClassSections = const [],
  });

  final int teacherId;
  final int personId;
  final bool isClassTeacher;
  final int? classTeacherOfClassId;
  final int? classTeacherOfSectionId;
  final String? classTeacherClassName;
  final String? classTeacherSectionName;
  final List<TeacherClassSection> authorizedClassSections;

  String get classTeacherLabel {
    final c = classTeacherClassName?.trim() ?? '';
    final s = classTeacherSectionName?.trim() ?? '';
    if (c.isNotEmpty && s.isNotEmpty) return '$c - $s';
    return c;
  }

  factory TeacherScope.fromJson(Map<String, dynamic> json) {
    final rawList = json['authorizedClassSections'] ??
        json['AuthorizedClassSections'] ??
        const <dynamic>[];
    final sections = <TeacherClassSection>[];
    if (rawList is List) {
      for (final entry in rawList) {
        if (entry is Map<String, dynamic>) {
          sections.add(TeacherClassSection.fromJson(entry));
        }
      }
    }

    return TeacherScope(
      teacherId: _toInt(json['teacherId'] ?? json['TeacherId']),
      personId: _toInt(json['personId'] ?? json['PersonId']),
      isClassTeacher:
          (json['isClassTeacher'] ?? json['IsClassTeacher']) == true,
      classTeacherOfClassId: _toNullableInt(
        json['classTeacherOfClassId'] ?? json['ClassTeacherOfClassId'],
      ),
      classTeacherOfSectionId: _toNullableInt(
        json['classTeacherOfSectionId'] ?? json['ClassTeacherOfSectionId'],
      ),
      classTeacherClassName:
          (json['classTeacherClassName'] ?? json['ClassTeacherClassName'])
              ?.toString(),
      classTeacherSectionName:
          (json['classTeacherSectionName'] ?? json['ClassTeacherSectionName'])
              ?.toString(),
      authorizedClassSections: sections,
    );
  }
}

class SubjectItem {
  const SubjectItem({
    required this.subjectId,
    required this.name,
    this.code = '',
  });

  final int subjectId;
  final String name;
  final String code;

  factory SubjectItem.fromJson(Map<String, dynamic> json) => SubjectItem(
        subjectId: _toInt(json['subjectId'] ?? json['SubjectId']),
        name: (json['name'] ?? json['Name'] ?? '').toString(),
        code: (json['code'] ?? json['Code'] ?? '').toString(),
      );
}

class ClassTeacherAttendanceKpi {
  const ClassTeacherAttendanceKpi({
    this.totalStudents = 0,
    this.present = 0,
    this.absent = 0,
    this.late = 0,
    this.presentPct = 0,
  });

  final int totalStudents;
  final int present;
  final int absent;
  final int late;
  final double presentPct;

  bool get isMarked => (present + absent + late) > 0;

  factory ClassTeacherAttendanceKpi.fromJson(Map<String, dynamic> json) =>
      ClassTeacherAttendanceKpi(
        totalStudents: _toInt(json['totalStudents'] ?? json['TotalStudents']),
        present: _toInt(json['present'] ?? json['Present']),
        absent: _toInt(json['absent'] ?? json['Absent']),
        late: _toInt(json['late'] ?? json['Late']),
        presentPct: _toDouble(json['presentPct'] ?? json['PresentPct']),
      );
}

class ClassTeacherUpcomingExam {
  const ClassTeacherUpcomingExam({
    required this.examId,
    required this.examName,
    this.examDate = '',
    this.subjectName = '',
  });

  final int examId;
  final String examName;
  final String examDate;
  final String subjectName;

  factory ClassTeacherUpcomingExam.fromJson(Map<String, dynamic> json) =>
      ClassTeacherUpcomingExam(
        examId: _toInt(json['examId'] ?? json['ExamId']),
        examName: (json['examName'] ?? json['ExamName'] ?? '').toString(),
        examDate: (json['examDate'] ?? json['ExamDate'] ?? '').toString(),
        subjectName:
            (json['subjectName'] ?? json['SubjectName'] ?? '').toString(),
      );
}

class ClassTeacherDashboardData {
  const ClassTeacherDashboardData({
    this.attendanceToday = const ClassTeacherAttendanceKpi(),
    this.upcomingExams = const [],
    this.defaultersCount = 0,
  });

  final ClassTeacherAttendanceKpi attendanceToday;
  final List<ClassTeacherUpcomingExam> upcomingExams;
  final int defaultersCount;

  factory ClassTeacherDashboardData.fromJson(Map<String, dynamic> json) {
    final attRaw = json['attendanceToday'] ?? json['AttendanceToday'];
    final examsRaw =
        json['upcomingExams'] ?? json['UpcomingExams'] ?? const <dynamic>[];
    final defaultersRaw =
        json['feeDefaulters'] ?? json['FeeDefaulters'] ?? const <dynamic>[];

    final exams = <ClassTeacherUpcomingExam>[];
    if (examsRaw is List) {
      for (final e in examsRaw) {
        if (e is Map<String, dynamic>) {
          exams.add(ClassTeacherUpcomingExam.fromJson(e));
        }
      }
    }

    return ClassTeacherDashboardData(
      attendanceToday: attRaw is Map<String, dynamic>
          ? ClassTeacherAttendanceKpi.fromJson(attRaw)
          : const ClassTeacherAttendanceKpi(),
      upcomingExams: exams,
      defaultersCount: defaultersRaw is List ? defaultersRaw.length : 0,
    );
  }
}

int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

int? _toNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

List<int> _toIntList(dynamic v) {
  if (v is! List) return const [];
  return [for (final item in v) _toInt(item)];
}
