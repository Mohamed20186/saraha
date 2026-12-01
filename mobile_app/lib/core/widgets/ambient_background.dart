import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The soft violet / fuchsia glow behind every page of the web app
/// (radial gradients on `body` + blurred blobs in Layout).
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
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
        Positioned(
          top: -120,
          right: -80,
          child: _blob(AppColors.fuchsia500, isDark ? 0.10 : 0.10, 260),
        ),
        Positioned(
          bottom: -140,
          left: -100,
          child: _blob(AppColors.brand500, isDark ? 0.10 : 0.12, 300),
        ),
        Positioned.fill(child: child),
      ],
    );
  }

  Widget _blob(Color color, double alpha, double size) => IgnorePointer(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: alpha),
            ),
          ),
        ),
      );
}
