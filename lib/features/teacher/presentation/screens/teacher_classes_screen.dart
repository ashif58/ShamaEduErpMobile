import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_app_bar.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_search_bar.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../students/presentation/screens/students_directory_screen.dart';
import '../../domain/teacher_models.dart';
import '../controllers/teacher_controller.dart';

class TeacherClassesScreen extends ConsumerWidget {
  const TeacherClassesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scopeAsync = ref.watch(teacherScopeProvider);
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return RefreshIndicator(
      color: accent,
      onRefresh: () async {
        ref.invalidate(teacherScopeProvider);
        await ref.read(teacherScopeProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance,
        ),
        children: [
          const ShamaSectionHeader(title: 'My Classes & Students'),
          const SizedBox(height: AppSpacing.sm),
          scopeAsync.when(
            loading: () => const ShamaLoadingList(itemCount: 3, itemHeight: 78),
            error: (err, _) => ShamaErrorState(
              title: 'Could not load classes',
              message: err.toString(),
              onRetry: () => ref.invalidate(teacherScopeProvider),
            ),
            data: (scope) {
              if (scope == null || scope.authorizedClassSections.isEmpty) {
                return const ShamaEmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No classes assigned yet',
                  message:
                      'Your assigned classes and student rosters will appear here.',
                );
              }
              return Column(
                children: [
                  for (final cls in scope.authorizedClassSections)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ShamaCard(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _ClassStudentsScreen(cls: cls),
                          ),
                        ),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: context.brand.brandSoftBg,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.control),
                              ),
                              child: Icon(
                                Icons.groups_rounded,
                                color: context.brand.brandAccent,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          cls.displayLabel,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      if (cls.isClassTeacher) ...[
                                        const SizedBox(width: 8),
                                        const ShamaStatusBadge(
                                          label: 'CLASS TEACHER',
                                          variant: ShamaBadgeVariant.active,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${cls.subjectIds.length} assigned subject(s)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

final _classStudentsProvider = FutureProvider.autoDispose
    .family<List<StudentDirectoryItem>, ({int classId, int sectionId})>(
        (ref, args) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get<Map<String, dynamic>>(
      '/Student/List',
      queryParameters: {
        'classId': args.classId,
        'sectionId': args.sectionId,
      },
    );
    final raw = response.data?['data'];
    final items = <StudentDirectoryItem>[];
    if (raw is List) {
      for (final entry in raw) {
        if (entry is Map<String, dynamic>) {
          final item = StudentDirectoryItem.fromJson(entry);
          if (item.studentId > 0) items.add(item);
        }
      }
    }
    return items;
  } on DioException catch (err) {
    throw ApiException.fromDioException(err);
  }
});

class _ClassStudentsScreen extends ConsumerStatefulWidget {
  const _ClassStudentsScreen({required this.cls});

  final TeacherClassSection cls;

  @override
  ConsumerState<_ClassStudentsScreen> createState() =>
      _ClassStudentsScreenState();
}

class _ClassStudentsScreenState extends ConsumerState<_ClassStudentsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final key = (
      classId: widget.cls.classId,
      sectionId: widget.cls.sectionId,
    );
    final asyncStudents = ref.watch(_classStudentsProvider(key));
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: ShamaAppBar(
        title: widget.cls.displayLabel,
        showBackButton: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: ShamaSearchBar(
              hintText: 'Search by name, roll no, or admission no...',
              onChanged: (v) =>
                  setState(() => _search = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: asyncStudents.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: ShamaLoadingList(itemCount: 5, itemHeight: 72),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ShamaErrorState(
                  title: 'Could not load students',
                  message: err.toString(),
                  onRetry: () => ref.invalidate(_classStudentsProvider(key)),
                ),
              ),
              data: (students) {
                final filtered = _search.isEmpty
                    ? students
                    : students.where((s) {
                        final n = s.fullName.toLowerCase();
                        final r = (s.rollNo ?? '').toLowerCase();
                        final a = (s.admissionNo ?? '').toLowerCase();
                        return n.contains(_search) ||
                            r.contains(_search) ||
                            a.contains(_search);
                      }).toList();

                if (filtered.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: ShamaEmptyState(
                      icon: Icons.groups_outlined,
                      title: 'No students found',
                      message:
                          'There are no active students matching this filter.',
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final s = filtered[index];
                    return ShamaCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: context.brand.brandSoftBg,
                            child: Text(
                              s.fullName.isNotEmpty
                                  ? s.fullName[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: context.brand.brandAccent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.fullName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    if ((s.rollNo ?? '').isNotEmpty)
                                      'Roll ${s.rollNo}',
                                    if ((s.admissionNo ?? '').isNotEmpty)
                                      s.admissionNo!,
                                    if ((s.parentPhone ?? '').isNotEmpty)
                                      s.parentPhone!,
                                  ].join(' • '),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
