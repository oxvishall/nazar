import 'dart:async';

import 'package:flutter/widgets.dart';

/// Fades and slides [child] up into place when it first appears. Give items
/// in a list increasing [index]es for a staggered cascade.
class FadeSlideIn extends StatefulWidget {
  /// Animates [child] in after `index × stagger`.
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.stagger = const Duration(milliseconds: 45),
    this.duration = const Duration(milliseconds: 420),
  });

  /// Content.
  final Widget child;

  /// Position in the cascade; delays the start.
  final int index;

  /// Delay between consecutive items.
  final Duration stagger;

  /// Length of each item's animation.
  final Duration duration;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _start;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    final delay = widget.stagger * widget.index.clamp(0, 12);
    if (delay == Duration.zero) {
      _c.forward();
    } else {
      _start = Timer(delay, () => _c.forward());
    }
  }

  @override
  void dispose() {
    _start?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}
