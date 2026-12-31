import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/attendance_repository.dart';
import '../../domain/attendance_models.dart';

enum RollCallFilter { all, pending, completed }

class AttendanceOverviewState {
  const AttendanceOverviewState({
    required this.selectedDate,
    this.filter = RollCallFilter.all,
    this.overview,
    this.isLoading = false,
    this.errorMessage,
  });

  final DateTime selectedDate;
  final RollCallFilter filter;
  final DailyAttendanceOverviewModel? overview;
  final bool isLoading;
  final String? errorMessage;

  List<ClassRollCallStatus> get filteredClasses {
    final list = overview?.classStatusList ?? const [];
    return switch (filter) {
      RollCallFilter.all => list,
      RollCallFilter.pending => list.where((c) => !c.isMarked).toList(),
      RollCallFilter.completed => list.where((c) => c.isMarked).toList(),
    };
  }

  AttendanceOverviewState copyWith({
    DateTime? selectedDate,
    RollCallFilter? filter,
    DailyAttendanceOverviewModel? overview,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AttendanceOverviewState(
      selectedDate: selectedDate ?? this.selectedDate,
      filter: filter ?? this.filter,
      overview: overview ?? this.overview,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final attendanceOverviewProvider = StateNotifierProvider<
    AttendanceOverviewController, AttendanceOverviewState>(
  (ref) {
    final controller = AttendanceOverviewController(
      ref.watch(attendanceRepositoryProvider),
    );

    ref.listen<AcademicYearState>(
      academicYearProvider,
      (prev, next) {
        final yearId = next.selectedYear?.academicYearId;
        final prevId = prev?.selectedYear?.academicYearId;
        if (yearId != null && yearId > 0 && yearId != prevId) {
          controller.load(yearId);
        }
      },
      fireImmediately: true,
    );

    return controller;
  },
);

class AttendanceOverviewController
    extends StateNotifier<AttendanceOverviewState> {
  AttendanceOverviewController(this._repository)
      : super(AttendanceOverviewState(selectedDate: DateTime.now()));

  final AttendanceRepository _repository;

  void setFilter(RollCallFilter filter) {
    state = state.copyWith(filter: filter);
  }

  Future<void> setDate(DateTime date, int? academicYearId) async {
    state = state.copyWith(selectedDate: date, clearError: true);
    if (academicYearId != null && academicYearId > 0) {
      await load(academicYearId);
    }
  }

  Future<void> load(int academicYearId) async {
    if (academicYearId <= 0) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final overview = await _repository.fetchOverview(
        academicYearId: academicYearId,
        date: state.selectedDate,
      );
      state = state.copyWith(overview: overview, isLoading: false);
    } on ApiException catch (err) {
      state = state.copyWith(isLoading: false, errorMessage: err.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load attendance overview right now.',
      );
    }
  }
}
