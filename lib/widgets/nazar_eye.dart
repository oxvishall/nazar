import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../core/theme/theme.dart';

/// The Nazar logo mark (almond eye) drawn in Flutter, with a little life:
/// it blinks every few seconds and on tap, and while a finger drags over it
/// the iris looks toward the finger.
///
/// Colours follow the brand: Deep Mint rim and iris on a mint eye in light
/// mode, mint on Ink in dark mode. Set [interactive] to false for a static
/// mark (e.g. inside lists).
class NazarEye extends StatefulWidget {
  /// Creates the eye, [size] points wide.
  const NazarEye({super.key, this.size = 64, this.interactive = true});

  /// Width (the eye is drawn in a square box).
  final double size;

  /// Whether it blinks and follows touches.
  final bool interactive;

  @override
  State<NazarEye> createState() => _NazarEyeState();
}

class _NazarEyeState extends State<NazarEye> with TickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final AnimationController _look = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  Offset _lookFrom = Offset.zero;
  Offset _lookTo = Offset.zero;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    if (widget.interactive) _scheduleBlink();
  }

  /// Blinks again after a random 2.8–5.4 s, like a real eye.
  void _scheduleBlink() {
    _blinkTimer = Timer(
      Duration(milliseconds: 2800 + math.Random().nextInt(2600)),
      () async {
        await _doBlink();
        if (mounted) _scheduleBlink();
      },
    );
  }

  Future<void> _doBlink() async {
    if (!mounted) return;
    await _blink.forward(from: 0);
    if (mounted) await _blink.reverse();
  }

  /// Points the iris toward [local] (a position inside the widget).
  void _lookAt(Offset local) {
    final center = Offset(widget.size / 2, widget.size / 2);
    var d = (local - center) / (widget.size / 2);
    if (d.distance > 1) d = d / d.distance;
    _lookFrom = _currentLook;
    _lookTo = d;
    _look.forward(from: 0);
  }

  Offset get _currentLook =>
      Offset.lerp(_lookFrom, _lookTo, Curves.easeOut.transform(_look.value))!;

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blink.dispose();
    _look.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final painter = AnimatedBuilder(
      animation: Listenable.merge([_blink, _look]),
      builder: (context, _) => NazarEyeMark(
        size: widget.size,
        openness: 1 - Curves.easeInOut.transform(_blink.value),
        look: _currentLook,
      ),
    );

    if (!widget.interactive) {
      return ExcludeSemantics(child: painter);
    }
    return Semantics(
      label: 'Nazar logo',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          _doBlink();
        },
        onPanStart: (d) => _lookAt(d.localPosition),
        onPanUpdate: (d) => _lookAt(d.localPosition),
        onPanEnd: (_) => _lookAt(Offset(widget.size / 2, widget.size / 2)),
        child: painter,
      ),
    );
  }
}

/// The eye drawn at one moment: [openness] (1 open, 0 shut) and [look]
/// (iris direction, each axis −1..1). Stateless, so animations (the logo
/// intro, [NazarEye]) can drive it frame by frame.
///
/// [onMint] draws the white-eyed variant used on mint backgrounds (the app
/// icon and splash); otherwise colours follow light/dark mode.
class NazarEyeMark extends StatelessWidget {
  /// Creates the mark, [size] points wide.
  const NazarEyeMark({
    super.key,
    this.size = 64,
    this.openness = 1,
    this.look = Offset.zero,
    this.onMint = false,
  });

  /// Width of the square box (the eye spans 52/64 of it).
  final double size;

  /// 1 = fully open, 0 = closed.
  final double openness;

  /// Iris direction, each axis −1..1.
  final Offset look;

  /// Use the white-eye variant for mint backgrounds.
  final bool onMint;

  @override
  Widget build(BuildContext context) {
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final useDark = dark && !onMint;
    return CustomPaint(
      size: Size.square(size),
      painter: _EyePainter(
        openness: openness,
        look: look,
        rim: useDark ? NazarColors.mint : const Color(0xFF17785A),
        white: useDark
            ? const Color(0xFF1C1C1E)
            : onMint
            ? const Color(0xFFFFFFFF)
            : NazarColors.mint,
        glint: useDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
      ),
    );
  }
}

/// Paints the eye in a 64×64 design space scaled to the canvas.
class _EyePainter extends CustomPainter {
  _EyePainter({
    required this.openness,
    required this.look,
    required this.rim,
    required this.white,
    required this.glint,
  });

  /// 1 = fully open, 0 = closed.
  final double openness;

  /// Iris offset direction, each axis −1..1.
  final Offset look;
  final Color rim;
  final Color white;
  final Color glint;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64;
    canvas
      ..save()
      ..scale(s);

    // Squash vertically around the centre line to blink.
    final o = openness.clamp(0.06, 1.0);
    final eye = Path()
      ..moveTo(6, 32)
      ..cubicTo(16, 32 - 17 * o, 48, 32 - 17 * o, 58, 32)
      ..cubicTo(48, 32 + 17 * o, 16, 32 + 17 * o, 6, 32)
      ..close();

    canvas.drawPath(eye, Paint()..color = white);
    canvas
      ..save()
      ..clipPath(eye);
    final iris = const Offset(32, 32) + Offset(look.dx * 9, look.dy * 5);
    canvas
      ..drawCircle(iris, 10, Paint()..color = rim)
      ..drawCircle(iris + const Offset(3.5, -3.5), 3.2, Paint()..color = glint)
      ..restore();
    canvas
      ..drawPath(
        eye,
        Paint()
          ..color = rim
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_EyePainter old) =>
      old.openness != openness ||
      old.look != look ||
      old.rim != rim ||
      old.white != white ||
      old.glint != glint;
}
