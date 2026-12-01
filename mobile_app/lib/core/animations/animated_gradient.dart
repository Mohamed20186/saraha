import 'package:flutter/material.dart';

/// A gradient whose direction slowly drifts, so the surface feels alive
/// (web: `animate-blob` glow on the share-link card and primary buttons).
class AnimatedGradient extends StatefulWidget {
  const AnimatedGradient({
    super.key,
    required this.colors,
    required this.builder,
    this.period = const Duration(seconds: 6),
  });

  final List<Color> colors;
  final Duration period;

  /// Receives the animated gradient; build any decorated widget with it.
  final Widget Function(BuildContext context, Gradient gradient) builder;

  @override
  State<AnimatedGradient> createState() => _AnimatedGradientState();
}

class _AnimatedGradientState extends State<AnimatedGradient>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period)
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = Curves.easeInOut.transform(_c.value);
        return widget.builder(
          context,
          LinearGradient(
            begin: Alignment.lerp(Alignment.topLeft, Alignment.centerLeft, v)!,
            end: Alignment.lerp(
                Alignment.bottomRight, Alignment.centerRight, v)!,
            colors: widget.colors,
          ),
        );
      },
    );
  }
}
