import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/exam_models.dart';

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepository(ref.watch(dioProvider));
});

class ExamRepository {
  ExamRepository(this._dio);

  final Dio _dio;

  Future<List<ExamItem>> fetchExams({
    required int classId,
    required int academicYearId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Examination/list',
        queryParameters: {
          'classId': classId,
          'academicYearId': academicYearId,
        },
      );
      final data = response.data?['data'];
      final items = <ExamItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(ExamItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<ExamSubjectItem>> fetchExamSubjects(int examId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Examination/$examId/subjects',
      );
      final data = response.data?['data'];
      final items = <ExamSubjectItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(ExamSubjectItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<MarksSheetRow>> fetchMarksSheet({
    required int examId,
    required int examSubjectId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Examination/$examId/marks/$examSubjectId',
      );
      final data = response.data?['data'];
      final items = <MarksSheetRow>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(MarksSheetRow.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<String> enterMarks({
    required int examId,
    required int examSubjectId,
    required List<MarksSheetRow> rows,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/Examination/marks/enter',
        data: {
          'examId': examId,
          'examSubjectId': examSubjectId,
          'records': [
            for (final r in rows)
              {
                'studentId': r.studentId,
                'theoryMarksObtained': r.isTheoryAbsent ? null : r.theoryMarks,
                'isTheoryAbsent': r.isTheoryAbsent,
                'practicalMarksObtained':
                    r.isPracticalAbsent ? null : r.practicalMarks,
                'isPracticalAbsent': r.isPracticalAbsent,
                'remarks': r.remarks.isEmpty ? null : r.remarks,
              },
          ],
        },
      );
      return (response.data?['message'] ?? 'Marks saved successfully.')
          .toString();
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
