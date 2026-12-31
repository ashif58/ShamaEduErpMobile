import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_search_bar.dart';
import '../../../../core/widgets/shama_ui.dart';

class StudentDirectoryItem {
  const StudentDirectoryItem({
    required this.studentId,
    required this.fullName,
    this.admissionNo,
    this.rollNo,
    this.className,
    this.sectionName,
    this.parentPhone,
    this.status,
  });

  final int studentId;
  final String fullName;
  final String? admissionNo;
  final String? rollNo;
  final String? className;
  final String? sectionName;
  final String? parentPhone;
  final String? status;

  String get classLabel {
    final c = className?.trim() ?? '';
    final s = sectionName?.trim() ?? '';
    if (c.isNotEmpty && s.isNotEmpty) return '$c - $s';
    if (c.isNotEmpty) return c;
    return 'Class unassigned';
  }

  factory StudentDirectoryItem.fromJson(Map<String, dynamic> json) {
    final first =
        (json['firstName'] ?? json['FirstName'] ?? '').toString().trim();
    final last = (json['lastName'] ?? json['LastName'] ?? '').toString().trim();
    final combined = '$first $last'.trim();
    final rawName = (json['studentName'] ??
            json['StudentName'] ??
            json['fullName'] ??
            json['FullName'] ??
            '')
        .toString()
        .trim();
    final rawId = json['studentId'] ?? json['StudentId'] ?? 0;

    return StudentDirectoryItem(
      studentId:
          rawId is num ? rawId.toInt() : int.tryParse(rawId.toString()) ?? 0,
      fullName: rawName.isNotEmpty ? rawName : combined,
      admissionNo: (json['admissionNo'] ?? json['AdmissionNo'])?.toString(),
      rollNo: (json['rollNo'] ?? json['RollNo'])?.toString(),
      className: (json['className'] ?? json['ClassName'])?.toString(),
      sectionName: (json['sectionName'] ?? json['SectionName'])?.toString(),
      parentPhone: (json['parentPhone'] ??
              json['ParentPhone'] ??
              json['mobileNo'] ??
              json['MobileNo'])
          ?.toString(),
      status: (json['status'] ?? json['Status'])?.toString(),
    );
  }
}

final studentsDirectoryProvider =
    FutureProvider.autoDispose<List<StudentDirectoryItem>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get<Map<String, dynamic>>('/Student/List');
    final rawData = response.data?['data'];
    final items = <StudentDirectoryItem>[];
    if (rawData is List) {
      for (final entry in rawData) {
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

class StudentsDirectoryScreen extends ConsumerStatefulWidget {
  const StudentsDirectoryScreen({super.key});

  @override
  ConsumerState<StudentsDirectoryScreen> createState() =>
      _StudentsDirectoryScreenState();
}

class _StudentsDirectoryScreenState
    extends ConsumerState<StudentsDirectoryScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final asyncStudents = ref.watch(studentsDirectoryProvider);
    final scheme = Theme.of(context).colorScheme;
    final primaryAccent =
        AppColors.readableAccent(scheme.primary, scheme.brightness);

    return RefreshIndicator(
      color: primaryAccent,
      onRefresh: () async {
        ref.invalidate(studentsDirectoryProvider);
        await ref.read(studentsDirectoryProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md + 2,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance,
        ),
        children: [
          ShamaSearchBar(
            hintText: 'Search student, admission no, or class...',
            onChanged: (value) => setState(() => _search = value),
          ),
          const SizedBox(height: AppSpacing.md),
          asyncStudents.when(
            loading: () => const ShamaLoadingList(itemCount: 5, itemHeight: 74),
            error: (err, _) => ShamaErrorState(
              title: 'Could not load students',
              message: err is ApiException
                  ? err.message
                  : 'Unable to fetch student directory.',
              onRetry: () => ref.invalidate(studentsDirectoryProvider),
            ),
            data: (students) {
              final q = _search.trim().toLowerCase();
              final filtered = q.isEmpty
                  ? students
                  : students
                      .where(
                        (s) =>
                            s.fullName.toLowerCase().contains(q) ||
                            (s.admissionNo?.toLowerCase().contains(q) ??
                                false) ||
                            s.classLabel.toLowerCase().contains(q),
                      )
                      .toList();

              if (filtered.isEmpty) {
                return const ShamaEmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No students found',
                  message:
                      'No student records match your current search criteria.',
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShamaSectionHeader(
                    title: 'Students (${filtered.length})',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final student in filtered) ...[
                    ShamaCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      onTap: () => _showStudentQuickSheet(context, student),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor:
                                scheme.primary.withValues(alpha: 0.12),
                            child: Text(
                              student.fullName.isNotEmpty
                                  ? student.fullName[0].toUpperCase()
                                  : 'S',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: primaryAccent,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    student.classLabel,
                                    if (student.admissionNo?.isNotEmpty == true)
                                      'Adm ${student.admissionNo}',
                                  ].join(' • '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall,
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
                    const SizedBox(height: AppSpacing.sm + 2),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showStudentQuickSheet(
    BuildContext context,
    StudentDirectoryItem student,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student.fullName,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                student.classLabel,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              if (student.admissionNo?.isNotEmpty == true)
                _InfoRow(label: 'Admission No', value: student.admissionNo!),
              if (student.rollNo?.isNotEmpty == true)
                _InfoRow(label: 'Roll No', value: student.rollNo!),
              if (student.parentPhone?.isNotEmpty == true)
                _InfoRow(label: 'Guardian Phone', value: student.parentPhone!),
              if (student.status?.isNotEmpty == true)
                _InfoRow(label: 'Status', value: student.status!),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
