import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Animates theme changes with a circular reveal: the new theme grows out of
/// the point the user tapped, wiping over a snapshot of the old one.
///
/// Wrap the app's content once (in `CupertinoApp.builder`) and call
/// `ThemeReveal.of(context).run(change, origin: globalTapPosition)` instead
/// of changing the theme directly.
class ThemeReveal extends StatefulWidget {
  /// Wraps [child].
  const ThemeReveal({super.key, required this.child});

  /// The app content.
  final Widget child;

  /// The nearest [ThemeRevealState].
  static ThemeRevealState of(BuildContext context) =>
      context.findAncestorStateOfType<ThemeRevealState>()!;

  @override
  State<ThemeReveal> createState() => ThemeRevealState();
}

/// State for [ThemeReveal]; exposes [run].
class ThemeRevealState extends State<ThemeReveal>
    with SingleTickerProviderStateMixin {
  final _boundaryKey = GlobalKey();
  late final AnimationController _controller;
  ui.Image? _snapshot;
  Offset _origin = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  /// Snapshots the current screen, applies [change] (which should switch the
  /// theme), then reveals the new look in a circle growing from [origin]
  /// (global coordinates; defaults to the screen centre).
  ///
  /// Falls back to an instant change if a snapshot can't be taken.
  Future<void> run(VoidCallback change, {Offset? origin}) async {
    final boundary =
        _boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null || _controller.isAnimating) {
      change();
      return;
    }
    final ratio = MediaQuery.devicePixelRatioOf(context);
    ui.Image? image;
    try {
      image = boundary.toImageSync(pixelRatio: ratio);
    } on Object {
      image = null;
    }
    if (image == null) {
      change();
      return;
    }
    final size = boundary.size;
    setState(() {
      _snapshot?.dispose();
      _snapshot = image;
      _origin = origin != null
          ? boundary.globalToLocal(origin)
          : size.center(Offset.zero);
    });
    change();
    await _controller.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _snapshot?.dispose();
      _snapshot = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Stack(
      textDirection: TextDirection.ltr,
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        if (snapshot != null)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => ClipPath(
                clipper: _HoleClipper(
                  origin: _origin,
                  progress: Curves.easeInOutCubic.transform(_controller.value),
                ),
                child: RawImage(image: snapshot, fit: BoxFit.fill),
              ),
            ),
          ),
      ],
    );
  }
}

/// Clips to everything *outside* a circle that grows from [origin] until it
/// covers the whole box.
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper({required this.origin, required this.progress});

  final Offset origin;
  final double progress;

  @override
  Path getClip(Size size) {
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    final maxRadius = corners
        .map((c) => (c - origin).distance)
        .reduce(math.max);
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addOval(
        Rect.fromCircle(center: origin, radius: maxRadius * progress),
      ),
    );
  }

  @override
  bool shouldReclip(_HoleClipper old) =>
      old.progress != progress || old.origin != origin;
}
