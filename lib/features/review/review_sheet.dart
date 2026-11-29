import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/format/date.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/nazar_eye.dart';
import '../../widgets/pressable.dart';

/// Opens the review flow for payments the app is unsure about.
Future<void> showReviewSheet(BuildContext context) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (_) => const ReviewSheet(),
  );
}

/// Walks through each payment that needs review, one card at a time.
///
/// Tap a category to fix it, or "Looks right" to keep the guess; the card
/// slides away and the next one slides in. Ends on an "All caught up"
/// screen.
class ReviewSheet extends StatelessWidget {
  /// Creates the sheet.
  const ReviewSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final queue = store.needsReview;
    final background = CupertinoDynamicColor.resolve(
      NazarColors.groupedBackground,
      context,
    );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(NazarRadius.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NazarSpacing.lg,
            NazarSpacing.sm,
            NazarSpacing.lg,
            NazarSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Review',
                      style: NazarText.title.resolve(context),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      queue.isEmpty ? '' : '${queue.length} left',
                      key: ValueKey(queue.length),
                      style: NazarText.secondary.resolve(context),
                    ),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.only(left: NazarSpacing.sm),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done'),
                  ),
                ],
              ),
              const SizedBox(height: NazarSpacing.sm),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final incoming =
                        child.key ==
                        ValueKey(queue.isEmpty ? 'done' : queue.first.id);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: Offset(incoming ? 0.35 : -0.35, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: queue.isEmpty
                      ? const _AllDone(key: ValueKey('done'))
                      : _ReviewCard(
                          key: ValueKey(queue.first.id),
                          transaction: queue.first,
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({super.key, required this.transaction});

  final Transaction transaction;

  Future<void> _confirm(BuildContext context, Category category) async {
    HapticFeedback.mediumImpact();
    await AppScope.read(context).setCategory(transaction.id, category);
  }

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final card = CupertinoDynamicColor.resolve(NazarColors.card, context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(NazarSpacing.md),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(NazarRadius.card),
          ),
          child: Column(
            children: [
              CategoryTile(category: t.category, size: 48),
              const SizedBox(height: NazarSpacing.xs),
              Text(
                formatRupees(t.amountPaise),
                style: NazarText.amountHero
                    .copyWith(fontSize: 36)
                    .resolve(context),
              ),
              Text(t.payee, style: NazarText.body.resolve(context)),
              Text(
                formatDateTime(t.date),
                style: NazarText.caption.resolve(context),
              ),
              if (t.rawSms != null) ...[
                const SizedBox(height: NazarSpacing.sm),
                Text(
                  t.rawSms!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: NazarText.caption.resolve(context),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: NazarSpacing.md),
        Text('What was this?', style: NazarText.sectionHeader.resolve(context)),
        const SizedBox(height: NazarSpacing.xs),
        Wrap(
          spacing: NazarSpacing.xs,
          runSpacing: NazarSpacing.xs,
          children: [
            for (final c in Category.values)
              _CategoryChip(
                category: c,
                selected: c == t.category,
                onTap: () => _confirm(context, c),
              ),
          ],
        ),
        const SizedBox(height: NazarSpacing.md),
        CupertinoButton.filled(
          borderRadius: BorderRadius.circular(NazarRadius.pill),
          onPressed: () => _confirm(context, t.category),
          child: Text('Looks right · ${t.category.label}'),
        ),
      ],
    );
  }
}

/// Pill with a category tile and label; the current guess is outlined.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoDynamicColor.resolve(NazarColors.deepMint, context);
    return Pressable(
      onTap: onTap,
      haptic: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(4, 4, NazarSpacing.sm, 4),
        decoration: BoxDecoration(
          color: CupertinoDynamicColor.resolve(NazarColors.card, context),
          borderRadius: BorderRadius.circular(NazarRadius.pill),
          border: Border.all(
            color: selected ? accent : const Color(0x00000000),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CategoryTile(category: category, size: 28),
            const SizedBox(width: NazarSpacing.xs),
            Text(
              category.label,
              style: NazarText.secondary
                  .copyWith(color: NazarColors.ink)
                  .resolve(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllDone extends StatelessWidget {
  const _AllDone({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NazarSpacing.xl),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (context, s, child) =>
                Transform.scale(scale: s, child: child),
            child: const NazarEye(size: 96),
          ),
          const SizedBox(height: NazarSpacing.md),
          Text('All caught up', style: NazarText.title.resolve(context)),
          const SizedBox(height: NazarSpacing.xxs),
          Text(
            'Every payment has a category.',
            style: NazarText.secondary.resolve(context),
          ),
        ],
      ),
    );
  }
}
