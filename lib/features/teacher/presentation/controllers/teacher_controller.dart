import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/teacher_repository.dart';
import '../../domain/teacher_models.dart';

final teacherScopeProvider = FutureProvider<TeacherScope?>((ref) async {
  final token = ref.watch(
    authControllerProvider.select((s) => s.session?.accessToken),
  );
  if (token == null || token.isEmpty) return null;
  return ref.watch(teacherRepositoryProvider).fetchMyProfile();
});

final myTeachingSubjectsProvider =
    FutureProvider<List<SubjectItem>>((ref) async {
  final token = ref.watch(
    authControllerProvider.select((s) => s.session?.accessToken),
  );
  if (token == null || token.isEmpty) return const [];
  return ref.watch(teacherRepositoryProvider).fetchMyTeachingSubjects();
});

final classTeacherDashboardProvider =
    FutureProvider<ClassTeacherDashboardData?>((ref) async {
  final token = ref.watch(
    authControllerProvider.select((s) => s.session?.accessToken),
  );
  if (token == null || token.isEmpty) return null;

  final yearId = ref.watch(
    academicYearProvider.select((s) => s.selectedYear?.academicYearId),
  );
  final scope = await ref.watch(teacherScopeProvider.future);

  if (scope == null ||
      !scope.isClassTeacher ||
      scope.classTeacherOfClassId == null ||
      yearId == null ||
      yearId <= 0) {
    return null;
  }

  return ref.watch(teacherRepositoryProvider).fetchClassTeacherDashboard(
        classId: scope.classTeacherOfClassId!,
        sectionId: scope.classTeacherOfSectionId,
        academicYearId: yearId,
      );
});
