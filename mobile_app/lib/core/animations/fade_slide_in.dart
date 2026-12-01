import 'dart:async';

import 'package:flutter/material.dart';

/// Entrance animation (web: framer-motion `initial={{opacity:0,y:16}}`).
/// Fades in while sliding up a little. Use [delay] to stagger siblings.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 450),
    this.offset = 16,
    this.scaleFrom = 1,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Start distance in logical pixels (moves up to its place).
  final double offset;

  /// Start scale (e.g. 0.96 for a soft "pop").
  final double scaleFrom;

  /// Delay for item [index] in a list, capped so long lists don't wait.
  static Duration stagger(int index, {int stepMs = 70, int maxItems = 8}) =>
      Duration(milliseconds: stepMs * (index > maxItems ? maxItems : index));

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _t =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _t.value) * widget.offset),
          child: Transform.scale(
            scale: widget.scaleFrom + (1 - widget.scaleFrom) * _t.value,
            child: child,
          ),
        ),
      ),
    );
  }
}
