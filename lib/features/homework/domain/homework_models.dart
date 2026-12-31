class HomeworkItem {
  const HomeworkItem({
    required this.homeworkId,
    required this.classId,
    this.sectionId,
    required this.subjectId,
    required this.title,
    this.description = '',
    this.dueDate = '',
    this.attachmentUrl,
  });

  final int homeworkId;
  final int classId;
  final int? sectionId;
  final int subjectId;
  final String title;
  final String description;
  final String dueDate;
  final String? attachmentUrl;

  factory HomeworkItem.fromJson(Map<String, dynamic> json) => HomeworkItem(
        homeworkId: _toInt(json['homeworkId'] ?? json['HomeworkId']),
        classId: _toInt(json['classId'] ?? json['ClassId']),
        sectionId: _toNullableInt(json['sectionId'] ?? json['SectionId']),
        subjectId: _toInt(json['subjectId'] ?? json['SubjectId']),
        title: (json['title'] ?? json['Title'] ?? '').toString(),
        description:
            (json['description'] ?? json['Description'] ?? '').toString(),
        dueDate: (json['dueDate'] ?? json['DueDate'] ?? '').toString(),
        attachmentUrl:
            (json['attachmentUrl'] ?? json['AttachmentUrl'])?.toString(),
      );
}

class HomeworkSubmissionItem {
  const HomeworkSubmissionItem({
    required this.submissionId,
    required this.homeworkId,
    required this.studentId,
    this.submissionText = '',
    this.status = '',
    this.grade,
    this.teacherRemarks,
    this.submittedAt,
  });

  final int submissionId;
  final int homeworkId;
  final int studentId;
  final String submissionText;
  final String status;
  final String? grade;
  final String? teacherRemarks;
  final String? submittedAt;

  factory HomeworkSubmissionItem.fromJson(Map<String, dynamic> json) =>
      HomeworkSubmissionItem(
        submissionId: _toInt(json['submissionId'] ?? json['SubmissionId']),
        homeworkId: _toInt(json['homeworkId'] ?? json['HomeworkId']),
        studentId: _toInt(json['studentId'] ?? json['StudentId']),
        submissionText:
            (json['submissionText'] ?? json['SubmissionText'] ?? '').toString(),
        status: (json['status'] ?? json['Status'] ?? '').toString(),
        grade: (json['grade'] ?? json['Grade'])?.toString(),
        teacherRemarks:
            (json['teacherRemarks'] ?? json['TeacherRemarks'])?.toString(),
        submittedAt: (json['submittedAt'] ?? json['SubmittedAt'])?.toString(),
      );
}

int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

int? _toNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}
