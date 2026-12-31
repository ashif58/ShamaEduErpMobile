class ClassRollCallStatus {
  const ClassRollCallStatus({
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
    this.classTeacherName,
    this.totalStudents = 0,
    this.markedStudents = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.lateCount = 0,
    this.halfDayCount = 0,
    this.leaveCount = 0,
    this.markedByName,
    this.markedAt,
  });

  final int classId;
  final String className;
  final int sectionId;
  final String sectionName;
  final String? classTeacherName;
  final int totalStudents;
  final int markedStudents;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int halfDayCount;
  final int leaveCount;
  final String? markedByName;
  final String? markedAt;

  bool get isMarked =>
      totalStudents > 0 ? markedStudents >= totalStudents : markedStudents > 0;

  double get attendancePercentage => totalStudents > 0
      ? ((presentCount + lateCount + (0.5 * halfDayCount)) / totalStudents) *
          100.0
      : 0.0;

  factory ClassRollCallStatus.fromJson(Map<String, dynamic> json) =>
      ClassRollCallStatus(
        classId: _toInt(json['classId'] ?? json['ClassId']),
        className: (json['className'] ?? json['ClassName'] ?? '').toString(),
        sectionId: _toInt(json['sectionId'] ?? json['SectionId']),
        sectionName:
            (json['sectionName'] ?? json['SectionName'] ?? '').toString(),
        classTeacherName:
            (json['classTeacherName'] ?? json['ClassTeacherName'])?.toString(),
        totalStudents: _toInt(json['totalStudents'] ?? json['TotalStudents']),
        markedStudents:
            _toInt(json['markedStudents'] ?? json['MarkedStudents']),
        presentCount: _toInt(json['presentCount'] ?? json['PresentCount']),
        absentCount: _toInt(json['absentCount'] ?? json['AbsentCount']),
        lateCount: _toInt(json['lateCount'] ?? json['LateCount']),
        halfDayCount: _toInt(json['halfDayCount'] ?? json['HalfDayCount']),
        leaveCount: _toInt(json['leaveCount'] ?? json['LeaveCount']),
        markedByName:
            (json['markedByName'] ?? json['MarkedByName'])?.toString(),
        markedAt: (json['markedAt'] ?? json['MarkedAt'])?.toString(),
      );
}

class DailyAttendanceOverviewModel {
  const DailyAttendanceOverviewModel({
    this.totalStudents = 0,
    this.markedStudents = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.lateCount = 0,
    this.halfDayCount = 0,
    this.leaveCount = 0,
    this.attendancePercentage = 0,
    this.classStatusList = const [],
    this.totalStaff = 0,
    this.staffPresent = 0,
    this.staffAbsent = 0,
    this.staffOnLeave = 0,
    this.staffLate = 0,
  });

  final int totalStudents;
  final int markedStudents;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int halfDayCount;
  final int leaveCount;
  final double attendancePercentage;
  final List<ClassRollCallStatus> classStatusList;

  final int totalStaff;
  final int staffPresent;
  final int staffAbsent;
  final int staffOnLeave;
  final int staffLate;

  int get totalSections => classStatusList.length;
  int get completedSections => classStatusList.where((c) => c.isMarked).length;
  int get pendingSections =>
      classStatusList.where((c) => !c.isMarked).length;

  factory DailyAttendanceOverviewModel.fromJson(Map<String, dynamic> json) {
    final rawClasses =
        json['classStatusList'] ?? json['ClassStatusList'] ?? const <dynamic>[];
    final classes = <ClassRollCallStatus>[];
    if (rawClasses is List) {
      for (final entry in rawClasses) {
        if (entry is Map<String, dynamic>) {
          classes.add(ClassRollCallStatus.fromJson(entry));
        }
      }
    }

    return DailyAttendanceOverviewModel(
      totalStudents: _toInt(json['totalStudents'] ?? json['TotalStudents']),
      markedStudents: _toInt(json['markedStudents'] ?? json['MarkedStudents']),
      presentCount: _toInt(json['presentCount'] ?? json['PresentCount']),
      absentCount: _toInt(json['absentCount'] ?? json['AbsentCount']),
      lateCount: _toInt(json['lateCount'] ?? json['LateCount']),
      halfDayCount: _toInt(json['halfDayCount'] ?? json['HalfDayCount']),
      leaveCount: _toInt(json['leaveCount'] ?? json['LeaveCount']),
      attendancePercentage:
          _toDouble(json['attendancePercentage'] ?? json['AttendancePercentage']),
      classStatusList: classes,
      totalStaff: _toInt(json['totalStaff'] ?? json['TotalStaff']),
      staffPresent: _toInt(json['staffPresent'] ?? json['StaffPresent']),
      staffAbsent: _toInt(json['staffAbsent'] ?? json['StaffAbsent']),
      staffOnLeave: _toInt(json['staffOnLeave'] ?? json['StaffOnLeave']),
      staffLate: _toInt(json['staffLate'] ?? json['StaffLate']),
    );
  }
}

class AttendanceSheetStudent {
  const AttendanceSheetStudent({
    required this.studentId,
    required this.studentName,
    this.rollNo,
    this.admissionNo,
    this.status = 'Present',
    this.remarks,
    this.hasApprovedLeave = false,
    this.leaveTypeName,
  });

  final int studentId;
  final String studentName;
  final String? rollNo;
  final String? admissionNo;
  final String status;
  final String? remarks;
  final bool hasApprovedLeave;
  final String? leaveTypeName;

  AttendanceSheetStudent copyWith({
    String? status,
    String? remarks,
  }) =>
      AttendanceSheetStudent(
        studentId: studentId,
        studentName: studentName,
        rollNo: rollNo,
        admissionNo: admissionNo,
        status: status ?? this.status,
        remarks: remarks ?? this.remarks,
        hasApprovedLeave: hasApprovedLeave,
        leaveTypeName: leaveTypeName,
      );

  factory AttendanceSheetStudent.fromJson(Map<String, dynamic> json) {
    final marked = (json['status'] ??
            json['Status'] ??
            json['markedStatus'] ??
            json['MarkedStatus'] ??
            '')
        .toString()
        .trim();
    final hasLeave =
        (json['hasApprovedLeave'] ?? json['HasApprovedLeave']) == true;

    return AttendanceSheetStudent(
      studentId: _toInt(json['studentId'] ?? json['StudentId']),
      studentName:
          (json['studentName'] ?? json['StudentName'] ?? '').toString(),
      rollNo: (json['rollNo'] ?? json['RollNo'])?.toString(),
      admissionNo: (json['admissionNo'] ?? json['AdmissionNo'])?.toString(),
      status: marked.isNotEmpty ? marked : (hasLeave ? 'Leave' : 'Present'),
      remarks: (json['remarks'] ?? json['Remarks'])?.toString(),
      hasApprovedLeave: hasLeave,
      leaveTypeName:
          (json['leaveTypeName'] ?? json['LeaveTypeName'])?.toString(),
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double _toDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
