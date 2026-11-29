import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

import '../../../core/theme/theme.dart';

/// Colour for a budget fraction: green when on track, orange from 80%, red
/// once over 100%.
Color budgetColor(double used) {
  if (used > 1) return NazarColors.overBudget;
  if (used >= 0.8) return NazarColors.nearBudget;
  return NazarColors.onTrack;
}

/// Circular progress ring showing how much of the monthly budget is used.
///
/// [used] is a fraction (0.5 = half spent); values above 1 draw a full ring
/// in red. The percentage is printed in the middle.
class BudgetRing extends StatelessWidget {
  /// Creates a ring for [used], [size] points wide.
  const BudgetRing({super.key, required this.used, this.size = 72});

  /// Fraction of the budget spent.
  final double used;

  /// Diameter in points.
  final double size;

  @override
  Widget build(BuildContext context) {
    final percent = (used * 100).round();
    return Semantics(
      label: '$percent percent of budget used',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            used: used.clamp(0, 1).toDouble(),
            color: CupertinoDynamicColor.resolve(budgetColor(used), context),
            track: CupertinoDynamicColor.resolve(NazarColors.track, context),
          ),
          child: Center(
            child: Text(
              '$percent%',
              style: NazarText.caption
                  .copyWith(fontWeight: FontWeight.w700, color: NazarColors.ink)
                  .resolve(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.used, required this.color, required this.track});

  final double used;
  final Color color;
  final Color track;

  static const _stroke = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(_stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, 0, 2 * math.pi, false, base..color = track);
    if (used > 0) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        2 * math.pi * used,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.used != used || old.color != color || old.track != track;
}
