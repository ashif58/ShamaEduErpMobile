import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../domain/lesson_plan_models.dart';

final lessonPlanRepositoryProvider = Provider<LessonPlanRepository>((ref) {
  return LessonPlanRepository(ref.watch(dioProvider));
});

class LessonPlanRepository {
  LessonPlanRepository(this._dio);

  final Dio _dio;

  Future<List<LessonPlanItem>> fetchLessonPlans({
    required int classId,
    int? sectionId,
    required DateTime date,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/lesson-plan',
        queryParameters: {
          'classId': classId,
          if (sectionId != null) 'sectionId': sectionId,
          'date': formatApiDate(date),
        },
      );
      final data = response.data?['data'];
      final items = <LessonPlanItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(LessonPlanItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> saveLessonPlan({
    required int classId,
    int? sectionId,
    required int subjectId,
    required int academicYearId,
    required DateTime planDate,
    required String topic,
    String objectives = '',
    String activities = '',
    String resources = '',
    String homeworkNote = '',
    String status = 'Planned',
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/lesson-plan',
        data: {
          'classId': classId,
          'sectionId': sectionId,
          'subjectId': subjectId,
          'academicYearId': academicYearId,
          'planDate': formatApiDate(planDate),
          'topic': topic,
          'objectives': objectives,
          'activities': activities,
          'resources': resources,
          'homeworkNote': homeworkNote,
          'status': status,
        },
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> deleteLessonPlan(int lessonPlanId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/lesson-plan/$lessonPlanId');
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
