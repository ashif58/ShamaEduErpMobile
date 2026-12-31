import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../domain/homework_models.dart';

final homeworkRepositoryProvider = Provider<HomeworkRepository>((ref) {
  return HomeworkRepository(ref.watch(dioProvider));
});

final homeworkListProvider =
    FutureProvider.autoDispose.family<List<HomeworkItem>, int?>((ref, classId) {
  return ref.watch(homeworkRepositoryProvider).fetchHomework(classId: classId);
});

class HomeworkRepository {
  HomeworkRepository(this._dio);

  final Dio _dio;

  Future<List<HomeworkItem>> fetchHomework({int? classId}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/homework',
        queryParameters: {
          if (classId != null && classId > 0) 'classId': classId,
        },
      );
      final data = response.data?['data'];
      final items = <HomeworkItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(HomeworkItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> saveHomework({
    int homeworkId = 0,
    required int classId,
    int? sectionId,
    required int subjectId,
    required int academicYearId,
    required String title,
    String description = '',
    required DateTime dueDate,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/homework',
        data: {
          'homeworkId': homeworkId,
          'classId': classId,
          'sectionId': sectionId,
          'subjectId': subjectId,
          'academicYearId': academicYearId,
          'title': title,
          'description': description,
          'dueDate': formatApiDate(dueDate),
        },
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> deleteHomework(int homeworkId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/homework/$homeworkId');
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<HomeworkSubmissionItem>> fetchSubmissions(int homeworkId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/homework/$homeworkId/submissions',
      );
      final data = response.data?['data'];
      final items = <HomeworkSubmissionItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(HomeworkSubmissionItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
