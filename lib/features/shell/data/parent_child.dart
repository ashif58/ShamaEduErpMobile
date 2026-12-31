import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions_provider.dart';
import '../../../core/network/dio_provider.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../domain/portal_role.dart';

/// Matches items returned by `GET api/parent/children`.
class ParentChild {
  const ParentChild({
    required this.studentId,
    required this.fullName,
    this.admissionNo = '',
    this.rollNo = '',
    this.className = '',
    this.sectionName = '',
    this.attendancePct,
    this.totalPendingDues = 0,
    this.totalOverdueDues = 0,
    this.duesStatus = 'GREEN',
    this.classTeacherName = '',
  });

  final int studentId;
  final String fullName;
  final String admissionNo;
  final String rollNo;
  final String className;
  final String sectionName;
  final double? attendancePct;
  final double totalPendingDues;
  final double totalOverdueDues;
  final String duesStatus;
  final String classTeacherName;

  String get classLabel {
    final parts = [className.trim(), sectionName.trim()]
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Unassigned' : parts.join(' - ');
  }

  factory ParentChild.fromJson(Map<String, dynamic> json) {
    return ParentChild(
      studentId: _toInt(json['studentId'] ?? json['student_id']),
      fullName: (json['fullName'] ?? json['full_name'] ?? 'Student').toString(),
      admissionNo:
          (json['admissionNo'] ?? json['admission_no'] ?? '').toString(),
      rollNo: (json['rollNo'] ?? json['roll_no'] ?? '').toString(),
      className: (json['className'] ?? json['class_name'] ?? '').toString(),
      sectionName:
          (json['sectionName'] ?? json['section_name'] ?? '').toString(),
      attendancePct:
          _toNullableDouble(json['attendancePct'] ?? json['attendance_pct']),
      totalPendingDues:
          _toDouble(json['totalPendingDues'] ?? json['total_pending_dues']),
      totalOverdueDues:
          _toDouble(json['totalOverdueDues'] ?? json['total_overdue_dues']),
      duesStatus: (json['duesStatus'] ?? json['dues_status'] ?? 'GREEN')
          .toString()
          .toUpperCase(),
      classTeacherName:
          (json['classTeacherName'] ?? json['class_teacher_name'] ?? '')
              .toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

class ParentChildrenState {
  const ParentChildrenState({
    this.children = const [],
    this.selectedStudentId,
    this.isLoading = false,
    this.hasFetched = false,
    this.errorMessage,
  });

  final List<ParentChild> children;
  final int? selectedStudentId;
  final bool isLoading;
  final bool hasFetched;
  final String? errorMessage;

  ParentChild? get selectedChild {
    if (children.isEmpty) return null;
    if (selectedStudentId == null) return children.first;
    for (final child in children) {
      if (child.studentId == selectedStudentId) return child;
    }
    return children.first;
  }

  ParentChildrenState copyWith({
    List<ParentChild>? children,
    int? selectedStudentId,
    bool? isLoading,
    bool? hasFetched,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ParentChildrenState(
      children: children ?? this.children,
      selectedStudentId: selectedStudentId ?? this.selectedStudentId,
      isLoading: isLoading ?? this.isLoading,
      hasFetched: hasFetched ?? this.hasFetched,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final parentChildrenProvider =
    StateNotifierProvider<ParentChildrenController, ParentChildrenState>((ref) {
  final controller = ParentChildrenController(ref.watch(dioProvider));

  void syncForRole() {
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      controller.clear();
      return;
    }
    final perms = ref.read(permissionsProvider);
    final activeRole = perms.resolveActivePortalRole(session.roles);
    if (activeRole == PortalRole.parent) {
      controller.loadIfNeeded();
    }
  }

  ref.listen<AuthState>(
    authControllerProvider,
    (prev, next) {
      final session = next.session;
      if (session == null) {
        controller.clear();
        return;
      }
      if (prev?.session?.accessToken != session.accessToken) {
        controller.clear();
        syncForRole();
      }
    },
    fireImmediately: true,
  );

  ref.listen<PermissionsState>(
    permissionsProvider,
    (prev, next) {
      if (prev?.activeRole?.roleId != next.activeRole?.roleId) {
        syncForRole();
      }
    },
  );

  return controller;
});

class ParentChildrenController extends StateNotifier<ParentChildrenState> {
  ParentChildrenController(this._dio) : super(const ParentChildrenState());

  final Dio _dio;

  void loadIfNeeded() {
    if (!state.isLoading && !state.hasFetched) {
      load();
    }
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _dio.get<Map<String, dynamic>>('/parent/children');
      final rawList = response.data?['data'];
      final children = <ParentChild>[];
      if (rawList is List) {
        for (final entry in rawList) {
          if (entry is Map<String, dynamic>) {
            children.add(ParentChild.fromJson(entry));
          }
        }
      }
      final nextSelected = children.isEmpty
          ? null
          : (state.selectedStudentId != null &&
                  children.any((c) => c.studentId == state.selectedStudentId)
              ? state.selectedStudentId
              : children.first.studentId);

      state = ParentChildrenState(
        children: children,
        selectedStudentId: nextSelected,
        hasFetched: true,
      );
    } on DioException catch (err) {
      state = state.copyWith(
        isLoading: false,
        hasFetched: true,
        errorMessage: err.message ?? 'Could not load linked children.',
      );
    }
  }

  void selectChild(int studentId) {
    state = state.copyWith(selectedStudentId: studentId);
  }

  void clear() {
    state = const ParentChildrenState();
  }
}
