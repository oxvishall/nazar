import 'package:flutter/cupertino.dart';

import '../../core/theme/theme.dart';
import '../../widgets/pressable.dart';
import 'progress.dart';

/// Small "⚡ 240 XP" pill for Home's header. Tapping it opens
/// [showProgressSheet].
class XpChip extends StatelessWidget {
  /// Creates the chip.
  const XpChip({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Progress.of(context);
    return Pressable(
      onTap: () => showProgressSheet(context),
      child: Semantics(
        button: true,
        label: 'Level ${p.level}, ${p.xp} XP. Open progress',
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: NazarSpacing.sm),
          decoration: BoxDecoration(
            color: NazarColors.butter,
            borderRadius: BorderRadius.circular(NazarRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                CupertinoIcons.bolt_fill,
                size: 14,
                color: NazarColors.onTile,
              ),
              const SizedBox(width: 2),
              TweenAnimationBuilder<double>(
                tween: Tween(end: p.xp.toDouble()),
                duration: const Duration(milliseconds: 600),
                builder: (context, v, _) => Text(
                  '${v.round()} XP',
                  style: NazarText.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: NazarColors.onTile,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sheet with the level, an XP bar to the next level and every badge
/// (earned in colour, locked ones greyed with how to earn them).
Future<void> showProgressSheet(BuildContext context) =>
    showCupertinoModalPopup<void>(
      context: context,
      builder: (_) => const _ProgressSheet(),
    );

class _ProgressSheet extends StatelessWidget {
  const _ProgressSheet();

  @override
  Widget build(BuildContext context) {
    final p = Progress.of(context);
    final next = p.nextLevelAt;
    final accent = CupertinoDynamicColor.resolve(NazarColors.deepMint, context);
    return Container(
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(NazarColors.background, context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(NazarRadius.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(NazarSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Level ${p.level} · ${p.levelName}',
                style: NazarText.title.resolve(context),
              ),
              const SizedBox(height: NazarSpacing.xxs),
              Text(
                next == null
                    ? '${p.xp} XP · top level reached'
                    : '${p.xp} XP · ${next - p.xp} XP to Level ${p.level + 1}',
                style: NazarText.secondary.resolve(context),
              ),
              const SizedBox(height: NazarSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(NazarRadius.pill),
                child: SizedBox(
                  height: 10,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(
                          color: CupertinoDynamicColor.resolve(
                            NazarColors.track,
                            context,
                          ),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: p.levelProgress),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: v.clamp(0, 1),
                          heightFactor: 1,
                          child: ColoredBox(color: accent),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: NazarSpacing.lg),
              Text('Badges', style: NazarText.sectionHeader.resolve(context)),
              const SizedBox(height: NazarSpacing.xs),
              for (final b in badgeCatalog)
                _BadgeRow(badge: b, earned: p.earned.contains(b.id)),
              const SizedBox(height: NazarSpacing.xs),
              Text(
                'XP comes from the tour, getting-started quests and badges. '
                'It is saved on this phone and never goes down.',
                style: NazarText.caption.resolve(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.badge, required this.earned});

  final BadgeInfo badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final muted = CupertinoDynamicColor.resolve(NazarColors.track, context);
    return Semantics(
      label: '${badge.name}, ${earned ? 'earned' : 'locked: ${badge.how}'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NazarSpacing.xs),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: earned ? NazarColors.mint : muted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                earned ? badge.icon : CupertinoIcons.lock_fill,
                size: 20,
                color: earned
                    ? NazarColors.onTile
                    : CupertinoDynamicColor.resolve(
                        NazarColors.inkSecondary,
                        context,
                      ),
              ),
            ),
            const SizedBox(width: NazarSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    badge.name,
                    style: NazarText.bodyStrong.resolve(context),
                  ),
                  Text(badge.how, style: NazarText.caption.resolve(context)),
                ],
              ),
            ),
            if (badge.xp > 0)
              Text(
                earned ? '+${badge.xp} XP' : '${badge.xp} XP',
                style: NazarText.caption
                    .copyWith(fontWeight: FontWeight.w700)
                    .resolve(context),
              ),
          ],
        ),
      ),
    );
  }
}
