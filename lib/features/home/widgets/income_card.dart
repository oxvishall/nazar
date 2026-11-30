import 'package:flutter/cupertino.dart';

import '../../../core/format/currency.dart';
import '../../../core/theme/theme.dart';
import '../../../widgets/animated_rupees.dart';
import '../../../widgets/pressable.dart';
import 'budget_ring.dart' show budgetColor;

/// Home card for the monthly income the user entered: what's left after
/// this month's spending (income − spent, which can go below zero), a bar
/// of how much of the income is used, and the sum it came from.
///
/// With no income set it is a small prompt to add one. Tapping either
/// version calls [onEdit].
class IncomeCard extends StatelessWidget {
  /// Creates the card.
  const IncomeCard({
    super.key,
    required this.incomePaise,
    required this.spentPaise,
    required this.onEdit,
  });

  /// Monthly income in paise; 0 when not set.
  final int incomePaise;

  /// Spent this month, in paise.
  final int spentPaise;

  /// Opens the income editor.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: CupertinoDynamicColor.resolve(NazarColors.glassCard, context),
      borderRadius: BorderRadius.circular(NazarRadius.card),
    );
    final secondary = CupertinoDynamicColor.resolve(
      NazarColors.inkSecondary,
      context,
    );

    if (incomePaise <= 0) {
      return Pressable(
        onTap: onEdit,
        child: Semantics(
          button: true,
          label: 'Add your monthly income',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.all(NazarSpacing.md),
            decoration: decoration,
            child: Row(
              children: [
                const _Badge(icon: CupertinoIcons.add),
                const SizedBox(width: NazarSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add your monthly income',
                        style: NazarText.bodyStrong.resolve(context),
                      ),
                      Text(
                        "See what's left after spending",
                        style: NazarText.caption.resolve(context),
                      ),
                    ],
                  ),
                ),
                Icon(CupertinoIcons.chevron_right, size: 14, color: secondary),
              ],
            ),
          ),
        ),
      );
    }

    final left = incomePaise - spentPaise;
    final used = spentPaise / incomePaise;
    final over = left < 0;
    final barColor = CupertinoDynamicColor.resolve(budgetColor(used), context);
    final status = over
        ? 'You spent ${formatRupees(-left)} more than your income'
        : '${formatRupees(incomePaise)} income − '
              '${formatRupees(spentPaise)} spent';

    return Pressable(
      onTap: onEdit,
      child: Semantics(
        button: true,
        label: over
            ? '${formatRupees(-left)} over your income. Edit income'
            : '${formatRupees(left)} left from your income. Edit income',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(NazarSpacing.md),
          decoration: decoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      over ? 'Over your income' : 'Left from your income',
                      style: NazarText.secondary.resolve(context),
                    ),
                  ),
                  Icon(CupertinoIcons.pencil, size: 16, color: secondary),
                ],
              ),
              const SizedBox(height: NazarSpacing.xxs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AnimatedRupees(
                  paise: left,
                  style: NazarText.title
                      .copyWith(
                        fontSize: 28,
                        color: over ? NazarColors.overBudget : null,
                      )
                      .resolve(context),
                ),
              ),
              const SizedBox(height: NazarSpacing.xs),
              ClipRRect(
                borderRadius: BorderRadius.circular(NazarRadius.pill),
                child: SizedBox(
                  height: 8,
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
                        tween: Tween(begin: 0, end: used.clamp(0, 1)),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: v,
                          heightFactor: 1,
                          child: ColoredBox(color: barColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: NazarSpacing.xs),
              Text(status, style: NazarText.caption.resolve(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: const BoxDecoration(
      color: NazarColors.mint,
      shape: BoxShape.circle,
    ),
    child: Icon(icon, size: 18, color: NazarColors.onTile),
  );
}
