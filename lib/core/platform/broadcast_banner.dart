import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import 'platform_models.dart';
import 'platform_status_provider.dart';

class BroadcastBannerList extends ConsumerWidget {
  const BroadcastBannerList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final broadcasts = ref.watch(
      platformStatusProvider.select((s) => s.visibleBroadcasts),
    );
    if (broadcasts.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in broadcasts)
          _BroadcastBannerTile(
            broadcast: item,
            onDismiss: item.isDismissible
                ? () => ref
                    .read(platformStatusProvider.notifier)
                    .dismiss(item.broadcastId)
                : null,
          ),
      ],
    );
  }
}

class _BroadcastBannerTile extends StatelessWidget {
  const _BroadcastBannerTile({
    required this.broadcast,
    this.onDismiss,
  });

  final PlatformBroadcast broadcast;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (accent, icon) = switch (broadcast.severity) {
      'error' => (AppColors.danger, Icons.error_outline_rounded),
      'warning' => (AppColors.warning, Icons.warning_amber_rounded),
      _ => (AppColors.primary, Icons.campaign_rounded),
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  broadcast.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (broadcast.message.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    broadcast.message,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Dismiss',
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onDismiss,
            ),
        ],
      ),
    );
  }
}
