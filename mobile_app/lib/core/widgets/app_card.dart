import 'package:flutter/material.dart';

import '../animations/fade_slide_in.dart';
import '../theme/app_colors.dart';

/// `.card` from the web frontend: rounded 16, 1px border, soft shadow,
/// slightly translucent surface.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
    this.onTap,
    this.margin = EdgeInsets.zero,
    this.enterDelay,
    this.enterScale = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  /// When set, the card fades/slides in after this delay (staggered lists).
  final Duration? enterDelay;
  final double enterScale;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(16);
    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ??
            (isDark
                ? AppColors.slate900.withValues(alpha: 0.7)
                : Colors.white.withValues(alpha: 0.85)),
        borderRadius: radius,
        border: Border.all(
          color: borderColor ??
              (isDark
                  ? AppColors.slate800.withValues(alpha: 0.8)
                  : AppColors.slate200.withValues(alpha: 0.9)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (enterDelay == null) return card;
    return FadeSlideIn(delay: enterDelay!, scaleFrom: enterScale, child: card);
  }
}
