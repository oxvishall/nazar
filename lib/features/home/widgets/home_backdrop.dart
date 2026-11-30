import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

import '../../../core/theme/theme.dart';

/// Soft illustration behind the top of Home: three blurred colour blobs,
/// a faint eye-shaped arc and a few line-drawn rupee coins on a dotted
/// trail. It fades and drifts in once, then moves at half speed as the page
/// scrolls (parallax) and fades away. Purely decorative.
class HomeBackdrop extends StatelessWidget {
  /// Creates the backdrop following [scroll].
  const HomeBackdrop({super.key, required this.scroll});

  /// The Home scroll view's controller.
  final ScrollController scroll;

  /// Height of the illustrated area.
  static const height = 460.0;

  @override
  Widget build(BuildContext context) {
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, enter, _) => AnimatedBuilder(
            animation: scroll,
            builder: (context, _) {
              final offset = scroll.hasClients ? scroll.offset : 0.0;
              final fade = (1 - offset / 360).clamp(0.0, 1.0);
              return Transform.translate(
                offset: Offset(0, -offset * 0.45 + (1 - enter) * 16),
                child: Opacity(
                  opacity: enter * fade,
                  child: SizedBox(
                    height: height,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _BackdropPainter(dark: dark, grow: enter),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter({required this.dark, required this.grow});

  final bool dark;
  final double grow;

  void _blob(Canvas canvas, Offset c, double r, Color color, double alpha) {
    final rect = Rect.fromCircle(center: c, radius: r * (0.85 + 0.15 * grow));
    canvas.drawCircle(
      c,
      rect.width / 2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final a = dark ? 0.32 : 0.8;
    // A soft wash from the top so the header reads as one illustrated area.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NazarIllustration.blobMint.withValues(alpha: dark ? 0.10 : 0.28),
            NazarIllustration.blobMint.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    _blob(canvas, Offset(w * 0.05, 40), 230, NazarIllustration.blobMint, a);
    _blob(
      canvas,
      Offset(w * 0.95, 70),
      200,
      NazarIllustration.blobLavender,
      a * 0.8,
    );
    _blob(
      canvas,
      Offset(w * 0.85, 330),
      170,
      NazarIllustration.blobPeach,
      a * 0.6,
    );

    final line = Paint()
      ..color = (dark ? NazarIllustration.blobMint : NazarIllustration.line)
          .withValues(alpha: dark ? 0.16 : 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // A big eye-shaped arc pair, half off the right edge.
    final eye = Rect.fromCenter(
      center: Offset(w * 0.92, 150),
      width: 260,
      height: 150,
    );
    canvas
      ..drawArc(eye, math.pi * 1.05, math.pi * 0.9, false, line)
      ..drawArc(eye, math.pi * 0.05, math.pi * 0.9, false, line)
      ..drawCircle(eye.center, 26, line)
      ..drawCircle(eye.center, 10, line..style = PaintingStyle.fill)
      ..drawCircle(eye.center, 10, line..style = PaintingStyle.stroke);

    // Dotted trail with three coins along it.
    final trail = Path()
      ..moveTo(-10, 300)
      ..cubicTo(w * 0.25, 250, w * 0.45, 380, w * 0.75, 300);
    for (final metric in trail.computeMetrics()) {
      for (var d = 0.0; d < metric.length * grow; d += 10) {
        final p = metric.getTangentForOffset(d)!.position;
        canvas.drawCircle(p, 1.2, Paint()..color = line.color);
      }
    }
    for (final (c, r) in [
      (Offset(w * 0.18, 268), 13.0),
      (Offset(w * 0.47, 330), 17.0),
      (Offset(w * 0.73, 300), 11.0),
    ]) {
      canvas.drawCircle(c, r, line);
      final tp = TextPainter(
        text: TextSpan(
          text: '₹',
          style: TextStyle(fontSize: r * 1.1, color: line.color),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.dark != dark || old.grow != grow;
}
