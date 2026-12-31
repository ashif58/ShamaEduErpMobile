import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../portal_shared/domain/portal_models.dart';

final studentPortalRepositoryProvider =
    Provider<StudentPortalRepository>((ref) {
  return StudentPortalRepository(ref.watch(dioProvider));
});

class StudentPortalRepository {
  StudentPortalRepository(this._dio);

  final Dio _dio;

  Future<PortalProfile> getMyProfile() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/student-portal/me');
      final data = res.data?['data'];
      if (data is Map<String, dynamic>) {
        return PortalProfile.fromJson(data);
      }
      return const PortalProfile(studentId: 0, fullName: 'Student');
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<PortalAttendanceSummary> getAttendance({
    required int month,
    required int year,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/student-portal/attendance',
        queryParameters: {'month': month, 'year': year},
      );
      final data = res.data?['data'];
      if (data is Map<String, dynamic>) {
        return PortalAttendanceSummary.fromJson(data);
      }
      return PortalAttendanceSummary(
        month: month,
        year: year,
        totalWorkingDays: 0,
        presentDays: 0,
        absentDays: 0,
        lateDays: 0,
        halfDays: 0,
        leaveDays: 0,
        holidayDays: 0,
        attendancePct: null,
        records: const [],
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<PortalTimetableData> getTimetable() async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/student-portal/timetable');
      final data = res.data?['data'];
      if (data is Map<String, dynamic>) {
        return PortalTimetableData.fromJson(data);
      }
      return const PortalTimetableData(schedule: []);
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<PortalHomeworkItem>> getHomework() async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/student-portal/homework');
      final data = res.data?['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(PortalHomeworkItem.fromJson)
            .toList();
      }
      return const [];
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> submitHomework({
    required int homeworkId,
    required String submissionText,
    String? attachmentUrl,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/student-portal/homework/$homeworkId/submit',
        data: {
          'submissionText': submissionText,
          if (attachmentUrl != null && attachmentUrl.trim().isNotEmpty)
            'attachmentUrl': attachmentUrl.trim(),
        },
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<PortalHallTicketItem>> getHallTickets() async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/student-portal/hall-tickets');
      final data = res.data?['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(PortalHallTicketItem.fromJson)
            .toList();
      }
      return const [];
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<PortalExamResult>> getResults() async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/student-portal/results');
      final data = res.data?['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(PortalExamResult.fromJson)
            .toList();
      }
      return const [];
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<PortalFeesSummary> getFees() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/student-portal/fees');
      final data = res.data?['data'];
      if (data is Map<String, dynamic>) {
        return PortalFeesSummary.fromJson(data);
      }
      return const PortalFeesSummary(
        totalPending: 0,
        totalOverdue: 0,
        dues: [],
        receipts: [],
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<PortalNoticeItem>> getNotices() async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/student-portal/notices');
      final data = res.data?['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(PortalNoticeItem.fromJson)
            .toList();
      }
      return const [];
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<PortalLeaveItem>> getLeaves() async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/student-portal/leaves');
      final data = res.data?['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(PortalLeaveItem.fromJson)
            .toList();
      }
      return const [];
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> applyLeave({
    required DateTime startDate,
    required DateTime endDate,
    required String leaveType,
    required String reason,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/student-portal/leaves',
        data: {
          'startDate': formatApiDate(startDate),
          'endDate': formatApiDate(endDate),
          'leaveType': leaveType,
          'reason': reason,
        },
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
