import 'package:flutter/cupertino.dart';

import '../core/format/currency.dart';

/// Shows a rupee amount that counts smoothly to its new value whenever
/// [paise] changes (and up from zero the first time it appears).
class AnimatedRupees extends StatefulWidget {
  /// Creates the counter.
  const AnimatedRupees({
    super.key,
    required this.paise,
    this.style,
    this.prefix = '',
    this.duration = const Duration(milliseconds: 700),
  });

  /// Target amount in paise.
  final int paise;

  /// Text style.
  final TextStyle? style;

  /// Text before the amount, e.g. '+'.
  final String prefix;

  /// How long one count takes.
  final Duration duration;

  @override
  State<AnimatedRupees> createState() => _AnimatedRupeesState();
}

class _AnimatedRupeesState extends State<AnimatedRupees> {
  double _from = 0;

  @override
  void didUpdateWidget(AnimatedRupees old) {
    super.didUpdateWidget(old);
    if (old.paise != widget.paise) _from = old.paise.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.paise),
      tween: Tween(begin: _from, end: widget.paise.toDouble()),
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Text(
        '${widget.prefix}${formatRupees((value / 100).round() * 100)}',
        style: widget.style,
        semanticsLabel: '${widget.prefix}${formatRupees(widget.paise)}',
      ),
    );
  }
}
