import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../portal_shared/domain/portal_models.dart';
import '../../../portal_shared/presentation/widgets/portal_widgets.dart';
import '../../data/student_portal_repository.dart';

final _studentProfileProvider =
    FutureProvider.autoDispose<PortalProfile>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getMyProfile();
});

final _studentTimetableProvider =
    FutureProvider.autoDispose<PortalTimetableData>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getTimetable();
});

final _studentHomeworkProvider =
    FutureProvider.autoDispose<List<PortalHomeworkItem>>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getHomework();
});

final _studentAttendanceProvider = FutureProvider.autoDispose
    .family<PortalAttendanceSummary, ({int month, int year})>((ref, key) {
  return ref
      .watch(studentPortalRepositoryProvider)
      .getAttendance(month: key.month, year: key.year);
});

final _studentHallTicketsProvider =
    FutureProvider.autoDispose<List<PortalHallTicketItem>>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getHallTickets();
});

final _studentResultsProvider =
    FutureProvider.autoDispose<List<PortalExamResult>>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getResults();
});

final _studentNoticesProvider =
    FutureProvider.autoDispose<List<PortalNoticeItem>>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getNotices();
});

final _studentLeavesProvider =
    FutureProvider.autoDispose<List<PortalLeaveItem>>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getLeaves();
});

final _studentFeesProvider =
    FutureProvider.autoDispose<PortalFeesSummary>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getFees();
});

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenModule,
  });

  final ValueChanged<String> onNavigateTab;
  final ValueChanged<String> onOpenModule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(_studentProfileProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(_studentProfileProvider);
        ref.invalidate(_studentHomeworkProvider);
        ref.invalidate(_studentNoticesProvider);
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          profileAsync.when(
            loading: () =>
                const ShamaLoadingList(itemCount: 1, itemHeight: 112),
            error: (e, _) => ShamaErrorState(
              title: 'Could not load profile',
              message: e.toString(),
              onRetry: () => ref.invalidate(_studentProfileProvider),
            ),
            data: (p) => ShamaHeroCard(
              greeting: 'Welcome back',
              title: p.fullName,
              subtitle:
                  '${p.classLabel}${p.rollNo.isNotEmpty ? '  •  Roll #${p.rollNo}' : ''}',
              badges: [
                if (p.academicYearCode.isNotEmpty)
                  ShamaHeroBadgeData(
                    icon: Icons.calendar_today_rounded,
                    label: p.academicYearCode,
                  ),
                if (p.admissionNo.isNotEmpty)
                  ShamaHeroBadgeData(
                    icon: Icons.badge_outlined,
                    label: p.admissionNo,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const ShamaSectionHeader(title: 'Quick Access'),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 2.3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _QuickTile(
                icon: Icons.schedule_rounded,
                label: 'Timetable',
                onTap: () => onNavigateTab('Timetable'),
              ),
              _QuickTile(
                icon: Icons.menu_book_rounded,
                label: 'Homework',
                onTap: () => onNavigateTab('Homework'),
              ),
              _QuickTile(
                icon: Icons.assignment_turned_in_rounded,
                label: 'Exams & Results',
                onTap: () => onOpenModule('student_exams'),
              ),
              _QuickTile(
                icon: Icons.campaign_rounded,
                label: 'Notices',
                onTap: () => onNavigateTab('Notices'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ShamaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class StudentTimetableScreen extends ConsumerWidget {
  const StudentTimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_studentTimetableProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_studentTimetableProvider),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load timetable',
            message: e.toString(),
            onRetry: () => ref.invalidate(_studentTimetableProvider),
          ),
        ),
        data: (data) => PortalTimetableView(data: data),
      ),
    );
  }
}

class StudentHomeworkScreen extends ConsumerWidget {
  const StudentHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_studentHomeworkProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_studentHomeworkProvider),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load homework',
            message: e.toString(),
            onRetry: () => ref.invalidate(_studentHomeworkProvider),
          ),
        ),
        data: (items) => PortalHomeworkListView(
          items: items,
          onSubmit: (hw) async {
            final res = await _showSubmitHomeworkSheet(context, hw);
            if (res == null) return;
            try {
              await ref.read(studentPortalRepositoryProvider).submitHomework(
                    homeworkId: hw.homeworkId,
                    submissionText: res.text,
                    attachmentUrl: res.url,
                  );
              ref.invalidate(_studentHomeworkProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Homework submitted!')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Submission failed: $e')),
                );
              }
            }
          },
        ),
      ),
    );
  }
}

Future<({String text, String url})?> _showSubmitHomeworkSheet(
  BuildContext context,
  PortalHomeworkItem hw,
) {
  final textCtrl = TextEditingController(text: hw.submissionText);
  final urlCtrl = TextEditingController(text: hw.attachmentUrl);

  return showModalBottomSheet<({String text, String url})>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Submit: ${hw.title}',
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: textCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Your Answer / Notes',
                hintText: 'Write your submission here...',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: urlCtrl,
              decoration: const InputDecoration(
                labelText: 'Attachment URL (optional)',
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ShamaButton(
              label: 'Submit Homework',
              onPressed: () {
                final text = textCtrl.text.trim();
                final url = urlCtrl.text.trim();
                if (text.isEmpty && url.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Enter an answer or attachment link.'),
                    ),
                  );
                  return;
                }
                Navigator.of(ctx).pop((text: text, url: url));
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class StudentAttendanceScreen extends ConsumerStatefulWidget {
  const StudentAttendanceScreen({super.key});

  @override
  ConsumerState<StudentAttendanceScreen> createState() =>
      _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState
    extends ConsumerState<StudentAttendanceScreen> {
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
    final key = (month: _month, year: _year);
    final async = ref.watch(_studentAttendanceProvider(key));
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_studentAttendanceProvider(key)),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load attendance',
            message: e.toString(),
            onRetry: () => ref.invalidate(_studentAttendanceProvider(key)),
          ),
        ),
        data: (summary) => PortalAttendanceView(
          summary: summary,
          onPrevMonth: () => _shift(-1),
          onNextMonth: () => _shift(1),
        ),
      ),
    );
  }
}

class StudentExamsScreen extends ConsumerWidget {
  const StudentExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Results'),
              Tab(text: 'Hall Tickets'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ref.watch(_studentResultsProvider).when(
                      loading: () => const ShamaLoadingList(itemCount: 3),
                      error: (e, _) => Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: ShamaErrorState(
                          title: 'Could not load results',
                          message: e.toString(),
                          onRetry: () =>
                              ref.invalidate(_studentResultsProvider),
                        ),
                      ),
                      data: (results) => PortalResultsView(results: results),
                    ),
                ref.watch(_studentHallTicketsProvider).when(
                      loading: () => const ShamaLoadingList(itemCount: 3),
                      error: (e, _) => Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: ShamaErrorState(
                          title: 'Could not load hall tickets',
                          message: e.toString(),
                          onRetry: () =>
                              ref.invalidate(_studentHallTicketsProvider),
                        ),
                      ),
                      data: (tickets) => ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          if (tickets.isEmpty)
                            const ShamaEmptyState(
                              icon: Icons.confirmation_number_outlined,
                              title: 'No hall tickets issued',
                              message:
                                  'Issued exam admit cards will appear here.',
                            )
                          else
                            for (final t in tickets) ...[
                              ShamaCard(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t.examName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            [
                                              if (t.seatNo.isNotEmpty)
                                                'Seat: ${t.seatNo}',
                                              if (t.roomName.isNotEmpty)
                                                'Room: ${t.roomName}',
                                            ].join('  •  '),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    ShamaStatusBadge(
                                      label: t.status,
                                      variant: ShamaBadgeVariant.active,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StudentNoticesScreen extends ConsumerWidget {
  const StudentNoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_studentNoticesProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_studentNoticesProvider),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 4),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load notices',
            message: e.toString(),
            onRetry: () => ref.invalidate(_studentNoticesProvider),
          ),
        ),
        data: (notices) => PortalNoticesListView(notices: notices),
      ),
    );
  }
}

class StudentLeavesScreen extends ConsumerWidget {
  const StudentLeavesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_studentLeavesProvider);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(_studentLeavesProvider),
        child: async.when(
          loading: () => const ShamaLoadingList(itemCount: 3),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ShamaErrorState(
              title: 'Could not load leaves',
              message: e.toString(),
              onRetry: () => ref.invalidate(_studentLeavesProvider),
            ),
          ),
          data: (leaves) => PortalLeavesListView(leaves: leaves),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final input = await showPortalApplyLeaveSheet(context);
          if (input == null) return;
          try {
            await ref.read(studentPortalRepositoryProvider).applyLeave(
                  startDate: input.start,
                  endDate: input.end,
                  leaveType: input.type,
                  reason: input.reason,
                );
            ref.invalidate(_studentLeavesProvider);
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

class StudentFeesScreen extends ConsumerWidget {
  const StudentFeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_studentFeesProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_studentFeesProvider),
      child: async.when(
        loading: () => const ShamaLoadingList(itemCount: 3),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShamaErrorState(
            title: 'Could not load fee status',
            message: e.toString(),
            onRetry: () => ref.invalidate(_studentFeesProvider),
          ),
        ),
        data: (fees) => PortalFeesView(fees: fees),
      ),
    );
  }
}
