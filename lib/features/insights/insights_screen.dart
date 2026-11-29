import 'package:flutter/cupertino.dart';

import '../../core/format/currency.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/transaction_store.dart';
import '../../widgets/category_tile.dart';
import 'report_period.dart';
import '../../widgets/sliver_bottom_inset.dart';

/// Insights tab: total spent this week, month or year and a bar per category,
/// largest first.
///
/// The two-sentence AI summary and "Ask" arrive in build step 4.
class InsightsScreen extends StatefulWidget {
  /// Creates the Insights tab.
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  ReportPeriod _period = ReportPeriod.month;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final (from, to) = _period.rangeAround(store.now);
    final totals = store.totalsByCategory(from, to);
    final total = totals.fold(0, (sum, t) => sum + t.amountPaise);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(largeTitle: Text('Insights')),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: NazarSpacing.lg,
              vertical: NazarSpacing.xs,
            ),
            sliver: SliverList.list(
              children: [
                CupertinoSlidingSegmentedControl<ReportPeriod>(
                  groupValue: _period,
                  onValueChanged: (p) {
                    if (p != null) setState(() => _period = p);
                  },
                  children: {
                    for (final p in ReportPeriod.values)
                      p: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: NazarSpacing.xs - 2,
                        ),
                        child: Text(p.label),
                      ),
                  },
                ),
                const SizedBox(height: NazarSpacing.xl),
                Text(
                  'Spent this ${_period.label.toLowerCase()}',
                  style: NazarText.secondary.resolve(context),
                ),
                Text(
                  formatRupees(total),
                  style: NazarText.amountHero.resolve(context),
                ),
                const SizedBox(height: NazarSpacing.xl),
                if (totals.isEmpty)
                  Text(
                    'Nothing spent in this period yet.',
                    style: NazarText.secondary.resolve(context),
                  )
                else
                  _CategoryBars(totals: totals, total: total),
              ],
            ),
          ),
          const SliverBottomInset(),
        ],
      ),
    );
  }
}

/// One horizontal bar per category, scaled to the largest category.
class _CategoryBars extends StatelessWidget {
  const _CategoryBars({required this.totals, required this.total});

  final List<CategoryTotal> totals;
  final int total;

  @override
  Widget build(BuildContext context) {
    final max = totals.first.amountPaise;
    final card = CupertinoDynamicColor.resolve(NazarColors.card, context);
    final track = CupertinoDynamicColor.resolve(NazarColors.track, context);

    return Container(
      padding: const EdgeInsets.all(NazarSpacing.md),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(NazarRadius.card),
      ),
      child: Column(
        children: [
          for (final (i, t) in totals.indexed) ...[
            if (i > 0) const SizedBox(height: NazarSpacing.md),
            Semantics(
              label:
                  '${t.category.label}: ${formatRupees(t.amountPaise)}, '
                  '${(t.amountPaise * 100 / total).round()} percent',
              excludeSemantics: true,
              child: Row(
                children: [
                  CategoryTile(category: t.category, size: 32),
                  const SizedBox(width: NazarSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                t.category.label,
                                style: NazarText.body.resolve(context),
                              ),
                            ),
                            Text(
                              formatRupees(t.amountPaise),
                              style: NazarText.bodyStrong.resolve(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: NazarSpacing.xxs),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(NazarRadius.pill),
                          child: Stack(
                            children: [
                              Container(height: 6, color: track),
                              FractionallySizedBox(
                                widthFactor: t.amountPaise / max,
                                child: Container(
                                  height: 6,
                                  color: t.category.tileColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
