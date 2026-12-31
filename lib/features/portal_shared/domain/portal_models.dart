int _asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

int? _asNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double _asDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0;
}

double? _asNullableDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

String _asString(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  return v.toString();
}

const _shortMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _formatDateLabel(dynamic v) {
  final raw = _asString(v);
  if (raw.isEmpty) return '';
  final dt = DateTime.tryParse(raw);
  if (dt == null) return raw.split('T').first;
  final day = dt.day.toString().padLeft(2, '0');
  return '$day ${_shortMonths[dt.month - 1]} ${dt.year}';
}

String _formatTimeLabel(dynamic v) {
  final raw = _asString(v).trim();
  if (raw.isEmpty) return '';
  final parts = raw.split(':');
  if (parts.length >= 2) {
    return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
  }
  return raw;
}

int _extractPeriodNo(Map<String, dynamic> j) {
  final explicit = _asInt(j['periodNo'] ?? j['period_no'] ?? j['periodNumber']);
  if (explicit > 0) return explicit;
  final name = _asString(j['periodName'] ?? j['period_name']);
  final match = RegExp(r'\d+').firstMatch(name);
  if (match != null) return int.tryParse(match.group(0)!) ?? 0;
  return 0;
}

bool _asBool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v?.toString().toLowerCase();
  return s == 'true' || s == '1';
}

class PortalAttendanceRecord {
  const PortalAttendanceRecord({
    required this.date,
    required this.status,
    this.remarks = '',
  });

  final String date; // YYYY-MM-DD
  final String status;
  final String remarks;

  factory PortalAttendanceRecord.fromJson(Map<String, dynamic> j) =>
      PortalAttendanceRecord(
        date: _formatDateLabel(j['attendanceDate'] ?? j['attendance_date']),
        status: _asString(j['status'], 'PRESENT'),
        remarks: _asString(j['remarks']),
      );
}

class PortalAttendanceSummary {
  const PortalAttendanceSummary({
    required this.month,
    required this.year,
    required this.totalWorkingDays,
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.halfDays,
    required this.leaveDays,
    required this.holidayDays,
    required this.attendancePct,
    required this.records,
  });

  final int month;
  final int year;
  final int totalWorkingDays;
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final int halfDays;
  final int leaveDays;
  final int holidayDays;
  final double? attendancePct;
  final List<PortalAttendanceRecord> records;

  factory PortalAttendanceSummary.fromJson(Map<String, dynamic> j) {
    final rawRecords = j['records'];
    final records = <PortalAttendanceRecord>[];
    if (rawRecords is List) {
      for (final e in rawRecords) {
        if (e is Map<String, dynamic>) {
          records.add(PortalAttendanceRecord.fromJson(e));
        }
      }
    }
    final total = _asInt(j['totalWorkingDays']);
    return PortalAttendanceSummary(
      month: _asInt(j['month']),
      year: _asInt(j['year']),
      totalWorkingDays: total,
      presentDays: _asInt(j['presentDays']),
      absentDays: _asInt(j['absentDays']),
      lateDays: _asInt(j['lateDays']),
      halfDays: _asInt(j['halfDays']),
      leaveDays: _asInt(j['leaveDays']),
      holidayDays: _asInt(j['holidayDays']),
      attendancePct:
          total > 0 ? _asNullableDouble(j['attendancePct']) : null,
      records: records,
    );
  }
}

class PortalFeeDue {
  const PortalFeeDue({
    required this.dueId,
    required this.feeHeadName,
    required this.totalAmount,
    required this.balanceAmount,
    required this.dueDate,
    required this.status,
    required this.isOverdue,
  });

  final int dueId;
  final String feeHeadName;
  final double totalAmount;
  final double balanceAmount;
  final String dueDate;
  final String status;
  final bool isOverdue;

  factory PortalFeeDue.fromJson(Map<String, dynamic> j) => PortalFeeDue(
        dueId: _asInt(j['dueId'] ?? j['due_id']),
        feeHeadName:
            _asString(j['feeHeadName'] ?? j['fee_head_name'], 'Fee Head'),
        totalAmount: _asDouble(j['totalAmount'] ?? j['total_amount']),
        balanceAmount: _asDouble(j['balanceAmount'] ?? j['balance_amount']),
        dueDate: _formatDateLabel(j['dueDate'] ?? j['due_date']),
        status: _asString(j['status'], 'DUE').toUpperCase(),
        isOverdue: _asBool(j['isOverdue'] ?? j['is_overdue']),
      );
}

class PortalFeeReceipt {
  const PortalFeeReceipt({
    required this.receiptId,
    required this.receiptNo,
    required this.paymentDate,
    required this.netAmount,
    required this.paymentMode,
    this.status = 'PAID',
  });

  final int receiptId;
  final String receiptNo;
  final String paymentDate;
  final double netAmount;
  final String paymentMode;
  final String status;

  factory PortalFeeReceipt.fromJson(Map<String, dynamic> j) => PortalFeeReceipt(
        receiptId: _asInt(j['receiptId'] ?? j['receipt_id']),
        receiptNo: _asString(j['receiptNo'] ?? j['receipt_no'], 'Receipt'),
        paymentDate: _formatDateLabel(j['paymentDate'] ?? j['payment_date']),
        netAmount: _asDouble(j['netAmount'] ?? j['net_amount']),
        paymentMode: _asString(j['paymentMode'] ?? j['payment_mode'], 'CASH'),
        status: _asString(j['status'], 'PAID').toUpperCase(),
      );
}

class PortalFeesSummary {
  const PortalFeesSummary({
    required this.totalPending,
    required this.totalOverdue,
    required this.dues,
    required this.receipts,
  });

  final double totalPending;
  final double totalOverdue;
  final List<PortalFeeDue> dues;
  final List<PortalFeeReceipt> receipts;

  factory PortalFeesSummary.fromJson(Map<String, dynamic> j) {
    final summary = j['summary'] is Map<String, dynamic>
        ? j['summary'] as Map<String, dynamic>
        : j;
    final rawDues = j['dues'];
    final rawReceipts = j['receipts'];
    final dues = rawDues is List
        ? rawDues
            .whereType<Map<String, dynamic>>()
            .map(PortalFeeDue.fromJson)
            .toList()
        : const <PortalFeeDue>[];
    final rawOverdue = _asDouble(summary['totalOverdue']);
    final computedOverdue = rawOverdue > 0
        ? rawOverdue
        : dues
            .where((d) => d.isOverdue)
            .fold<double>(0, (sum, d) => sum + d.balanceAmount);
    return PortalFeesSummary(
      totalPending: _asDouble(summary['totalPending']),
      totalOverdue: computedOverdue,
      dues: dues,
      receipts: rawReceipts is List
          ? rawReceipts
              .whereType<Map<String, dynamic>>()
              .map(PortalFeeReceipt.fromJson)
              .toList()
          : const [],
    );
  }
}

class PortalHomeworkItem {
  const PortalHomeworkItem({
    required this.homeworkId,
    required this.title,
    this.description = '',
    this.subjectName = '',
    this.teacherName = '',
    this.dueDate = '',
    this.status = 'PENDING',
    this.submissionText = '',
    this.attachmentUrl = '',
    this.remarks = '',
    this.grade = '',
  });

  final int homeworkId;
  final String title;
  final String description;
  final String subjectName;
  final String teacherName;
  final String dueDate;
  final String status;
  final String submissionText;
  final String attachmentUrl;
  final String remarks;
  final String grade;

  factory PortalHomeworkItem.fromJson(Map<String, dynamic> j) =>
      PortalHomeworkItem(
        homeworkId: _asInt(j['homeworkId'] ?? j['homework_id']),
        title: _asString(j['title'], 'Homework'),
        description: _asString(j['description']),
        subjectName: _asString(j['subjectName'] ?? j['subject_name']),
        teacherName: _asString(j['teacherName'] ?? j['teacher_name']),
        dueDate: _asString(j['dueDate'] ?? j['due_date']),
        status: _asString(
          j['submissionStatus'] ?? j['submission_status'] ?? j['status'],
          'PENDING',
        ).toUpperCase(),
        submissionText:
            _asString(j['submissionText'] ?? j['submission_text']),
        attachmentUrl: _asString(j['attachmentUrl'] ?? j['attachment_url']),
        remarks: _asString(j['remarks'] ?? j['teacherRemarks']),
        grade: _asString(j['grade']),
      );
}

class PortalTimetableEntry {
  const PortalTimetableEntry({
    required this.dayOfWeek,
    required this.periodNo,
    this.startTime = '',
    this.endTime = '',
    this.subjectName = '',
    this.teacherName = '',
    this.roomNo = '',
    this.isBreak = false,
  });

  final int dayOfWeek;
  final int periodNo;
  final String startTime;
  final String endTime;
  final String subjectName;
  final String teacherName;
  final String roomNo;
  final bool isBreak;

  factory PortalTimetableEntry.fromJson(Map<String, dynamic> j) =>
      PortalTimetableEntry(
        dayOfWeek: _asInt(j['dayOfWeek'] ?? j['day_of_week']),
        periodNo: _extractPeriodNo(j),
        startTime: _formatTimeLabel(j['startTime'] ?? j['start_time']),
        endTime: _formatTimeLabel(j['endTime'] ?? j['end_time']),
        subjectName: _asString(
          j['subjectName'] ?? j['subject_name'] ?? j['periodName'],
        ),
        teacherName: _asString(j['teacherName'] ?? j['teacher_name']),
        roomNo: _asString(j['roomNo'] ?? j['room_no'] ?? j['roomName']),
        isBreak: _asBool(j['isBreak'] ?? j['is_break']),
      );
}

class PortalTimetableData {
  const PortalTimetableData({
    required this.schedule,
    this.todayOverrides = const [],
  });

  final List<PortalTimetableEntry> schedule;
  final List<Map<String, dynamic>> todayOverrides;

  factory PortalTimetableData.fromJson(Map<String, dynamic> j) {
    final rawSchedule = j['schedule'];
    final rawOverrides = j['todayOverrides'];
    return PortalTimetableData(
      schedule: rawSchedule is List
          ? rawSchedule
              .whereType<Map<String, dynamic>>()
              .map(PortalTimetableEntry.fromJson)
              .toList()
          : const [],
      todayOverrides: rawOverrides is List
          ? rawOverrides.whereType<Map<String, dynamic>>().toList()
          : const [],
    );
  }
}

class PortalSubjectResult {
  const PortalSubjectResult({
    required this.subjectName,
    this.theoryMarks,
    this.practicalMarks,
    required this.totalMarks,
    required this.maxMarks,
    this.grade = '',
    this.isPassed = true,
  });

  final String subjectName;
  final double? theoryMarks;
  final double? practicalMarks;
  final double totalMarks;
  final double maxMarks;
  final String grade;
  final bool isPassed;

  factory PortalSubjectResult.fromJson(Map<String, dynamic> j) =>
      PortalSubjectResult(
        subjectName:
            _asString(j['subjectName'] ?? j['subject_name'], 'Subject'),
        theoryMarks: _asNullableDouble(j['theoryMarks']),
        practicalMarks: _asNullableDouble(j['practicalMarks']),
        totalMarks: _asDouble(j['totalMarks']),
        maxMarks: _asDouble(j['maxMarks']),
        grade: _asString(j['grade']),
        isPassed: _asBool(j['isPassed'] ?? j['is_pass'] ?? true),
      );
}

class PortalExamResult {
  const PortalExamResult({
    required this.resultId,
    required this.examId,
    required this.examName,
    this.academicYear = '',
    required this.totalMarksObtained,
    required this.totalMaxMarks,
    required this.percentage,
    this.grade = '',
    this.rankInClass,
    this.publishedAt = '',
    this.subjects = const [],
  });

  final int resultId;
  final int examId;
  final String examName;
  final String academicYear;
  final double totalMarksObtained;
  final double totalMaxMarks;
  final double percentage;
  final String grade;
  final int? rankInClass;
  final String publishedAt;
  final List<PortalSubjectResult> subjects;

  factory PortalExamResult.fromJson(Map<String, dynamic> j) {
    final rawSubjects = j['subjects'];
    return PortalExamResult(
      resultId: _asInt(j['resultId']),
      examId: _asInt(j['examId']),
      examName: _asString(j['examName'], 'Exam'),
      academicYear: _asString(j['academicYear']),
      totalMarksObtained: _asDouble(j['totalMarksObtained']),
      totalMaxMarks: _asDouble(j['totalMaxMarks']),
      percentage: _asDouble(j['percentage']),
      grade: _asString(j['grade']),
      rankInClass: _asNullableInt(j['rankInClass']),
      publishedAt: _asString(j['publishedAt']),
      subjects: rawSubjects is List
          ? rawSubjects
              .whereType<Map<String, dynamic>>()
              .map(PortalSubjectResult.fromJson)
              .toList()
          : const [],
    );
  }
}

class PortalNoticeItem {
  const PortalNoticeItem({
    required this.noticeId,
    required this.title,
    this.content = '',
    this.category = '',
    this.priority = 'NORMAL',
    this.publishDate = '',
  });

  final int noticeId;
  final String title;
  final String content;
  final String category;
  final String priority;
  final String publishDate;

  factory PortalNoticeItem.fromJson(Map<String, dynamic> j) => PortalNoticeItem(
        noticeId: _asInt(j['noticeId'] ?? j['notice_id']),
        title: _asString(j['title'], 'Notice'),
        content: _asString(j['content'] ?? j['body'] ?? j['message']),
        category: _asString(j['category'] ?? j['targetType']),
        priority: _asString(j['priority'], 'NORMAL').toUpperCase(),
        publishDate: _asString(j['publishDate'] ?? j['publish_date']),
      );
}

class PortalLeaveItem {
  const PortalLeaveItem({
    required this.leaveId,
    required this.startDate,
    required this.endDate,
    this.leaveType = 'CASUAL',
    this.reason = '',
    this.status = 'PENDING',
    this.reviewRemarks = '',
    this.reviewerName = '',
  });

  final int leaveId;
  final String startDate;
  final String endDate;
  final String leaveType;
  final String reason;
  final String status;
  final String reviewRemarks;
  final String reviewerName;

  factory PortalLeaveItem.fromJson(Map<String, dynamic> j) => PortalLeaveItem(
        leaveId: _asInt(j['leaveId'] ?? j['leave_id']),
        startDate: _formatDateLabel(j['startDate'] ?? j['start_date']),
        endDate: _formatDateLabel(j['endDate'] ?? j['end_date']),
        leaveType: _asString(j['leaveType'] ?? j['leave_type'], 'CASUAL')
            .toUpperCase(),
        reason: _asString(j['reason']),
        status: _asString(j['status'], 'PENDING').toUpperCase(),
        reviewRemarks: _asString(j['reviewRemarks'] ?? j['review_remarks']),
        reviewerName: _asString(j['reviewerName'] ?? j['reviewer_name']),
      );
}

class PortalHallTicketItem {
  const PortalHallTicketItem({
    required this.hallTicketId,
    required this.examName,
    this.seatNo = '',
    this.roomName = '',
    this.issuedAt = '',
    this.status = 'ISSUED',
  });

  final int hallTicketId;
  final String examName;
  final String seatNo;
  final String roomName;
  final String issuedAt;
  final String status;

  factory PortalHallTicketItem.fromJson(Map<String, dynamic> j) =>
      PortalHallTicketItem(
        hallTicketId: _asInt(j['hallTicketId'] ?? j['hall_ticket_id']),
        examName: _asString(j['examName'] ?? j['exam_name'], 'Exam'),
        seatNo: _asString(j['seatNo'] ?? j['seat_no'] ?? j['hallTicketNo']),
        roomName: _asString(j['roomName'] ?? j['room_name']),
        issuedAt: _asString(j['issuedAt'] ?? j['issued_at']),
        status: _asString(j['status'], 'ISSUED').toUpperCase(),
      );
}

class PortalProfile {
  const PortalProfile({
    required this.studentId,
    required this.fullName,
    this.admissionNo = '',
    this.rollNo = '',
    this.className = '',
    this.sectionName = '',
    this.academicYearCode = '',
    this.classTeacherName = '',
    this.classTeacherEmail = '',
  });

  final int studentId;
  final String fullName;
  final String admissionNo;
  final String rollNo;
  final String className;
  final String sectionName;
  final String academicYearCode;
  final String classTeacherName;
  final String classTeacherEmail;

  String get classLabel {
    final parts = [className.trim(), sectionName.trim()]
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Unassigned' : parts.join(' - ');
  }

  factory PortalProfile.fromJson(Map<String, dynamic> j) => PortalProfile(
        studentId: _asInt(j['studentId'] ?? j['student_id']),
        fullName: _asString(j['fullName'] ?? j['full_name'], 'Student'),
        admissionNo: _asString(j['admissionNo'] ?? j['admission_no']),
        rollNo: _asString(j['rollNo'] ?? j['roll_no']),
        className: _asString(j['className'] ?? j['class_name']),
        sectionName: _asString(j['sectionName'] ?? j['section_name']),
        academicYearCode:
            _asString(j['academicYearCode'] ?? j['academic_year_code']),
        classTeacherName:
            _asString(j['classTeacherName'] ?? j['class_teacher_name']),
        classTeacherEmail:
            _asString(j['classTeacherEmail'] ?? j['class_teacher_email']),
      );
}
