import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../data/notice_repository.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesProvider);
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return RefreshIndicator(
      color: accent,
      onRefresh: () async {
        ref.invalidate(noticesProvider);
        await ref.read(noticesProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance,
        ),
        children: [
          const ShamaSectionHeader(title: 'School Notices & Circulars'),
          const SizedBox(height: AppSpacing.sm),
          noticesAsync.when(
            loading: () => const ShamaLoadingList(itemCount: 3, itemHeight: 88),
            error: (err, _) => ShamaErrorState(
              title: 'Could not load notices',
              message: err.toString(),
              onRetry: () => ref.invalidate(noticesProvider),
            ),
            data: (notices) {
              if (notices.isEmpty) {
                return const ShamaEmptyState(
                  icon: Icons.campaign_outlined,
                  title: 'No notices published yet',
                  message:
                      'School circulars and announcements will appear here once published.',
                );
              }
              return Column(
                children: [
                  for (final n in notices)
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
                                    n.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (n.category.trim().isNotEmpty)
                                  ShamaStatusBadge(
                                    label: n.category.toUpperCase(),
                                    variant: ShamaBadgeVariant.info,
                                  ),
                              ],
                            ),
                            if (n.body.trim().isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs + 2),
                              Text(
                                n.body,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                            if ((n.publishedAt ?? '').isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                n.publishedAt!.split('T').first,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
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
