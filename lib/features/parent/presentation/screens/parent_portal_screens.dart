import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../portal_shared/domain/portal_models.dart';
import '../../../portal_shared/presentation/widgets/portal_widgets.dart';
import '../../../shell/data/parent_child.dart';
import '../../../shell/presentation/widgets/child_switcher_sheet.dart';
import '../../data/parent_portal_repository.dart';

class _ActiveChildBanner extends ConsumerWidget {
  const _ActiveChildBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenState = ref.watch(parentChildrenProvider);
    final child = childrenState.selectedChild;
    if (child == null) return const SizedBox.shrink();

    return ShamaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      onTap: childrenState.children.length > 1
          ? () => showChildSwitcherSheet(context, ref)
          : null,
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            child: Text(
              child.fullName.isNotEmpty
                  ? child.fullName[0].toUpperCase()
                  : 'S',
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.fullName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  child.classLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (childrenState.children.length > 1)
            Text(
              'Switch',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
        ],
      ),
    );
  }
}

final _parentAttendanceProvider = FutureProvider.autoDispose
    .family<PortalAttendanceSummary, ({int studentId, int month, int year})>(
        (ref, key) {
  return ref
      .watch(parentPortalRepositoryProvider)
      .getAttendance(key.studentId, month: key.month, year: key.year);
});

final _parentFeesProvider =
    FutureProvider.autoDispose.family<PortalFeesSummary, int>((ref, id) {
  return ref.watch(parentPortalRepositoryProvider).getFees(id);
});

final _parentHomeworkProvider = FutureProvider.autoDispose
    .family<List<PortalHomeworkItem>, int>((ref, id) {
  return ref.watch(parentPortalRepositoryProvider).getHomework(id);
});

final _parentTimetableProvider =
    FutureProvider.autoDispose.family<PortalTimetableData, int>((ref, id) {
  return ref.watch(parentPortalRepositoryProvider).getTimetable(id);
});

final _parentResultsProvider =
    FutureProvider.autoDispose.family<List<PortalExamResult>, int>((ref, id) {
  return ref.watch(parentPortalRepositoryProvider).getResults(id);
});

final _parentNoticesProvider =
    FutureProvider.autoDispose.family<List<PortalNoticeItem>, int>((ref, id) {
  return ref.watch(parentPortalRepositoryProvider).getNotices(id);
});

final _parentLeavesProvider =
    FutureProvider.autoDispose.family<List<PortalLeaveItem>, int>((ref, id) {
  return ref.watch(parentPortalRepositoryProvider).getLeaves(id);
});

class _NoChildState extends ConsumerWidget {
  const _NoChildState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(parentChildrenProvider);
    if (state.isLoading) {
      return const ShamaLoadingList(itemCount: 3);
    }
    if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ShamaErrorState(
          title: 'Could not load linked children',
          message: state.errorMessage!,
          onRetry: () => ref.read(parentChildrenProvider.notifier).load(),
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: ShamaEmptyState(
        icon: Icons.child_care_outlined,
        title: 'No linked child found',
        message: 'Ask your school administrator to link your child profile.',
      ),
    );
  }
}

Widget _noChildPlaceholder() => const _NoChildState();

class ParentAttendanceScreen extends ConsumerStatefulWidget {
  const ParentAttendanceScreen({super.key});

  @override
  ConsumerState<ParentAttendanceScreen> createState() =>
      _ParentAttendanceScreenState();
}

class _ParentAttendanceScreenState
    extends ConsumerState<ParentAttendanceScreen> {
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  void _shift(int delta) {
    final d = DateTime(_year, _month + delta, 1);
    setState(() {
      _month = d.month;
      _year = d.year;
    });
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(parentChildrenProvider).selectedChild;
    if (child == null) return _noChildPlaceholder();

    final key = (studentId: child.studentId, month: _month, year: _year);
    final async = ref.watch(_parentAttendanceProvider(key));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_parentAttendanceProvider(key)),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load attendance',
            message: e.toString(),
            onRetry: () => ref.invalidate(_parentAttendanceProvider(key)),
          ),
        ),
        data: (summary) => PortalAttendanceView(
          summary: summary,
          headerWidget: const _ActiveChildBanner(),
          onPrevMonth: () => _shift(-1),
          onNextMonth: () => _shift(1),
        ),
      ),
    );
  }
}

class ParentFeesScreen extends ConsumerWidget {
  const ParentFeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(parentChildrenProvider).selectedChild;
    if (child == null) return _noChildPlaceholder();

    final async = ref.watch(_parentFeesProvider(child.studentId));
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(_parentFeesProvider(child.studentId)),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load fees',
            message: e.toString(),
            onRetry: () =>
                ref.invalidate(_parentFeesProvider(child.studentId)),
          ),
        ),
        data: (fees) => PortalFeesView(
          fees: fees,
          headerWidget: const _ActiveChildBanner(),
        ),
      ),
    );
  }
}

class ParentHomeworkScreen extends ConsumerWidget {
  const ParentHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(parentChildrenProvider).selectedChild;
    if (child == null) return _noChildPlaceholder();

    final async = ref.watch(_parentHomeworkProvider(child.studentId));
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(_parentHomeworkProvider(child.studentId)),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load homework',
            message: e.toString(),
            onRetry: () =>
                ref.invalidate(_parentHomeworkProvider(child.studentId)),
          ),
        ),
        data: (items) => PortalHomeworkListView(
          items: items,
          headerWidget: const _ActiveChildBanner(),
        ),
      ),
    );
  }
}

class ParentTimetableScreen extends ConsumerWidget {
  const ParentTimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(parentChildrenProvider).selectedChild;
    if (child == null) return _noChildPlaceholder();

    final async = ref.watch(_parentTimetableProvider(child.studentId));
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(_parentTimetableProvider(child.studentId)),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load timetable',
            message: e.toString(),
            onRetry: () =>
                ref.invalidate(_parentTimetableProvider(child.studentId)),
          ),
        ),
        data: (data) => PortalTimetableView(
          data: data,
          headerWidget: const _ActiveChildBanner(),
        ),
      ),
    );
  }
}

class ParentResultsScreen extends ConsumerWidget {
  const ParentResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(parentChildrenProvider).selectedChild;
    if (child == null) return _noChildPlaceholder();

    final async = ref.watch(_parentResultsProvider(child.studentId));
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(_parentResultsProvider(child.studentId)),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load results',
            message: e.toString(),
            onRetry: () =>
                ref.invalidate(_parentResultsProvider(child.studentId)),
          ),
        ),
        data: (results) => PortalResultsView(
          results: results,
          headerWidget: const _ActiveChildBanner(),
        ),
      ),
    );
  }
}

class ParentNoticesScreen extends ConsumerWidget {
  const ParentNoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(parentChildrenProvider).selectedChild;
    if (child == null) return _noChildPlaceholder();

    final async = ref.watch(_parentNoticesProvider(child.studentId));
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(_parentNoticesProvider(child.studentId)),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load notices',
            message: e.toString(),
            onRetry: () =>
                ref.invalidate(_parentNoticesProvider(child.studentId)),
          ),
        ),
        data: (notices) => PortalNoticesListView(
          notices: notices,
          headerWidget: const _ActiveChildBanner(),
        ),
      ),
    );
  }
}

class ParentLeavesScreen extends ConsumerWidget {
  const ParentLeavesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(parentChildrenProvider).selectedChild;
    if (child == null) return _noChildPlaceholder();

    final async = ref.watch(_parentLeavesProvider(child.studentId));

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async =>
            ref.invalidate(_parentLeavesProvider(child.studentId)),
        child: async.when(
          loading: () => const ShamaLoadingList(itemCount: 3),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ShamaErrorState(
              title: 'Could not load leave requests',
              message: e.toString(),
              onRetry: () =>
                  ref.invalidate(_parentLeavesProvider(child.studentId)),
            ),
          ),
          data: (leaves) => PortalLeavesListView(
            leaves: leaves,
            headerWidget: const _ActiveChildBanner(),
            onCancel: (leave) async {
              try {
                await ref
                    .read(parentPortalRepositoryProvider)
                    .cancelLeave(leave.leaveId);
                ref.invalidate(_parentLeavesProvider(child.studentId));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Leave request cancelled.')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not cancel: $e')),
                  );
                }
              }
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final input = await showPortalApplyLeaveSheet(context);
          if (input == null) return;
          try {
            await ref.read(parentPortalRepositoryProvider).applyLeave(
                  studentId: child.studentId,
                  startDate: input.start,
                  endDate: input.end,
                  leaveType: input.type,
                  reason: input.reason,
                );
            ref.invalidate(_parentLeavesProvider(child.studentId));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Leave application submitted.')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not submit leave: $e')),
              );
            }
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Apply Leave'),
      ),
    );
  }
}
