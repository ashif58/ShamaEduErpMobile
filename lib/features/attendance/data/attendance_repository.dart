import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../domain/attendance_models.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.watch(dioProvider));
});

class AttendanceRepository {
  AttendanceRepository(this._dio);

  final Dio _dio;

  Future<DailyAttendanceOverviewModel> fetchOverview({
    required int academicYearId,
    required DateTime date,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Attendance/overview',
        queryParameters: {
          'academicYearId': academicYearId,
          'date': formatApiDate(date),
        },
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        return DailyAttendanceOverviewModel.fromJson(data);
      }
      return const DailyAttendanceOverviewModel();
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<AttendanceSheetStudent>> fetchStudentSheet({
    required int classId,
    required int sectionId,
    required int academicYearId,
    required DateTime date,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Attendance/student/sheet',
        queryParameters: {
          'classId': classId,
          'sectionId': sectionId,
          'academicYearId': academicYearId,
          'attendanceDate': formatApiDate(date),
        },
      );
      final data = response.data?['data'];
      final rawList = data is Map<String, dynamic>
          ? (data['students'] ?? data['Students'] ?? const <dynamic>[])
          : (data is List ? data : const <dynamic>[]);

      final result = <AttendanceSheetStudent>[];
      if (rawList is List) {
        for (final entry in rawList) {
          if (entry is Map<String, dynamic>) {
            result.add(AttendanceSheetStudent.fromJson(entry));
          }
        }
      }
      return result;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> markStudentAttendance({
    required int classId,
    required int sectionId,
    required int academicYearId,
    required DateTime date,
    required List<AttendanceSheetStudent> students,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/Attendance/student/mark',
        data: {
          'classId': classId,
          'sectionId': sectionId,
          'academicYearId': academicYearId,
          'attendanceDate': formatApiDate(date),
          'records': [
            for (final s in students)
              {
                'studentId': s.studentId,
                'status': s.status,
                'remarks': s.remarks,
              },
          ],
        },
      );
      if (response.data?['success'] == false) {
        final msg = (response.data?['message'] ?? 'Could not save attendance.')
            .toString();
        throw ApiException(message: msg);
      }
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
