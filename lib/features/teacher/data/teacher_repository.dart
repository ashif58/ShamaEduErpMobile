import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/teacher_models.dart';

final teacherRepositoryProvider = Provider<TeacherRepository>((ref) {
  return TeacherRepository(ref.watch(dioProvider));
});

class TeacherRepository {
  TeacherRepository(this._dio);

  final Dio _dio;

  Future<TeacherScope?> fetchMyProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/Teacher/me');
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        return TeacherScope.fromJson(data);
      }
      return null;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<SubjectItem>> fetchMyTeachingSubjects() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Academic/my-teaching-subjects',
      );
      final data = response.data?['data'];
      final items = <SubjectItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(SubjectItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<ClassTeacherDashboardData> fetchClassTeacherDashboard({
    required int classId,
    required int academicYearId,
    int? sectionId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/dashboards/class-teacher/$classId',
        queryParameters: {
          'academicYearId': academicYearId,
          if (sectionId != null) 'sectionId': sectionId,
        },
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        return ClassTeacherDashboardData.fromJson(data);
      }
      return const ClassTeacherDashboardData();
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
