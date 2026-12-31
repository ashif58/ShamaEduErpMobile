import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_stat_card.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';

/// Live Fee Dashboard screen powered by real `DashboardsController` metrics
/// (`feeCollectionTrend` & `duesAging`). Zero hardcoded/fake numbers.
class FeesOverviewScreen extends ConsumerWidget {
  const FeesOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearState = ref.watch(academicYearProvider);
    final dashState = ref.watch(dashboardControllerProvider);
    final data = dashState.adminData;
    final scheme = Theme.of(context).colorScheme;
    final primaryAccent =
        AppColors.readableAccent(scheme.primary, scheme.brightness);

    return RefreshIndicator(
      color: primaryAccent,
      onRefresh: () async {
        final yearId = yearState.selectedYear?.academicYearId;
        if (yearId != null && yearId > 0) {
          await ref
              .read(dashboardControllerProvider.notifier)
              .loadForYear(yearId);
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md + 2,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance,
        ),
        children: [
          if (dashState.isLoading && data == null)
            const ShamaLoadingList(itemCount: 3, itemHeight: 110)
          else if (dashState.errorMessage != null)
            ShamaErrorState(
              title: 'Could not load fee metrics',
              message: dashState.errorMessage!,
              onRetry: () {
                final id = yearState.selectedYear?.academicYearId;
                if (id != null && id > 0) {
                  ref
                      .read(dashboardControllerProvider.notifier)
                      .loadForYear(id);
                }
              },
            )
          else if (data == null)
            const ShamaEmptyState(
              icon: Icons.currency_rupee_rounded,
              title: 'No fee data available',
              message:
                  'Select an active academic year to view live fee collections and overdue aging.',
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: ShamaStatCard(
                    label: 'Total Collected',
                    value: formatInr(data.totalVolume),
                    subtitle: 'Period trend volume',
                    icon: Icons.payments_outlined,
                    tone: ShamaStatTone.mint,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ShamaStatCard(
                    label: 'Total Pending',
                    value: formatInr(data.duesAging.totalPending),
                    pillLabel: data.duesAging.totalPending > 0
                        ? 'Aging Active'
                        : 'All Clear',
                    icon: Icons.account_balance_wallet_outlined,
                    tone: data.duesAging.totalPending > 0
                        ? ShamaStatTone.amber
                        : ShamaStatTone.ice,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const ShamaSectionHeader(title: 'Overdue Dues by Aging'),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: ShamaStatCard(
                    label: '0–30 Days',
                    value: formatInr(data.duesAging.bucket0To30),
                    icon: Icons.timelapse_rounded,
                    tone: ShamaStatTone.sky,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: ShamaStatCard(
                    label: '31–60 Days',
                    value: formatInr(data.duesAging.bucket31To60),
                    icon: Icons.hourglass_bottom_rounded,
                    tone: ShamaStatTone.peach,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            ShamaStatCard(
              label: '61+ Days Overdue',
              value: formatInr(data.duesAging.bucket61Plus),
              subtitle: 'Priority follow-up required',
              icon: Icons.warning_amber_rounded,
              tone: ShamaStatTone.rose,
            ),
            const SizedBox(height: AppSpacing.lg),
            const ShamaSectionHeader(title: 'Recent Daily Collections'),
            const SizedBox(height: AppSpacing.sm),
            if (data.feeCollectionTrend.isEmpty)
              const ShamaEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No collections in this period',
                message:
                    'Fee receipts recorded for the selected academic year will appear here.',
              )
            else
              for (final point
                  in data.feeCollectionTrend.reversed.take(10)) ...[
                ShamaCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md + 2,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          size: 18,
                          color: AppColors.successText,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          point.date,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        formatInr(point.amount),
                        style: AppTypography.metric(
                          context,
                          color: AppColors.successText,
                        ).copyWith(fontSize: 15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
          ],
        ],
      ),
    );
  }
}
