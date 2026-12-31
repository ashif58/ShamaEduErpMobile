import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../teacher/domain/teacher_models.dart';
import '../../../teacher/presentation/controllers/teacher_controller.dart';
import '../../data/homework_repository.dart';
import '../../domain/homework_models.dart';

class HomeworkScreen extends ConsumerStatefulWidget {
  const HomeworkScreen({super.key});

  @override
  ConsumerState<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends ConsumerState<HomeworkScreen> {
  int? _selectedClassId;

  Future<void> _openCreateSheet(
    TeacherScope scope,
    List<SubjectItem> subjects, {
    HomeworkItem? existing,
  }) async {
    if (scope.authorizedClassSections.isEmpty || subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No assigned classes or subjects found yet.'),
        ),
      );
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _HomeworkFormSheet(
        scope: scope,
        subjects: subjects,
        existing: existing,
      ),
    );
    if (saved == true && mounted) {
      ref.invalidate(homeworkListProvider(_selectedClassId));
    }
  }

  Future<void> _deleteHomework(HomeworkItem hw) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Homework'),
        content: Text('Delete "${hw.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(homeworkRepositoryProvider).deleteHomework(hw.homeworkId);
      ref.invalidate(homeworkListProvider(_selectedClassId));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Homework deleted.')),
      );
    } on ApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    }
  }

  void _openSubmissions(HomeworkItem hw) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _SubmissionsSheet(homework: hw),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scopeAsync = ref.watch(teacherScopeProvider);
    final subjectsAsync = ref.watch(myTeachingSubjectsProvider);
    final listAsync = ref.watch(homeworkListProvider(_selectedClassId));
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    final subjectMap = <int, String>{
      for (final s in subjectsAsync.valueOrNull ?? const <SubjectItem>[])
        s.subjectId: s.name,
    };

    return Scaffold(
      floatingActionButton: scopeAsync.maybeWhen(
        data: (scope) {
          final subjects = subjectsAsync.valueOrNull ?? const <SubjectItem>[];
          if (scope == null || scope.authorizedClassSections.isEmpty) {
            return null;
          }
          return FloatingActionButton.extended(
            onPressed: () => _openCreateSheet(scope, subjects),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Assign'),
          );
        },
        orElse: () => null,
      ),
      body: RefreshIndicator(
        color: accent,
        onRefresh: () async {
          ref.invalidate(homeworkListProvider(_selectedClassId));
          await ref.read(homeworkListProvider(_selectedClassId).future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            96,
          ),
          children: [
            // Class filter chips
            scopeAsync.maybeWhen(
              data: (scope) {
                if (scope == null || scope.authorizedClassSections.isEmpty) {
                  return const SizedBox.shrink();
                }
                final uniqueClasses = <int, String>{
                  for (final c in scope.authorizedClassSections)
                    c.classId: c.className,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: ChoiceChip(
                            label: const Text('All Classes'),
                            selected: _selectedClassId == null,
                            onSelected: (_) =>
                                setState(() => _selectedClassId = null),
                          ),
                        ),
                        for (final entry in uniqueClasses.entries)
                          Padding(
                            padding:
                                const EdgeInsets.only(right: AppSpacing.sm),
                            child: ChoiceChip(
                              label: Text(entry.value),
                              selected: _selectedClassId == entry.key,
                              onSelected: (_) =>
                                  setState(() => _selectedClassId = entry.key),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),
            listAsync.when(
              loading: () =>
                  const ShamaLoadingList(itemCount: 3, itemHeight: 96),
              error: (err, _) => ShamaErrorState(
                title: 'Could not load homework',
                message: err.toString(),
                onRetry: () =>
                    ref.invalidate(homeworkListProvider(_selectedClassId)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const ShamaEmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'No homework assigned yet',
                    message:
                        'Tap "+ Assign" to post homework for your assigned classes.',
                  );
                }
                return Column(
                  children: [
                    for (final hw in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ShamaCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      hw.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  if ((subjectMap[hw.subjectId] ?? '')
                                      .isNotEmpty)
                                    ShamaStatusBadge(
                                      label: subjectMap[hw.subjectId]!,
                                      variant: ShamaBadgeVariant.info,
                                    ),
                                ],
                              ),
                              if (hw.description.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  hw.description,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: scheme.onSurfaceVariant),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Icon(
                                    Icons.event_outlined,
                                    size: 14,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Due: ${hw.dueDate.split('T').first}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                            color: scheme.onSurfaceVariant),
                                  ),
                                  const Spacer(),
                                  TextButton.icon(
                                    onPressed: () => _openSubmissions(hw),
                                    icon: const Icon(
                                      Icons.fact_check_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Submissions'),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                    ),
                                    onPressed: () => _deleteHomework(hw),
                                  ),
                                ],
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
      ),
    );
  }
}

class _HomeworkFormSheet extends ConsumerStatefulWidget {
  const _HomeworkFormSheet({
    required this.scope,
    required this.subjects,
    this.existing,
  });

  final TeacherScope scope;
  final List<SubjectItem> subjects;
  final HomeworkItem? existing;

  @override
  ConsumerState<_HomeworkFormSheet> createState() => _HomeworkFormSheetState();
}

class _HomeworkFormSheetState extends ConsumerState<_HomeworkFormSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  late TeacherClassSection _selectedClass;
  late SubjectItem _selectedSubject;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedClass = widget.scope.authorizedClassSections.first;
    _selectedSubject = widget.subjects.first;
    if (widget.existing != null) {
      _titleController.text = widget.existing!.title;
      _descController.text = widget.existing!.description;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a homework title.')),
      );
      return;
    }
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    if (yearId == null || yearId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active academic year selected.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(homeworkRepositoryProvider).saveHomework(
            homeworkId: widget.existing?.homeworkId ?? 0,
            classId: _selectedClass.classId,
            sectionId: _selectedClass.sectionId,
            subjectId: _selectedSubject.subjectId,
            academicYearId: yearId,
            title: title,
            description: _descController.text.trim(),
            dueDate: _dueDate,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? 'Assign Homework' : 'Edit Homework',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<TeacherClassSection>(
              initialValue: _selectedClass,
              decoration: const InputDecoration(labelText: 'Class & Section'),
              items: [
                for (final c in widget.scope.authorizedClassSections)
                  DropdownMenuItem(value: c, child: Text(c.displayLabel)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedClass = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<SubjectItem>(
              initialValue: _selectedSubject,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: [
                for (final s in widget.subjects)
                  DropdownMenuItem(value: s, child: Text(s.name)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedSubject = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Instructions'),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Due Date'),
              subtitle: Text(formatDisplayDate(_dueDate)),
              trailing: const Icon(Icons.calendar_today_rounded),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 7)),
                  lastDate: DateTime.now().add(const Duration(days: 180)),
                );
                if (picked != null && mounted) {
                  setState(() => _dueDate = picked);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ShamaButton(
                label: 'Save Homework',
                isLoading: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmissionsSheet extends ConsumerWidget {
  const _SubmissionsSheet({required this.homework});

  final HomeworkItem homework;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final future = ref
        .read(homeworkRepositoryProvider)
        .fetchSubmissions(homework.homeworkId);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: FutureBuilder<List<HomeworkSubmissionItem>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return ShamaErrorState(
                title: 'Could not load submissions',
                message: snapshot.error.toString(),
              );
            }
            final items = snapshot.data ?? const [];
            if (items.isEmpty) {
              return const ShamaEmptyState(
                icon: Icons.inbox_outlined,
                title: 'No submissions yet',
                message:
                    'Student submissions for this homework will appear here.',
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Submissions • ${homework.title}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (_, i) {
                      final s = items[i];
                      return ShamaCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Student #${s.studentId}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                ShamaStatusBadge(
                                  label: s.status.isNotEmpty
                                      ? s.status.toUpperCase()
                                      : 'SUBMITTED',
                                  variant: ShamaBadgeVariant.active,
                                ),
                              ],
                            ),
                            if (s.submissionText.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(s.submissionText),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
