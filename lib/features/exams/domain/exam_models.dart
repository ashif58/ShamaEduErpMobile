class ExamItem {
  const ExamItem({
    required this.examId,
    required this.name,
    this.isResultPublished = false,
  });

  final int examId;
  final String name;
  final bool isResultPublished;

  factory ExamItem.fromJson(Map<String, dynamic> json) => ExamItem(
        examId: _toInt(json['examId'] ?? json['ExamId']),
        name: (json['examName'] ??
                json['ExamName'] ??
                json['name'] ??
                json['Name'] ??
                '')
            .toString(),
        isResultPublished:
            (json['isResultPublished'] ?? json['IsResultPublished']) == true,
      );
}

class ExamSubjectItem {
  const ExamSubjectItem({
    required this.examSubjectId,
    required this.examId,
    required this.subjectId,
    this.subjectName = '',
    this.maxTheoryMarks = 100,
    this.hasPractical = false,
    this.maxPracticalMarks = 0,
  });

  final int examSubjectId;
  final int examId;
  final int subjectId;
  final String subjectName;
  final double maxTheoryMarks;
  final bool hasPractical;
  final double maxPracticalMarks;

  factory ExamSubjectItem.fromJson(Map<String, dynamic> json) =>
      ExamSubjectItem(
        examSubjectId: _toInt(json['examSubjectId'] ?? json['ExamSubjectId']),
        examId: _toInt(json['examId'] ?? json['ExamId']),
        subjectId: _toInt(json['subjectId'] ?? json['SubjectId']),
        subjectName:
            (json['subjectName'] ?? json['SubjectName'] ?? '').toString(),
        maxTheoryMarks:
            _toDouble(json['maxTheoryMarks'] ?? json['MaxTheoryMarks'], 100),
        hasPractical: (json['hasPractical'] ?? json['HasPractical']) == true,
        maxPracticalMarks: _toDouble(
            json['maxPracticalMarks'] ?? json['MaxPracticalMarks'], 0),
      );
}

class MarksSheetRow {
  const MarksSheetRow({
    required this.studentId,
    required this.studentName,
    this.rollNo = '',
    this.theoryMarks,
    this.isTheoryAbsent = false,
    this.practicalMarks,
    this.isPracticalAbsent = false,
    this.isVerified = false,
    this.remarks = '',
  });

  final int studentId;
  final String studentName;
  final String rollNo;
  final double? theoryMarks;
  final bool isTheoryAbsent;
  final double? practicalMarks;
  final bool isPracticalAbsent;
  final bool isVerified;
  final String remarks;

  MarksSheetRow copyWith({
    double? theoryMarks,
    bool clearTheory = false,
    bool? isTheoryAbsent,
    double? practicalMarks,
    bool clearPractical = false,
    bool? isPracticalAbsent,
    String? remarks,
  }) =>
      MarksSheetRow(
        studentId: studentId,
        studentName: studentName,
        rollNo: rollNo,
        theoryMarks: clearTheory ? null : (theoryMarks ?? this.theoryMarks),
        isTheoryAbsent: isTheoryAbsent ?? this.isTheoryAbsent,
        practicalMarks:
            clearPractical ? null : (practicalMarks ?? this.practicalMarks),
        isPracticalAbsent: isPracticalAbsent ?? this.isPracticalAbsent,
        isVerified: isVerified,
        remarks: remarks ?? this.remarks,
      );

  factory MarksSheetRow.fromJson(Map<String, dynamic> json) => MarksSheetRow(
        studentId: _toInt(json['studentId'] ?? json['StudentId']),
        studentName: (json['studentName'] ?? json['StudentName'] ?? 'Student')
            .toString(),
        rollNo: (json['rollNo'] ?? json['RollNo'] ?? '').toString(),
        theoryMarks: _toNullableDouble(
          json['theoryMarksObtained'] ?? json['TheoryMarksObtained'],
        ),
        isTheoryAbsent:
            (json['isTheoryAbsent'] ?? json['IsTheoryAbsent']) == true,
        practicalMarks: _toNullableDouble(
          json['practicalMarksObtained'] ?? json['PracticalMarksObtained'],
        ),
        isPracticalAbsent:
            (json['isPracticalAbsent'] ?? json['IsPracticalAbsent']) == true,
        isVerified: (json['isVerified'] ?? json['IsVerified']) == true,
        remarks: (json['remarks'] ?? json['Remarks'] ?? '').toString(),
      );
}

int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

double _toDouble(dynamic v, double fallback) =>
    v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? fallback;

double? _toNullableDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}
