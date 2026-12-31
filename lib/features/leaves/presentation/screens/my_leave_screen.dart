import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../teacher/presentation/controllers/teacher_controller.dart';
import '../../data/leave_repository.dart';
import '../../domain/leave_models.dart';

class MyLeaveScreen extends ConsumerStatefulWidget {
  const MyLeaveScreen({super.key});

  @override
  ConsumerState<MyLeaveScreen> createState() => _MyLeaveScreenState();
}

class _MyLeaveScreenState extends ConsumerState<MyLeaveScreen> {
  List<LeaveTypeItem> _types = const [];
  List<LeaveBalanceItem> _balances = const [];
  List<LeaveApplicationItem> _applications = const [];
  int? _loadedPersonId;
  bool _loading = false;
  String? _error;

  Future<void> _loadAll(int personId) async {
    setState(() {
      _loading = true;
      _error = null;
      _loadedPersonId = personId;
    });
    try {
      final repo = ref.read(leaveRepositoryProvider);
      final results = await Future.wait([
        repo.fetchLeaveTypes(),
        repo.fetchBalances(personId: personId, year: DateTime.now().year),
        repo.fetchApplications(personId: personId),
      ]);
      if (!mounted) return;
      setState(() {
        _types = results[0] as List<LeaveTypeItem>;
        _balances = results[1] as List<LeaveBalanceItem>;
        _applications = results[2] as List<LeaveApplicationItem>;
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

  Future<void> _openApplySheet(int personId) async {
    if (_types.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No leave types configured by your school yet.'),
        ),
      );
      return;
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ApplyLeaveSheet(personId: personId, types: _types),
    );
    if (saved == true && mounted) {
      await _loadAll(personId);
    }
  }

  Future<void> _cancelApplication(int personId, LeaveApplicationItem app) async {
    try {
      await ref.read(leaveRepositoryProvider).cancelLeave(app.applicationId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Leave application cancelled.')),
      );
      await _loadAll(personId);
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
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return scopeAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: ShamaLoadingList(itemCount: 3, itemHeight: 78),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ShamaErrorState(
          title: 'Could not load profile',
          message: err.toString(),
          onRetry: () => ref.invalidate(teacherScopeProvider),
        ),
      ),
      data: (scope) {
        if (scope == null || scope.personId <= 0) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: ShamaEmptyState(
              icon: Icons.beach_access_rounded,
              title: 'No staff profile linked',
              message:
                  'Ask your school administrator to link your account to a teacher profile to apply for leave.',
            ),
          );
        }

        if (_loadedPersonId != scope.personId) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _loadAll(scope.personId));
        }

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openApplySheet(scope.personId),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Apply Leave'),
          ),
          body: RefreshIndicator(
            color: accent,
            onRefresh: () => _loadAll(scope.personId),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                96,
              ),
              children: [
                if (_loading)
                  const ShamaLoadingList(itemCount: 3, itemHeight: 78)
                else if (_error != null)
                  ShamaErrorState(
                    title: 'Could not load leave data',
                    message: _error!,
                    onRetry: () => _loadAll(scope.personId),
                  )
                else ...[
                  const ShamaSectionHeader(title: 'Leave Balances'),
                  const SizedBox(height: AppSpacing.sm),
                  if (_balances.isEmpty)
                    const ShamaEmptyState(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'No leave balances initialized',
                      message:
                          'Leave balances will appear once HR sets opening balances for this year.',
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final b in _balances)
                          SizedBox(
                            width: (MediaQuery.sizeOf(context).width -
                                    AppSpacing.lg * 2 -
                                    AppSpacing.sm) /
                                2,
                            child: ShamaCard(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.leaveTypeName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${b.available.toStringAsFixed(1)} left',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  const ShamaSectionHeader(title: 'My Applications'),
                  const SizedBox(height: AppSpacing.sm),
                  if (_applications.isEmpty)
                    const ShamaEmptyState(
                      icon: Icons.event_busy_outlined,
                      title: 'No leave applications yet',
                      message: 'Tap "+ Apply Leave" to submit a new request.',
                    )
                  else
                    for (final app in _applications)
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
                                      app.leaveTypeName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  ShamaStatusBadge(
                                    label: app.status.toUpperCase(),
                                    variant: switch (app.status.toUpperCase()) {
                                      'APPROVED' => ShamaBadgeVariant.active,
                                      'REJECTED' => ShamaBadgeVariant.danger,
                                      'CANCELLED' => ShamaBadgeVariant.neutral,
                                      _ => ShamaBadgeVariant.pending,
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${app.fromDate.split('T').first} → ${app.toDate.split('T').first} (${app.days.toStringAsFixed(1)} day)',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              if (app.reason.trim().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  app.reason,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              if (app.isPending)
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: TextButton(
                                    onPressed: () =>
                                        _cancelApplication(scope.personId, app),
                                    child: const Text('Cancel Request'),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ApplyLeaveSheet extends ConsumerStatefulWidget {
  const _ApplyLeaveSheet({
    required this.personId,
    required this.types,
  });

  final int personId;
  final List<LeaveTypeItem> types;

  @override
  ConsumerState<_ApplyLeaveSheet> createState() => _ApplyLeaveSheetState();
}

class _ApplyLeaveSheetState extends ConsumerState<_ApplyLeaveSheet> {
  final _reasonController = TextEditingController();
  late LeaveTypeItem _selectedType;
  DateTime _fromDate = DateTime.now().add(const Duration(days: 1));
  DateTime _toDate = DateTime.now().add(const Duration(days: 1));
  LeaveDaysPreview? _preview;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.types.first;
    _refreshPreview();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _refreshPreview() async {
    try {
      final p = await ref.read(leaveRepositoryProvider).previewDays(
            leaveTypeId: _selectedType.leaveTypeId,
            fromDate: _fromDate,
            toDate: _toDate,
          );
      if (!mounted) return;
      setState(() => _preview = p);
    } catch (_) {
      if (!mounted) return;
      setState(() => _preview = null);
    }
  }

  Future<void> _submit() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a reason for leave.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(leaveRepositoryProvider).applyLeave(
            personId: widget.personId,
            leaveTypeId: _selectedType.leaveTypeId,
            fromDate: _fromDate,
            toDate: _toDate,
            reason: reason,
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
              'Apply for Leave',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<LeaveTypeItem>(
              initialValue: _selectedType,
              decoration: const InputDecoration(labelText: 'Leave Type'),
              items: [
                for (final t in widget.types)
                  DropdownMenuItem(value: t, child: Text(t.name)),
              ],
              onChanged: (v) {
                if (v == null) return;
                setState(() => _selectedType = v);
                _refreshPreview();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('From'),
                    subtitle: Text(formatDisplayDate(_fromDate)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _fromDate,
                        firstDate:
                            DateTime.now().subtract(const Duration(days: 30)),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked == null || !mounted) return;
                      setState(() {
                        _fromDate = picked;
                        if (_toDate.isBefore(picked)) _toDate = picked;
                      });
                      await _refreshPreview();
                    },
                  ),
                ),
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('To'),
                    subtitle: Text(formatDisplayDate(_toDate)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _toDate,
                        firstDate: _fromDate,
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked == null || !mounted) return;
                      setState(() => _toDate = picked);
                      await _refreshPreview();
                    },
                  ),
                ),
              ],
            ),
            if (_preview != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  'Deductible days: ${_preview!.deductibleDays.toStringAsFixed(1)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Reason'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ShamaButton(
                label: 'Submit Leave Request',
                isLoading: _saving,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
