import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/dashboard_repository.dart';
import '../../domain/dashboard_models.dart';

enum DashboardRoleTab { admin, principal, accountant }

class DashboardState {
  const DashboardState({
    this.activeTab = DashboardRoleTab.admin,
    this.adminData,
    this.principalData,
    this.isLoading = false,
    this.errorMessage,
  });

  final DashboardRoleTab activeTab;
  final AdminDashboardModel? adminData;
  final PrincipalDashboardModel? principalData;
  final bool isLoading;
  final String? errorMessage;

  DashboardState copyWith({
    DashboardRoleTab? activeTab,
    AdminDashboardModel? adminData,
    PrincipalDashboardModel? principalData,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      activeTab: activeTab ?? this.activeTab,
      adminData: adminData ?? this.adminData,
      principalData: principalData ?? this.principalData,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, DashboardState>((ref) {
  final controller = DashboardController(
    ref.watch(dashboardRepositoryProvider),
  );

  ref.listen<AcademicYearState>(
    academicYearProvider,
    (prev, next) {
      final yearId = next.selectedYear?.academicYearId;
      final prevId = prev?.selectedYear?.academicYearId;
      if (yearId != null && yearId > 0 && yearId != prevId) {
        controller.loadForYear(yearId);
      }
    },
    fireImmediately: true,
  );

  return controller;
});

class DashboardController extends StateNotifier<DashboardState> {
  DashboardController(this._repository) : super(const DashboardState());

  final DashboardRepository _repository;

  void selectTab(DashboardRoleTab tab, int? academicYearId) {
    state = state.copyWith(activeTab: tab, clearError: true);
    if (academicYearId != null && academicYearId > 0) {
      loadForYear(academicYearId);
    }
  }

  Future<void> loadForYear(int academicYearId) async {
    if (academicYearId <= 0) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (state.activeTab == DashboardRoleTab.principal) {
        final data = await _repository.fetchPrincipalDashboard(
          academicYearId: academicYearId,
        );
        state = state.copyWith(principalData: data, isLoading: false);
      } else {
        final data = await _repository.fetchAdminDashboard(
          academicYearId: academicYearId,
        );
        state = state.copyWith(adminData: data, isLoading: false);
      }
    } on ApiException catch (err) {
      state = state.copyWith(isLoading: false, errorMessage: err.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load dashboard metrics right now.',
      );
    }
  }
}
