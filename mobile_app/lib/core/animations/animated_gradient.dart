import 'package:flutter/material.dart';

/// A gradient surface used on primary buttons and the share-link card
/// (web: `animate-blob` glow).
///
/// Performance: this used to animate the gradient direction with an infinite
/// 6-second controller. Every button and card using it rebuilt a decorated
/// box (including its blur shadow) every frame forever, which caused
/// constant repaints on mid-range Android phones. It is now a static
/// gradient; the widget keeps its old name and API so call sites stay
/// unchanged.
class AnimatedGradient extends StatelessWidget {
  const AnimatedGradient({
    super.key,
    required this.colors,
    required this.builder,
    this.period = const Duration(seconds: 6),
  });

  final List<Color> colors;

  /// Kept for API compatibility; no longer used (the gradient is static).
  final Duration period;

  /// Receives the gradient; build any decorated widget with it.
  final Widget Function(BuildContext context, Gradient gradient) builder;

  @override
  Widget build(BuildContext context) {
    return builder(
      context,
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ),
    );
  }
}
