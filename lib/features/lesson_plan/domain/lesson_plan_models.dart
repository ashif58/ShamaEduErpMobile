class LessonPlanItem {
  const LessonPlanItem({
    required this.lessonPlanId,
    required this.classId,
    this.sectionId,
    required this.subjectId,
    this.planDate = '',
    required this.topic,
    this.objectives = '',
    this.activities = '',
    this.resources = '',
    this.homeworkNote = '',
    this.status = 'Planned',
  });

  final int lessonPlanId;
  final int classId;
  final int? sectionId;
  final int subjectId;
  final String planDate;
  final String topic;
  final String objectives;
  final String activities;
  final String resources;
  final String homeworkNote;
  final String status;

  factory LessonPlanItem.fromJson(Map<String, dynamic> json) => LessonPlanItem(
        lessonPlanId: _toInt(json['lessonPlanId'] ?? json['LessonPlanId']),
        classId: _toInt(json['classId'] ?? json['ClassId']),
        sectionId: _toNullableInt(json['sectionId'] ?? json['SectionId']),
        subjectId: _toInt(json['subjectId'] ?? json['SubjectId']),
        planDate: (json['planDate'] ?? json['PlanDate'] ?? '').toString(),
        topic: (json['topic'] ?? json['Topic'] ?? '').toString(),
        objectives: (json['objectives'] ?? json['Objectives'] ?? '').toString(),
        activities: (json['activities'] ?? json['Activities'] ?? '').toString(),
        resources: (json['resources'] ?? json['Resources'] ?? '').toString(),
        homeworkNote:
            (json['homeworkNote'] ?? json['HomeworkNote'] ?? '').toString(),
        status: (json['status'] ?? json['Status'] ?? 'Planned').toString(),
      );
}

int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

int? _toNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}
