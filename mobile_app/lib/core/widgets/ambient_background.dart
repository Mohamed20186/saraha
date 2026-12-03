import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The soft violet / fuchsia glow behind every page of the web app
/// (radial gradients on `body` + blurred blobs in Layout).
///
/// Performance: the blobs used to be rendered through
/// `ImageFiltered(ImageFilter.blur(sigma: 60))` while an infinite animation
/// moved them. That forced a full-screen GPU blur to be re-rasterized every
/// frame, which is the main source of jank on mid-range Android phones.
/// The blobs are now plain circles with a radial gradient (soft edge without
/// a blur filter), isolated in a [RepaintBoundary] so scrolling content never
/// re-rasterizes them.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  // Slow loop that drifts the two glow blobs (web: `animate-blob`).
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 9))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final strength = isDark ? 0.18 : 0.12;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -1.2),
                radius: 1.1,
                colors: [
                  AppColors.brand600.withValues(alpha: strength),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // RepaintBoundary: the drifting blobs repaint every frame; this keeps
        // that repaint from invalidating the page content above them.
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final v = Curves.easeInOut.transform(_c.value);
              return Stack(
                children: [
                  Positioned(
                    top: -120 + 50 * v,
                    right: -80 + 40 * v,
                    child: _blob(AppColors.fuchsia500, 0.10, 260),
                  ),
                  Positioned(
                    bottom: -140 + 40 * (1 - v),
                    left: -100 + 60 * v,
                    child: _blob(AppColors.brand500, isDark ? 0.10 : 0.12, 300),
                  ),
                ],
              );
            },
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }

  /// A soft glow blob drawn as a radial gradient: the color fades to
  /// transparent at the edge, so no GPU blur filter is needed.
  Widget _blob(Color color, double alpha, double size) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: alpha),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      );
}
