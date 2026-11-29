import 'package:flutter/cupertino.dart';

import '../../../core/format/currency.dart';
import '../../../core/format/date.dart';
import '../../../core/theme/theme.dart';
import '../../../widgets/animated_rupees.dart';
import 'budget_ring.dart';

/// The hero card on Home: this month's spend in large type, the budget ring,
/// and one calm line about what's left.
class MonthSummaryCard extends StatelessWidget {
  /// Creates the card.
  const MonthSummaryCard({
    super.key,
    required this.month,
    required this.spentPaise,
    required this.budgetPaise,
  });

  /// Any date in the month being summarised.
  final DateTime month;

  /// Amount spent this month, in paise.
  final int spentPaise;

  /// Monthly budget, in paise.
  final int budgetPaise;

  @override
  Widget build(BuildContext context) {
    final used = budgetPaise == 0 ? 0.0 : spentPaise / budgetPaise;
    final left = budgetPaise - spentPaise;
    final status = left >= 0
        ? '${formatRupees(left)} left of ${formatRupees(budgetPaise)}'
        : "You're ${formatRupees(-left)} over budget";

    return Container(
      padding: const EdgeInsets.all(NazarSpacing.md),
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(NazarColors.card, context),
        borderRadius: BorderRadius.circular(NazarRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spent in ${formatMonth(month)}',
                  style: NazarText.secondary.resolve(context),
                ),
                const SizedBox(height: NazarSpacing.xxs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AnimatedRupees(
                    paise: spentPaise,
                    style: NazarText.amountHero.resolve(context),
                  ),
                ),
                const SizedBox(height: NazarSpacing.xxs),
                Text(
                  status,
                  style: NazarText.caption
                      .copyWith(
                        color: left >= 0 ? null : NazarColors.overBudget,
                      )
                      .resolve(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: NazarSpacing.md),
          BudgetRing(used: used),
        ],
      ),
    );
  }
}
