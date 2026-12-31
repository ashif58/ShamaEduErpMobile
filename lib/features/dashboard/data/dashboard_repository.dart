import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/dashboard_models.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(dioProvider));
});

class DashboardRepository {
  DashboardRepository(this._dio);

  final Dio _dio;

  Future<AdminDashboardModel> fetchAdminDashboard({
    required int academicYearId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/dashboards/admin',
        queryParameters: {'academicYearId': academicYearId},
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        return AdminDashboardModel.fromJson(data);
      }
      return const AdminDashboardModel();
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<PrincipalDashboardModel> fetchPrincipalDashboard({
    required int academicYearId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/dashboards/principal',
        queryParameters: {'academicYearId': academicYearId},
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        return PrincipalDashboardModel.fromJson(data);
      }
      return const PrincipalDashboardModel();
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }
}
