import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utilities/currency_formatter.dart';
import '../domain/leave_models.dart';

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  return LeaveRepository(ref.watch(dioProvider));
});

class LeaveRepository {
  LeaveRepository(this._dio);

  final Dio _dio;

  Future<List<LeaveTypeItem>> fetchLeaveTypes() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/leave/types',
        queryParameters: {'applicableTo': 'STAFF'},
      );
      final data = response.data?['data'];
      final items = <LeaveTypeItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(LeaveTypeItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<LeaveBalanceItem>> fetchBalances({
    required int personId,
    required int year,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/leave/persons/$personId/balances',
        queryParameters: {'year': year},
      );
      final data = response.data?['data'];
      final items = <LeaveBalanceItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(LeaveBalanceItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<LeaveApplicationItem>> fetchApplications({
    required int personId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/leave/persons/$personId/applications',
      );
      final data = response.data?['data'];
      final items = <LeaveApplicationItem>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(LeaveApplicationItem.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<LeaveDaysPreview> previewDays({
    required int leaveTypeId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/leave/applications/preview-days',
        queryParameters: {
          'leaveTypeId': leaveTypeId,
          'fromDate': formatApiDate(fromDate),
          'toDate': formatApiDate(toDate),
        },
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        return LeaveDaysPreview.fromJson(data);
      }
      return const LeaveDaysPreview();
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> applyLeave({
    required int personId,
    required int leaveTypeId,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/leave/applications',
        data: {
          'personId': personId,
          'leaveTypeId': leaveTypeId,
          'fromDate': formatApiDate(fromDate),
          'toDate': formatApiDate(toDate),
          'reason': reason,
        },
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<void> cancelLeave(int applicationId) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/leave/applications/$applicationId/cancel',
      );
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
