import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/theme.dart';
import '../../../widgets/category_tile.dart';
import '../nudges.dart';

/// "Nazar noticed": swipeable cards with what the app noticed about this
/// month (see [NudgeEngine]), with page dots. Hidden when there's nothing
/// to say.
class NudgeCards extends StatefulWidget {
  /// Creates the carousel for [nudges].
  const NudgeCards({super.key, required this.nudges});

  /// Messages to show, best first.
  final List<Nudge> nudges;

  @override
  State<NudgeCards> createState() => _NudgeCardsState();
}

class _NudgeCardsState extends State<NudgeCards> {
  final _controller = PageController(viewportFraction: 0.92);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nudges = widget.nudges;
    if (nudges.isEmpty) return const SizedBox.shrink();
    final page = _page.clamp(0, nudges.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: NazarSpacing.xs),
          child: Row(
            children: [
              Text(
                'Nazar noticed',
                style: NazarText.sectionHeader.resolve(context),
              ),
              const Spacer(),
              Text(
                '${page + 1} of ${nudges.length}',
                style: NazarText.caption.resolve(context),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 172,
          // Bleeds to the screen edges so the next card peeks in.
          child: OverflowBox(
            maxWidth: MediaQuery.sizeOf(context).width,
            child: PageView.builder(
              controller: _controller,
              padEnds: false,
              itemCount: nudges.length,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _page = i);
              },
              itemBuilder: (context, i) => Padding(
                // Every tile keeps the page margin when it's the one in
                // view; the next one peeks in on the right.
                padding: const EdgeInsets.only(left: NazarSpacing.lg),
                child: _NudgeCard(nudge: nudges[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: NazarSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < nudges.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == page ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  // The current dot takes its tile's accent colour.
                  color: i == page
                      ? _NudgeLook.of(nudges[i].kind).accent
                      : CupertinoDynamicColor.resolve(
                          NazarColors.track,
                          context,
                        ),
                  borderRadius: BorderRadius.circular(NazarRadius.pill),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// How each kind of nudge looks: its gradient, accent, icon, badge text
/// and background decoration.
class _NudgeLook {
  const _NudgeLook._(
    this.gradient,
    this.accent,
    this.icon,
    this.badge,
    this.decoration,
  );

  /// The look for [kind].
  factory _NudgeLook.of(NudgeKind kind) => switch (kind) {
    NudgeKind.headsUp => const _NudgeLook._(
      NazarIllustration.headsUp,
      NazarIllustration.headsUpAccent,
      CupertinoIcons.exclamationmark_triangle_fill,
      'HEADS UP',
      _Decoration.stripes,
    ),
    NudgeKind.win => const _NudgeLook._(
      NazarIllustration.win,
      NazarIllustration.winAccent,
      CupertinoIcons.hand_thumbsup_fill,
      'NICE!',
      _Decoration.confetti,
    ),
    NudgeKind.tip => const _NudgeLook._(
      NazarIllustration.tip,
      NazarIllustration.tipAccent,
      CupertinoIcons.lightbulb_fill,
      'TIP',
      _Decoration.rays,
    ),
    NudgeKind.fun => const _NudgeLook._(
      NazarIllustration.fun,
      NazarIllustration.funAccent,
      CupertinoIcons.sparkles,
      'FUN FACT',
      _Decoration.sparkles,
    ),
  };

  /// (light, dark) gradient stops.
  final (List<Color>, List<Color>) gradient;

  /// Strong colour for the badge and decoration.
  final Color accent;

  /// Big icon.
  final IconData icon;

  /// Badge text.
  final String badge;

  final _Decoration decoration;
}

enum _Decoration { stripes, confetti, rays, sparkles }

/// One Nazar noticed tile, designed per kind:
/// - heads up: warm peach with an accent bar and soft warning stripes;
/// - nice: fresh mint with confetti;
/// - tip: butter yellow with a glowing bulb;
/// - fun fact: lavender-to-sky with sparkles and a big quote mark.
/// The icon pops in when the tile is first shown.
class _NudgeCard extends StatelessWidget {
  const _NudgeCard({required this.nudge});

  final Nudge nudge;

  @override
  Widget build(BuildContext context) {
    final look = _NudgeLook.of(nudge.kind);
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final ink = dark ? NazarIllustration.inkDark : NazarIllustration.inkLight;
    final soft = ink.withValues(alpha: 0.72);
    final accent = dark
        ? Color.lerp(look.accent, const Color(0xFFFFFFFF), 0.25)!
        : look.accent;

    return Semantics(
      container: true,
      label: '${nudge.kind.label}. ${nudge.title}. ${nudge.body}',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(NazarRadius.card + 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark ? look.gradient.$2 : look.gradient.$1,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DecorationPainter(
                    look.decoration,
                    accent.withValues(alpha: dark ? 0.22 : 0.18),
                  ),
                ),
              ),
              // Big faded icon, bottom right: the tile's illustration.
              Positioned(
                right: -14,
                bottom: -18,
                child: _Pop(
                  child: Icon(
                    nudge.kind == NudgeKind.fun
                        ? CupertinoIcons.quote_bubble_fill
                        : look.icon,
                    size: 104,
                    color: accent.withValues(alpha: dark ? 0.22 : 0.16),
                  ),
                ),
              ),
              if (nudge.kind == NudgeKind.headsUp)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 5, color: accent),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  NazarSpacing.md + 2,
                  NazarSpacing.md,
                  NazarSpacing.md,
                  NazarSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Pop(
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              look.icon,
                              size: 16,
                              color: const Color(0xFFFFFFFF),
                            ),
                          ),
                        ),
                        const SizedBox(width: NazarSpacing.xs),
                        Text(
                          look.badge,
                          style: NazarText.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: accent,
                          ),
                        ),
                        const Spacer(),
                        if (nudge.category != null)
                          CategoryTile(category: nudge.category!, size: 28),
                      ],
                    ),
                    const SizedBox(height: NazarSpacing.xs),
                    Text(
                      nudge.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: NazarText.bodyStrong.copyWith(
                        fontSize: 16,
                        height: 1.25,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nudge.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: NazarText.caption.copyWith(
                        height: 1.3,
                        color: soft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Springs its child from small to full size once, when first built.
class _Pop extends StatelessWidget {
  const _Pop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.6, end: 1),
    duration: const Duration(milliseconds: 520),
    curve: Curves.easeOutBack,
    builder: (context, v, c) => Transform.scale(scale: v, child: c),
    child: child,
  );
}

/// Background pattern for each tile kind.
class _DecorationPainter extends CustomPainter {
  _DecorationPainter(this.kind, this.color);

  final _Decoration kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final rnd = math.Random(kind.index + 3);
    switch (kind) {
      case _Decoration.stripes:
        // Soft diagonal hazard stripes in the top-right corner.
        paint
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 5; i++) {
          final x = size.width - 20 + i * 22.0;
          canvas.drawLine(Offset(x, -10), Offset(x - 60, 50), paint);
        }
      case _Decoration.confetti:
        for (var i = 0; i < 18; i++) {
          final o = Offset(
            size.width * (0.35 + 0.65 * rnd.nextDouble()),
            size.height * rnd.nextDouble(),
          );
          canvas
            ..save()
            ..translate(o.dx, o.dy)
            ..rotate(rnd.nextDouble() * math.pi);
          if (i.isEven) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                const Rect.fromLTWH(-5, -2, 10, 4),
                const Radius.circular(2),
              ),
              paint,
            );
          } else {
            canvas.drawCircle(Offset.zero, 2.5, paint);
          }
          canvas.restore();
        }
      case _Decoration.rays:
        // A glow with rays where the big bulb sits.
        final c = Offset(size.width - 40, size.height - 40);
        canvas.drawCircle(
          c,
          70,
          Paint()
            ..shader = RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
            ).createShader(Rect.fromCircle(center: c, radius: 70)),
        );
        paint
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 7; i++) {
          final a = math.pi + i * math.pi / 8;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * 72,
            c + Offset(math.cos(a), math.sin(a)) * 88,
            paint,
          );
        }
      case _Decoration.sparkles:
        for (var i = 0; i < 6; i++) {
          final o = Offset(
            size.width * (0.45 + 0.55 * rnd.nextDouble()),
            size.height * (0.1 + 0.6 * rnd.nextDouble()),
          );
          final r = 4 + rnd.nextDouble() * 5;
          final star = Path()
            ..moveTo(o.dx, o.dy - r)
            ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
            ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
            ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
            ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r);
          canvas.drawPath(star, paint);
        }
    }
  }

  @override
  bool shouldRepaint(_DecorationPainter old) =>
      old.kind != kind || old.color != color;
}
