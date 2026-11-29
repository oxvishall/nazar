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
          height: 156,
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
                padding: EdgeInsets.only(
                  left: i == 0 ? NazarSpacing.lg : NazarSpacing.xxs,
                  right: NazarSpacing.xxs,
                ),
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
                  color: CupertinoDynamicColor.resolve(
                    i == page ? NazarColors.deepMint : NazarColors.track,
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

/// Colour and icon for each kind of nudge.
(Color, IconData) nudgeStyle(NudgeKind kind) => switch (kind) {
  NudgeKind.headsUp => (
    NazarColors.peach,
    CupertinoIcons.exclamationmark_circle_fill,
  ),
  NudgeKind.win => (NazarColors.sage, CupertinoIcons.hand_thumbsup_fill),
  NudgeKind.tip => (NazarColors.butter, CupertinoIcons.lightbulb_fill),
  NudgeKind.fun => (NazarColors.lavender, CupertinoIcons.sparkles),
};

class _NudgeCard extends StatelessWidget {
  const _NudgeCard({required this.nudge});

  final Nudge nudge;

  @override
  Widget build(BuildContext context) {
    final (tint, icon) = nudgeStyle(nudge.kind);
    return Semantics(
      container: true,
      label: '${nudge.kind.label}. ${nudge.title}. ${nudge.body}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(NazarSpacing.md),
        decoration: BoxDecoration(
          color: CupertinoDynamicColor.resolve(NazarColors.card, context),
          borderRadius: BorderRadius.circular(NazarRadius.card),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            nudge.category == null
                ? Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(NazarRadius.sm),
                    ),
                    child: Icon(icon, size: 18, color: NazarColors.onTile),
                  )
                : CategoryTile(category: nudge.category!),
            const SizedBox(width: NazarSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NazarSpacing.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(NazarRadius.pill),
                    ),
                    child: Text(
                      nudge.kind.label,
                      style: NazarText.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: NazarColors.onTile,
                      ),
                    ),
                  ),
                  const SizedBox(height: NazarSpacing.xxs),
                  Text(
                    nudge.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: NazarText.bodyStrong
                        .copyWith(fontSize: 15, height: 1.25)
                        .resolve(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    nudge.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: NazarText.caption
                        .copyWith(height: 1.3)
                        .resolve(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
