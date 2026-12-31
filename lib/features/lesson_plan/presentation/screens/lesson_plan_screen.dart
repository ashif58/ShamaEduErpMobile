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
import '../../data/lesson_plan_repository.dart';
import '../../domain/lesson_plan_models.dart';

class LessonPlanScreen extends ConsumerStatefulWidget {
  const LessonPlanScreen({super.key});

  @override
  ConsumerState<LessonPlanScreen> createState() => _LessonPlanScreenState();
}

class _LessonPlanScreenState extends ConsumerState<LessonPlanScreen> {
  TeacherClassSection? _selectedClass;
  DateTime _selectedDate = DateTime.now();
  List<LessonPlanItem> _items = const [];
  bool _loading = false;
  String? _error;

  Future<void> _loadPlans() async {
    final cls = _selectedClass;
    if (cls == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows =
          await ref.read(lessonPlanRepositoryProvider).fetchLessonPlans(
                classId: cls.classId,
                sectionId: cls.sectionId,
                date: _selectedDate,
              );
      if (!mounted) return;
      setState(() {
        _items = rows;
        _loading = false;
      });
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.message;
      });
    }
  }

  Future<void> _openCreateSheet(
    TeacherScope scope,
    List<SubjectItem> subjects,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LessonPlanFormSheet(
        cls: _selectedClass ?? scope.authorizedClassSections.first,
        subjects: subjects,
        date: _selectedDate,
      ),
    );
    if (saved == true && mounted) {
      await _loadPlans();
    }
  }

  Future<void> _deletePlan(LessonPlanItem item) async {
    try {
      await ref
          .read(lessonPlanRepositoryProvider)
          .deleteLessonPlan(item.lessonPlanId);
      await _loadPlans();
    } on ApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scopeAsync = ref.watch(teacherScopeProvider);
    final subjectsAsync = ref.watch(myTeachingSubjectsProvider);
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
          if (scope == null ||
              scope.authorizedClassSections.isEmpty ||
              subjects.isEmpty) {
            return null;
          }
          return FloatingActionButton.extended(
            onPressed: () => _openCreateSheet(scope, subjects),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Plan'),
          );
        },
        orElse: () => null,
      ),
      body: scopeAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: ShamaLoadingList(itemCount: 3, itemHeight: 80),
        ),
        error: (err, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load classes',
            message: err.toString(),
            onRetry: () => ref.invalidate(teacherScopeProvider),
          ),
        ),
        data: (scope) {
          if (scope == null || scope.authorizedClassSections.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ShamaEmptyState(
                icon: Icons.edit_note_rounded,
                title: 'No classes assigned yet',
                message: 'Assign a class first to manage daily lesson plans.',
              ),
            );
          }

          if (_selectedClass == null) {
            _selectedClass = scope.authorizedClassSections.first;
            WidgetsBinding.instance.addPostFrameCallback((_) => _loadPlans());
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              96,
            ),
            children: [
              DropdownButtonFormField<TeacherClassSection>(
                initialValue: _selectedClass,
                decoration: const InputDecoration(labelText: 'Class & Section'),
                items: [
                  for (final c in scope.authorizedClassSections)
                    DropdownMenuItem(value: c, child: Text(c.displayLabel)),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _selectedClass = v);
                  _loadPlans();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              ShamaCard(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 180)),
                  );
                  if (picked != null && mounted) {
                    setState(() => _selectedDate = picked);
                    await _loadPlans();
                  }
                },
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 18, color: accent),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Plan Date: ${formatDisplayDate(_selectedDate)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      'Change',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md + 2),
              if (_loading)
                const ShamaLoadingList(itemCount: 2, itemHeight: 88)
              else if (_error != null)
                ShamaErrorState(
                  title: 'Could not load lesson plans',
                  message: _error!,
                  onRetry: _loadPlans,
                )
              else if (_items.isEmpty)
                const ShamaEmptyState(
                  icon: Icons.edit_note_rounded,
                  title: 'No lesson plans for this date',
                  message: 'Tap "+ New Plan" to record your teaching plan.',
                )
              else
                for (final item in _items)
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
                                  item.topic,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              if ((subjectMap[item.subjectId] ?? '').isNotEmpty)
                                ShamaStatusBadge(
                                  label: subjectMap[item.subjectId]!,
                                  variant: ShamaBadgeVariant.info,
                                ),
                            ],
                          ),
                          if (item.objectives.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Objectives: ${item.objectives}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                          if (item.homeworkNote.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Homework: ${item.homeworkNote}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => _deletePlan(item),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _LessonPlanFormSheet extends ConsumerStatefulWidget {
  const _LessonPlanFormSheet({
    required this.cls,
    required this.subjects,
    required this.date,
  });

  final TeacherClassSection cls;
  final List<SubjectItem> subjects;
  final DateTime date;

  @override
  ConsumerState<_LessonPlanFormSheet> createState() =>
      _LessonPlanFormSheetState();
}

class _LessonPlanFormSheetState extends ConsumerState<_LessonPlanFormSheet> {
  final _topicController = TextEditingController();
  final _objectivesController = TextEditingController();
  final _homeworkController = TextEditingController();
  late SubjectItem _selectedSubject;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedSubject = widget.subjects.first;
  }

  @override
  void dispose() {
    _topicController.dispose();
    _objectivesController.dispose();
    _homeworkController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a lesson topic.')),
      );
      return;
    }
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    if (yearId == null || yearId <= 0) return;

    setState(() => _saving = true);
    try {
      await ref.read(lessonPlanRepositoryProvider).saveLessonPlan(
            classId: widget.cls.classId,
            sectionId: widget.cls.sectionId,
            subjectId: _selectedSubject.subjectId,
            academicYearId: yearId,
            planDate: widget.date,
            topic: topic,
            objectives: _objectivesController.text.trim(),
            homeworkNote: _homeworkController.text.trim(),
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
              'New Lesson Plan (${widget.cls.displayLabel})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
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
              controller: _topicController,
              decoration: const InputDecoration(labelText: 'Topic'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _objectivesController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Objectives'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _homeworkController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Homework Note'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ShamaButton(
                label: 'Save Lesson Plan',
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
