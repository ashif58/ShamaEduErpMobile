import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../network/dio_provider.dart';

class AcademicYearItem {
  const AcademicYearItem({
    required this.academicYearId,
    required this.yearName,
    required this.isCurrent,
    this.startDate,
    this.endDate,
  });

  final int academicYearId;
  final String yearName;
  final bool isCurrent;
  final String? startDate;
  final String? endDate;

  factory AcademicYearItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['academicYearId'] ?? json['AcademicYearId'] ?? 0;
    final rawName = json['yearName'] ??
        json['YearName'] ??
        json['name'] ??
        json['Name'] ??
        '';
    final rawCurrent = json['isCurrent'] ?? json['IsCurrent'] ?? false;

    return AcademicYearItem(
      academicYearId:
          rawId is num ? rawId.toInt() : int.tryParse(rawId.toString()) ?? 0,
      yearName: rawName.toString().trim(),
      isCurrent: rawCurrent == true,
      startDate: (json['startDate'] ?? json['StartDate'])?.toString(),
      endDate: (json['endDate'] ?? json['EndDate'])?.toString(),
    );
  }
}

class AcademicYearState {
  const AcademicYearState({
    this.years = const [],
    this.selectedYear,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<AcademicYearItem> years;
  final AcademicYearItem? selectedYear;
  final bool isLoading;
  final String? errorMessage;

  AcademicYearState copyWith({
    List<AcademicYearItem>? years,
    AcademicYearItem? selectedYear,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AcademicYearState(
      years: years ?? this.years,
      selectedYear: selectedYear ?? this.selectedYear,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final academicYearProvider =
    StateNotifierProvider<AcademicYearController, AcademicYearState>((ref) {
  final controller = AcademicYearController(ref.watch(dioProvider));

  ref.listen<AuthState>(
    authControllerProvider,
    (prev, next) {
      if (next.session != null &&
          prev?.session?.accessToken != next.session?.accessToken) {
        controller.load();
      } else if (next.session == null && prev?.session != null) {
        controller.clear();
      }
    },
    fireImmediately: true,
  );

  return controller;
});

class AcademicYearController extends StateNotifier<AcademicYearState> {
  AcademicYearController(this._dio) : super(const AcademicYearState());

  final Dio _dio;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/AcademicYear/List');
      final rawData = response.data?['data'];
      final years = <AcademicYearItem>[];
      if (rawData is List) {
        for (final entry in rawData) {
          if (entry is Map<String, dynamic>) {
            final item = AcademicYearItem.fromJson(entry);
            if (item.academicYearId > 0) years.add(item);
          }
        }
      }

      AcademicYearItem? selected = state.selectedYear;
      if (selected != null) {
        final match = years.where(
          (y) => y.academicYearId == selected!.academicYearId,
        );
        selected = match.isNotEmpty ? match.first : null;
      }
      selected ??= years.where((y) => y.isCurrent).firstOrNull ??
          (years.isNotEmpty ? years.first : null);

      state = AcademicYearState(
        years: years,
        selectedYear: selected,
      );
    } on DioException catch (err) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: err.message ?? 'Could not load academic years.',
      );
    }
  }

  void selectYear(AcademicYearItem year) {
    state = state.copyWith(selectedYear: year);
  }

  void clear() {
    state = const AcademicYearState();
  }
}
