import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/academic/academic_year_provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../domain/timetable_models.dart';

final timetableRepositoryProvider = Provider<TimetableRepository>((ref) {
  return TimetableRepository(ref.watch(dioProvider));
});

final myTimetableProvider = FutureProvider<List<TimetableEntry>>((ref) async {
  final token = ref.watch(
    authControllerProvider.select((s) => s.session?.accessToken),
  );
  if (token == null || token.isEmpty) return const [];

  final yearId = ref.watch(
    academicYearProvider.select((s) => s.selectedYear?.academicYearId),
  );
  final isYearLoading = ref.watch(
    academicYearProvider.select((s) => s.isLoading),
  );

  // Avoid flashing "No classes scheduled today" while academic years are
  // still resolving on first dashboard open.
  if (yearId == null || yearId <= 0) {
    if (isYearLoading) {
      return Completer<List<TimetableEntry>>().future;
    }
    return const [];
  }

  return ref
      .watch(timetableRepositoryProvider)
      .fetchMyTimetable(academicYearId: yearId);
});

/// Fetches bell periods and the logged-in teacher's weekly timetable in parallel.
final weeklyTimetableBundleProvider =
    FutureProvider<TimetableBundle>((ref) async {
  final token = ref.watch(
    authControllerProvider.select((s) => s.session?.accessToken),
  );
  if (token == null || token.isEmpty) {
    return TimetableBundle(
      periods: const [],
      entries: const [],
      mode: TimetableViewMode.teacher,
    );
  }

  final yearId = ref.watch(
    academicYearProvider.select((s) => s.selectedYear?.academicYearId),
  );
  final isYearLoading = ref.watch(
    academicYearProvider.select((s) => s.isLoading),
  );

  if (yearId == null || yearId <= 0) {
    if (isYearLoading) {
      return Completer<TimetableBundle>().future;
    }
    return TimetableBundle(
      periods: const [],
      entries: const [],
      mode: TimetableViewMode.teacher,
    );
  }

  final repo = ref.watch(timetableRepositoryProvider);
  final results = await Future.wait([
    repo.fetchPeriods(),
    repo.fetchMyTimetable(academicYearId: yearId),
  ]);

  return TimetableBundle(
    periods: results[0] as List<TimetablePeriod>,
    entries: results[1] as List<TimetableEntry>,
    mode: TimetableViewMode.teacher,
  );
});

/// Fetches bell periods and a class+section timetable for Student/Parent views.
final classTimetableBundleProvider =
    FutureProvider.family<TimetableBundle, ClassTimetableKey>((ref, key) async {
  final token = ref.watch(
    authControllerProvider.select((s) => s.session?.accessToken),
  );
  if (token == null ||
      token.isEmpty ||
      key.classId <= 0 ||
      key.sectionId <= 0) {
    return TimetableBundle(
      periods: const [],
      entries: const [],
      mode: TimetableViewMode.classView,
    );
  }

  final yearId = ref.watch(
    academicYearProvider.select((s) => s.selectedYear?.academicYearId),
  );
  final isYearLoading = ref.watch(
    academicYearProvider.select((s) => s.isLoading),
  );

  if (yearId == null || yearId <= 0) {
    if (isYearLoading) {
      return Completer<TimetableBundle>().future;
    }
    return TimetableBundle(
      periods: const [],
      entries: const [],
      mode: TimetableViewMode.classView,
    );
  }

  final repo = ref.watch(timetableRepositoryProvider);
  final results = await Future.wait([
    repo.fetchPeriods(),
    repo.fetchClassTimetable(
      classId: key.classId,
      sectionId: key.sectionId,
      academicYearId: yearId,
    ),
  ]);

  return TimetableBundle(
    periods: results[0] as List<TimetablePeriod>,
    entries: results[1] as List<TimetableEntry>,
    mode: TimetableViewMode.classView,
  );
});

class TimetableRepository {
  TimetableRepository(this._dio);

  final Dio _dio;

  Future<List<TimetablePeriod>> fetchPeriods() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Academic/timetable/periods',
      );
      final data = response.data?['data'];
      final items = <TimetablePeriod>[];
      if (data is List) {
        for (final entry in data) {
          if (entry is Map<String, dynamic>) {
            items.add(TimetablePeriod.fromJson(entry));
          }
        }
      }
      return items;
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<TimetableEntry>> fetchMyTimetable({
    required int academicYearId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Academic/timetable/my',
        queryParameters: {'academicYearId': academicYearId},
      );
      return _parseEntries(response.data?['data']);
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  Future<List<TimetableEntry>> fetchClassTimetable({
    required int classId,
    required int sectionId,
    required int academicYearId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Academic/timetable/class',
        queryParameters: {
          'classId': classId,
          'sectionId': sectionId,
          'academicYearId': academicYearId,
        },
      );
      return _parseEntries(response.data?['data']);
    } on DioException catch (err) {
      throw ApiException.fromDioException(err);
    }
  }

  List<TimetableEntry> _parseEntries(dynamic data) {
    final items = <TimetableEntry>[];
    if (data is List) {
      for (final entry in data) {
        if (entry is Map<String, dynamic>) {
          items.add(TimetableEntry.fromJson(entry));
        }
      }
    }
    return items;
  }
}
