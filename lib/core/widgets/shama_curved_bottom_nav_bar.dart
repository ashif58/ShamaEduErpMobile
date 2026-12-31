import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Descriptor for a single tab in [ShamaCurvedBottomNavBar].
class ShamaNavItem {
  const ShamaNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Industry-standard curved concave-notch bottom navigation bar with a detached
/// floating circular active bubble and smooth horizontal slide + dip-and-pop
/// choreography.
///
/// Designed to sit inside `Scaffold.bottomNavigationBar` with
/// `Scaffold.extendBody = true` so the underlying page background shows cleanly
/// through the crescent gap around the floating bubble.
class ShamaCurvedBottomNavBar extends StatefulWidget {
  const ShamaCurvedBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<ShamaNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  State<ShamaCurvedBottomNavBar> createState() =>
      _ShamaCurvedBottomNavBarState();
}

class _ShamaCurvedBottomNavBarState extends State<ShamaCurvedBottomNavBar>
    with SingleTickerProviderStateMixin {
  static const Duration _transitionDuration = Duration(milliseconds: 400);

  late final AnimationController _controller;
  late double _startPosition;
  late double _targetPosition;
  late int _displayedBubbleIndex;
  bool _hasSwappedIcon = true;

  @override
  void initState() {
    super.initState();
    _startPosition = widget.selectedIndex.toDouble();
    _targetPosition = widget.selectedIndex.toDouble();
    _displayedBubbleIndex = widget.selectedIndex;

    _controller = AnimationController(
      vsync: this,
      duration: _transitionDuration,
      value: 1.0,
    )..addListener(_onAnimationTick);
  }

  void _onAnimationTick() {
    if (!_hasSwappedIcon && _controller.value >= 0.45) {
      _hasSwappedIcon = true;
      _displayedBubbleIndex = widget.selectedIndex;
    }
  }

  @override
  void didUpdateWidget(covariant ShamaCurvedBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final disableAnimations = MediaQuery.disableAnimationsOf(context);
      _startPosition = _currentPosition;
      _targetPosition = widget.selectedIndex.toDouble();
      if (disableAnimations) {
        _displayedBubbleIndex = widget.selectedIndex;
        _hasSwappedIcon = true;
        _controller.value = 1.0;
      } else {
        _hasSwappedIcon = false;
        _controller.forward(from: 0.0);
      }
    } else if (_displayedBubbleIndex >= widget.items.length &&
        widget.items.isNotEmpty) {
      _displayedBubbleIndex = 0;
      _startPosition = 0;
      _targetPosition = 0;
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onAnimationTick);
    _controller.dispose();
    super.dispose();
  }

  double get _currentPosition {
    final eased = Curves.easeInOutCubic.transform(_controller.value);
    return _startPosition + (_targetPosition - _startPosition) * eased;
  }

  /// Vertical offset applied to the floating bubble during tab transition
  /// (dips smoothly downward during transit and pops back up into the cradle).
  double get _bubbleDipOffset {
    final t = _controller.value;
    if (t >= 1.0) return 0.0;
    if (t < 0.42) {
      final local = Curves.easeInCubic.transform(t / 0.42);
      return 12.0 * local;
    }
    final local = (t - 0.42) / 0.58;
    final eased = Curves.easeOutBack.transform(local);
    return 12.0 * (1.0 - eased);
  }

  /// Scale applied to the active icon inside the floating bubble.
  double get _bubbleIconScale {
    final t = _controller.value;
    if (t >= 1.0) return 1.0;
    if (t < 0.45) {
      final local = Curves.easeIn.transform(t / 0.45);
      return 1.0 - 0.55 * local;
    }
    final local = (t - 0.45) / 0.55;
    return 0.45 + 0.55 * Curves.easeOutBack.transform(local);
  }

  /// Opacity applied to the active icon inside the floating bubble.
  double get _bubbleIconOpacity {
    final t = _controller.value;
    if (t >= 1.0) return 1.0;
    if (t < 0.45) {
      return (1.0 - (t / 0.38)).clamp(0.0, 1.0);
    }
    return ((t - 0.45) / 0.35).clamp(0.0, 1.0);
  }

  void _handleTap(int index) {
    if (index == widget.selectedIndex) return;
    HapticFeedback.selectionClick();
    widget.onSelect(index);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    const double barBodyHeight = AppDimensions.bottomNavHeight;
    const double overhang = AppDimensions.bottomNavOverhang;
    const double bubbleSize = AppDimensions.bottomNavBubbleSize;
    const double notchGap = AppDimensions.bottomNavNotchGap;
    const double bubbleRadius = bubbleSize / 2;
    const double notchRadius = bubbleRadius + notchGap;
    const double shoulderRadius = 10.0;
    const double topY = overhang;
    const double bubbleRestCenterY = bubbleRadius;
    final double totalHeight = overhang + barBodyHeight + bottomInset;

    final Color barColor = brand.navBarBg;
    final Color borderColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.outlineVariant.withValues(alpha: 0.85);
    final Color shadowColor =
        Colors.black.withValues(alpha: isDark ? 0.38 : 0.08);
    final Color activeColor = brand.brandAccent;
    final Color inactiveColor = scheme.onSurfaceVariant;

    return SizedBox(
      height: totalHeight,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final count = widget.items.length;
          final slotWidth = width / count;

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final position = _currentPosition;
              final notchCenterX = slotWidth * (position + 0.5);
              final bubbleCenterY = bubbleRestCenterY + _bubbleDipOffset;
              final safeBubbleIdx = _displayedBubbleIndex.clamp(0, count - 1);
              final bubbleItem = widget.items[safeBubbleIdx];

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Curved notched bar background with subtle shadow & hairline edge
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CurvedNotchBarPainter(
                        notchCenterX: notchCenterX,
                        topY: topY,
                        circleCenterY: bubbleRestCenterY,
                        notchRadius: notchRadius,
                        shoulderRadius: shoulderRadius,
                        barColor: barColor,
                        borderColor: borderColor,
                        shadowColor: shadowColor,
                      ),
                    ),
                  ),

                  // 2. Floating circular active bubble centered inside the U-notch
                  Positioned(
                    left: notchCenterX - bubbleRadius,
                    top: bubbleCenterY - bubbleRadius,
                    width: bubbleSize,
                    height: bubbleSize,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: barColor,
                          border: Border.all(
                            color: isDark
                                ? activeColor.withValues(alpha: 0.28)
                                : scheme.outlineVariant.withValues(alpha: 0.65),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: isDark ? 0.42 : 0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Opacity(
                          opacity: _bubbleIconOpacity,
                          child: Transform.scale(
                            scale: _bubbleIconScale,
                            child: Icon(
                              bubbleItem.selectedIcon,
                              size: 24,
                              color: activeColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Interactive tab slots (inactive icons, aligned labels, semantics)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: topY,
                    bottom: bottomInset,
                    child: Row(
                      children: [
                        for (var i = 0; i < count; i++)
                          Expanded(
                            child: _NavTabSlot(
                              item: widget.items[i],
                              isSelected: widget.selectedIndex == i,
                              // Fade out icons as the sliding notch passes over them
                              iconVisibility:
                                  ((i - position).abs() / 0.65).clamp(0.0, 1.0),
                              activeColor: activeColor,
                              inactiveColor: inactiveColor,
                              onTap: () => _handleTap(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _NavTabSlot extends StatelessWidget {
  const _NavTabSlot({
    required this.item,
    required this.isSelected,
    required this.iconVisibility,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final ShamaNavItem item;
  final bool isSelected;
  final double iconVisibility;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 10.5,
          height: 1.15,
          letterSpacing: 0.1,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? activeColor : inactiveColor,
        );

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        excludeFromSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: double.infinity,
            child: Column(
              children: [
                // Upper slot occupied by inactive icon (or cleared for the notch)
                Expanded(
                  child: Align(
                    alignment: const Alignment(0, 0.35),
                    child: Opacity(
                      opacity: isSelected ? 0.0 : iconVisibility,
                      child: Transform.translate(
                        offset: Offset(0, (1.0 - iconVisibility) * 8.0),
                        child: Icon(
                          item.icon,
                          size: 22,
                          color: inactiveColor,
                        ),
                      ),
                    ),
                  ),
                ),
                // Aligned baseline label sitting neatly below the notch cradle
                Padding(
                  padding: const EdgeInsets.only(bottom: 9, left: 2, right: 2),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the edge-to-edge bar surface with a mathematically C1-continuous
/// concave U-shaped notch carved around the floating bubble.
class _CurvedNotchBarPainter extends CustomPainter {
  const _CurvedNotchBarPainter({
    required this.notchCenterX,
    required this.topY,
    required this.circleCenterY,
    required this.notchRadius,
    required this.shoulderRadius,
    required this.barColor,
    required this.borderColor,
    required this.shadowColor,
  });

  final double notchCenterX;
  final double topY;
  final double circleCenterY;
  final double notchRadius;
  final double shoulderRadius;
  final Color barColor;
  final Color borderColor;
  final Color shadowColor;

  Path _buildTopEdgePath(Size size) {
    final width = size.width;
    final r = notchRadius;
    final s = shoulderRadius;

    // Distance between fillet center (at y = topY + s) and notch circle center
    final filletCenterY = topY + s;
    final dy = filletCenterY - circleCenterY;
    final hyp = r + s;
    final dx = math.sqrt(math.max(0.0, hyp * hyp - dy * dy));

    // Exact tangent join point between shoulder fillet and concave notch arc
    final t = r / hyp;
    final joinDx = dx * t;
    final joinY = circleCenterY + dy * t;

    final leftTopX = notchCenterX - dx;
    final leftJoinX = notchCenterX - joinDx;
    final rightJoinX = notchCenterX + joinDx;
    final rightTopX = notchCenterX + dx;

    final path = Path()..moveTo(math.min(0.0, leftTopX), topY);

    if (leftTopX > 0) {
      path.lineTo(leftTopX, topY);
    }

    // Left convex shoulder rounding into the U-notch
    path.arcToPoint(
      Offset(leftJoinX, joinY),
      radius: Radius.circular(s),
      clockwise: true,
    );

    // Concave U-shaped cradle hugging the floating circular bubble
    path.arcToPoint(
      Offset(rightJoinX, joinY),
      radius: Radius.circular(r),
      clockwise: false,
    );

    // Right convex shoulder rounding back to the flat top edge
    path.arcToPoint(
      Offset(rightTopX, topY),
      radius: Radius.circular(s),
      clockwise: true,
    );

    if (rightTopX < width) {
      path.lineTo(width, topY);
    }

    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final topEdge = _buildTopEdgePath(size);
    final fillPath = Path.from(topEdge)
      ..lineTo(
          math.max(size.width, notchCenterX + notchRadius + shoulderRadius),
          size.height)
      ..lineTo(math.min(0.0, notchCenterX - notchRadius - shoulderRadius),
          size.height)
      ..close();

    // Clip horizontally to screen bounds while keeping top shadow unclipped
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, -32, size.width, size.height + 32));

    // Soft upward ambient shadow matching the curved contour
    final shadowPath = fillPath.shift(const Offset(0, -2));
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Solid bar surface fill
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = barColor
        ..style = PaintingStyle.fill,
    );

    // Crisp hairline contour along top edge & notch cutout
    canvas.drawPath(
      topEdge,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CurvedNotchBarPainter oldDelegate) {
    return oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.topY != topY ||
        oldDelegate.circleCenterY != circleCenterY ||
        oldDelegate.notchRadius != notchRadius ||
        oldDelegate.shoulderRadius != shoulderRadius ||
        oldDelegate.barColor != barColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
