import 'package:flutter/material.dart';

/// Endless gentle up/down float (web: `float-slow`, empty-state icon).
class Floating extends StatefulWidget {
  const Floating({
    super.key,
    required this.child,
    this.distance = 8,
    this.period = const Duration(seconds: 3),
  });

  final Widget child;
  final double distance;
  final Duration period;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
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
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -widget.distance * curve.value),
        child: child,
      ),
    );
  }
}
