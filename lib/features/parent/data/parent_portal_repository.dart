import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../../portal_shared/domain/portal_models.dart';

final parentPortalRepositoryProvider = Provider<ParentPortalRepository>((ref) {
  return ParentPortalRepository(ref.watch(dioProvider));
});

class ParentPortalRepository {
  ParentPortalRepository(this._dio);

  final Dio _dio;

  Future<PortalAttendanceSummary> getAttendance(
    int studentId, {
    required int month,
    required int year,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/parent/child/$studentId/attendance',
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

  Future<PortalFeesSummary> getFees(int studentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/parent/child/$studentId/fees',
      );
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

  Future<List<PortalHomeworkItem>> getHomework(int studentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/parent/child/$studentId/homework',
      );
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

  Future<PortalTimetableData> getTimetable(int studentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/parent/child/$studentId/timetable',
      );
      final data = res.data?['data'];
      if (data is Map<String, dynamic>) {
        return PortalTimetableData.fromJson(data);
      }
      return const PortalTimetableData(schedule: []);
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<PortalExamResult>> getResults(int studentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/parent/child/$studentId/results',
      );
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

  Future<List<PortalNoticeItem>> getNotices(int studentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/parent/child/$studentId/notices',
      );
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

  Future<List<PortalLeaveItem>> getLeaves(int studentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/parent/child/$studentId/leaves',
      );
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
    required int studentId,
    required DateTime startDate,
    required DateTime endDate,
    required String leaveType,
    required String reason,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/parent/child/$studentId/leaves',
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

  Future<void> cancelLeave(int leaveId, {String? remarks}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/parent/leaves/$leaveId/review',
        data: {
          'action': 'CANCELLED',
          'remarks': remarks ?? 'Cancelled by parent',
        },
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
