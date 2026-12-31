import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_app_bar.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../teacher/domain/teacher_models.dart';
import '../../../teacher/presentation/controllers/teacher_controller.dart';
import '../../data/exam_repository.dart';
import '../../domain/exam_models.dart';

class TeacherExamsScreen extends ConsumerStatefulWidget {
  const TeacherExamsScreen({super.key});

  @override
  ConsumerState<TeacherExamsScreen> createState() => _TeacherExamsScreenState();
}

class _TeacherExamsScreenState extends ConsumerState<TeacherExamsScreen> {
  TeacherClassSection? _selectedClass;
  List<ExamItem> _exams = const [];
  bool _loadingExams = false;
  String? _error;

  Future<void> _loadExams() async {
    final cls = _selectedClass;
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    if (cls == null || yearId == null || yearId <= 0) return;

    setState(() {
      _loadingExams = true;
      _error = null;
    });
    try {
      final rows = await ref.read(examRepositoryProvider).fetchExams(
            classId: cls.classId,
            academicYearId: yearId,
          );
      if (!mounted) return;
      setState(() {
        _exams = rows;
        _loadingExams = false;
      });
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() {
        _loadingExams = false;
        _error = err.message;
      });
    }
  }

  void _openExamSubjects(ExamItem exam) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ExamSubjectsScreen(exam: exam),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scopeAsync = ref.watch(teacherScopeProvider);
    final scheme = Theme.of(context).colorScheme;

    return scopeAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: ShamaLoadingList(itemCount: 3, itemHeight: 76),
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
              icon: Icons.assignment_outlined,
              title: 'No classes assigned yet',
              message:
                  'Exams for your assigned classes and subjects will appear here.',
            ),
          );
        }

        if (_selectedClass == null) {
          _selectedClass = scope.authorizedClassSections.first;
          WidgetsBinding.instance.addPostFrameCallback((_) => _loadExams());
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.bottomBarClearance,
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
                _loadExams();
              },
            ),
            const SizedBox(height: AppSpacing.md + 2),
            if (_loadingExams)
              const ShamaLoadingList(itemCount: 3, itemHeight: 76)
            else if (_error != null)
              ShamaErrorState(
                title: 'Could not load exams',
                message: _error!,
                onRetry: _loadExams,
              )
            else if (_exams.isEmpty)
              const ShamaEmptyState(
                icon: Icons.assignment_outlined,
                title: 'No exams scheduled',
                message:
                    'There are no exams configured for this class in the active academic year.',
              )
            else
              for (final exam in _exams)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ShamaCard(
                    onTap: () => _openExamSubjects(exam),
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
                            Icons.assignment_turned_in_rounded,
                            color: context.brand.brandAccent,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exam.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                exam.isResultPublished
                                    ? 'Published (Locked)'
                                    : 'Tap to view subjects & enter marks',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (exam.isResultPublished)
                          const ShamaStatusBadge(
                            label: 'LOCKED',
                            variant: ShamaBadgeVariant.pending,
                          )
                        else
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
    );
  }
}

class _ExamSubjectsScreen extends ConsumerWidget {
  const _ExamSubjectsScreen({required this.exam});

  final ExamItem exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final future =
        ref.read(examRepositoryProvider).fetchExamSubjects(exam.examId);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: ShamaAppBar(title: exam.name, showBackButton: true),
      body: FutureBuilder<List<ExamSubjectItem>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ShamaLoadingList(itemCount: 3, itemHeight: 74),
            );
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ShamaErrorState(
                title: 'Could not load subjects',
                message: snapshot.error.toString(),
              ),
            );
          }
          final subjects = snapshot.data ?? const [];
          if (subjects.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ShamaEmptyState(
                icon: Icons.menu_book_outlined,
                title: 'No subjects configured',
                message: 'Ask your exam coordinator to add subject papers.',
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: subjects.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final sub = subjects[i];
              return ShamaCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _MarksEntryScreen(
                      exam: exam,
                      subject: sub,
                    ),
                  ),
                ),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sub.subjectName.isNotEmpty
                                ? sub.subjectName
                                : 'Subject #${sub.subjectId}',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sub.hasPractical
                                ? 'Theory: ${sub.maxTheoryMarks.toStringAsFixed(0)} • Practical: ${sub.maxPracticalMarks.toStringAsFixed(0)}'
                                : 'Max Theory Marks: ${sub.maxTheoryMarks.toStringAsFixed(0)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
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
              );
            },
          );
        },
      ),
    );
  }
}

class _MarksEntryScreen extends ConsumerStatefulWidget {
  const _MarksEntryScreen({
    required this.exam,
    required this.subject,
  });

  final ExamItem exam;
  final ExamSubjectItem subject;

  @override
  ConsumerState<_MarksEntryScreen> createState() => _MarksEntryScreenState();
}

class _MarksEntryScreenState extends ConsumerState<_MarksEntryScreen> {
  List<MarksSheetRow> _rows = const [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSheet();
  }

  Future<void> _loadSheet() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ref.read(examRepositoryProvider).fetchMarksSheet(
            examId: widget.exam.examId,
            examSubjectId: widget.subject.examSubjectId,
          );
      if (!mounted) return;
      setState(() {
        _rows = rows;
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

  void _updateRow(int index, MarksSheetRow updated) {
    setState(() {
      final copy = [..._rows];
      copy[index] = updated;
      _rows = copy;
    });
  }

  Future<void> _saveMarks() async {
    if (_saving || widget.exam.isResultPublished) return;

    // Validate bounds client-side before sending
    for (final r in _rows) {
      if (!r.isTheoryAbsent &&
          r.theoryMarks != null &&
          (r.theoryMarks! < 0 ||
              r.theoryMarks! > widget.subject.maxTheoryMarks)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Invalid theory marks for ${r.studentName} (0–${widget.subject.maxTheoryMarks.toStringAsFixed(0)}).',
            ),
          ),
        );
        return;
      }
      if (widget.subject.hasPractical &&
          !r.isPracticalAbsent &&
          r.practicalMarks != null &&
          (r.practicalMarks! < 0 ||
              r.practicalMarks! > widget.subject.maxPracticalMarks)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Invalid practical marks for ${r.studentName} (0–${widget.subject.maxPracticalMarks.toStringAsFixed(0)}).',
            ),
          ),
        );
        return;
      }
    }

    setState(() => _saving = true);
    try {
      final msg = await ref.read(examRepositoryProvider).enterMarks(
            examId: widget.exam.examId,
            examSubjectId: widget.subject.examSubjectId,
            rows: _rows,
          );
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      await _loadSheet();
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
    final locked = widget.exam.isResultPublished;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: ShamaAppBar(
        title: widget.subject.subjectName.isNotEmpty
            ? widget.subject.subjectName
            : 'Marks Entry',
        showBackButton: true,
      ),
      bottomNavigationBar: _rows.isEmpty || locked
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ShamaButton(
                  label: 'Save Marks',
                  isLoading: _saving,
                  onPressed: _saveMarks,
                ),
              ),
            ),
      body: _loading
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ShamaLoadingList(itemCount: 5, itemHeight: 82),
            )
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ShamaErrorState(
                    title: 'Could not load marks sheet',
                    message: _error!,
                    onRetry: _loadSheet,
                  ),
                )
              : _rows.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: ShamaEmptyState(
                        icon: Icons.groups_outlined,
                        title: 'No students found',
                        message:
                            'No enrolled students were found for this exam subject.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: _rows.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final r = _rows[index];
                        final readOnly = locked || r.isVerified;
                        return ShamaCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.rollNo.isNotEmpty
                                          ? '${r.rollNo}. ${r.studentName}'
                                          : r.studentName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  if (readOnly)
                                    const ShamaStatusBadge(
                                      label: 'LOCKED',
                                      variant: ShamaBadgeVariant.pending,
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      key: ValueKey(
                                        'th_${r.studentId}_${r.isTheoryAbsent}',
                                      ),
                                      enabled: !readOnly && !r.isTheoryAbsent,
                                      initialValue: r.isTheoryAbsent
                                          ? ''
                                          : (r.theoryMarks?.toString() ?? ''),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: InputDecoration(
                                        labelText:
                                            'Theory (/${widget.subject.maxTheoryMarks.toStringAsFixed(0)})',
                                        isDense: true,
                                      ),
                                      onChanged: (val) {
                                        final parsed = double.tryParse(val);
                                        _updateRow(
                                          index,
                                          r.copyWith(
                                            theoryMarks: parsed,
                                            clearTheory: val.trim().isEmpty,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  FilterChip(
                                    label: const Text('AB'),
                                    selected: r.isTheoryAbsent,
                                    onSelected: readOnly
                                        ? null
                                        : (sel) => _updateRow(
                                              index,
                                              r.copyWith(
                                                isTheoryAbsent: sel,
                                                clearTheory: sel,
                                              ),
                                            ),
                                  ),
                                ],
                              ),
                              if (widget.subject.hasPractical) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        key: ValueKey(
                                          'pr_${r.studentId}_${r.isPracticalAbsent}',
                                        ),
                                        enabled:
                                            !readOnly && !r.isPracticalAbsent,
                                        initialValue: r.isPracticalAbsent
                                            ? ''
                                            : (r.practicalMarks?.toString() ??
                                                ''),
                                        keyboardType: const TextInputType
                                            .numberWithOptions(
                                          decimal: true,
                                        ),
                                        decoration: InputDecoration(
                                          labelText:
                                              'Practical (/${widget.subject.maxPracticalMarks.toStringAsFixed(0)})',
                                          isDense: true,
                                        ),
                                        onChanged: (val) {
                                          final parsed = double.tryParse(val);
                                          _updateRow(
                                            index,
                                            r.copyWith(
                                              practicalMarks: parsed,
                                              clearPractical:
                                                  val.trim().isEmpty,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    FilterChip(
                                      label: const Text('AB'),
                                      selected: r.isPracticalAbsent,
                                      onSelected: readOnly
                                          ? null
                                          : (sel) => _updateRow(
                                                index,
                                                r.copyWith(
                                                  isPracticalAbsent: sel,
                                                  clearPractical: sel,
                                                ),
                                              ),
                                    ),
                                  ],
                                ),
                              ],
                              if (readOnly)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    'Verified or published — contact exam admin for changes.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}
