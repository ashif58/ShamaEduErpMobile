import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Smooth, GPU-friendly pulsing skeleton block matching SHAMA rounded card styling.
class ShamaLoadingList extends StatefulWidget {
  const ShamaLoadingList({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 82,
  });

  final int itemCount;
  final double itemHeight;

  @override
  State<ShamaLoadingList> createState() => _ShamaLoadingListState();
}

class _ShamaLoadingListState extends State<ShamaLoadingList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.42,
    end: 0.90,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseColor = scheme.outlineVariant.withValues(alpha: 0.42);

    return FadeTransition(
      opacity: _opacity,
      child: ListView.separated(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, __) => Container(
          height: widget.itemHeight,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
        ),
      ),
    );
  }
}

/// Centered compact loader for inline sections.
class ShamaLoadingIndicator extends StatelessWidget {
  const ShamaLoadingIndicator({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              strokeWidth: 2.6,
              color: AppColors.readableAccent(
                scheme.primary,
                scheme.brightness,
              ),
            ),
            if (label != null && label!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                label!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
