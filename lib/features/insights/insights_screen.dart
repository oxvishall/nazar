import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/models/category.dart';
import '../../data/transaction_store.dart';
import '../../widgets/animated_rupees.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/pressable.dart';
import '../../widgets/sliver_bottom_inset.dart';
import '../../widgets/transaction_row.dart';
import '../activity/transaction_detail_screen.dart';
import 'report_period.dart';

/// Insights tab: total spent this week, month or year (counts to the new
/// value when the period changes), how it compares with the previous
/// period, and a bar per category. Tap a category to see its payments.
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
  Category? _expanded;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final (from, to) = _period.rangeAround(store.now);
    final (prevFrom, prevTo) = _period.previousRangeAround(store.now);
    final totals = store.totalsByCategory(from, to);
    final total = totals.fold(0, (sum, t) => sum + t.amountPaise);
    final previous = store
        .totalsByCategory(prevFrom, prevTo)
        .fold(0, (sum, t) => sum + t.amountPaise);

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
                    if (p == null) return;
                    HapticFeedback.selectionClick();
                    setState(() {
                      _period = p;
                      _expanded = null;
                    });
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
                  'Spent this ${_period.name}',
                  style: NazarText.secondary.resolve(context),
                ),
                AnimatedRupees(
                  paise: total,
                  style: NazarText.amountHero.resolve(context),
                ),
                _Comparison(
                  current: total,
                  previous: previous,
                  label: _period.previousLabel,
                ),
                const SizedBox(height: NazarSpacing.xl),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: totals.isEmpty
                      ? Text(
                          'Nothing spent in this period yet.',
                          key: const ValueKey('empty'),
                          style: NazarText.secondary.resolve(context),
                        )
                      : _CategoryBars(
                          key: ValueKey(_period),
                          totals: totals,
                          total: total,
                          expanded: _expanded,
                          from: from,
                          to: to,
                          onToggle: (c) => setState(
                            () => _expanded = _expanded == c ? null : c,
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SliverBottomInset(),
        ],
      ),
    );
  }
}

/// "₹1,200 less than last month" with an arrow; calm wording, colour only
/// hints (mint for less, orange for more).
class _Comparison extends StatelessWidget {
  const _Comparison({
    required this.current,
    required this.previous,
    required this.label,
  });

  final int current;
  final int previous;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (previous == 0) {
      return Text(
        'Nothing to compare with $label.',
        style: NazarText.caption.resolve(context),
      );
    }
    final diff = current - previous;
    final less = diff <= 0;
    final color = CupertinoDynamicColor.resolve(
      less ? NazarColors.deepMint : NazarColors.nearBudget,
      context,
    );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Row(
        key: ValueKey('$current-$previous'),
        children: [
          Icon(
            less
                ? CupertinoIcons.arrow_down_right
                : CupertinoIcons.arrow_up_right,
            size: 14,
            color: color,
          ),
          const SizedBox(width: NazarSpacing.xxs),
          Text(
            '${formatRupees(diff.abs())} ${less ? 'less' : 'more'} than $label',
            style: NazarText.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// One bar per category, scaled to the largest. Bars grow in; tapping a row
/// expands it to list that category's payments in the period.
class _CategoryBars extends StatelessWidget {
  const _CategoryBars({
    super.key,
    required this.totals,
    required this.total,
    required this.expanded,
    required this.from,
    required this.to,
    required this.onToggle,
  });

  final List<CategoryTotal> totals;
  final int total;
  final Category? expanded;
  final DateTime from;
  final DateTime to;
  final ValueChanged<Category> onToggle;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final max = totals.first.amountPaise;
    final card = CupertinoDynamicColor.resolve(NazarColors.card, context);
    final track = CupertinoDynamicColor.resolve(NazarColors.track, context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: NazarSpacing.xs),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(NazarRadius.card),
      ),
      child: Column(
        children: [
          for (final (i, t) in totals.indexed) ...[
            Pressable(
              pressedScale: 0.98,
              onTap: () => onToggle(t.category),
              child: Semantics(
                button: true,
                label:
                    '${t.category.label}: ${formatRupees(t.amountPaise)}, '
                    '${(t.amountPaise * 100 / total).round()} percent',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NazarSpacing.md,
                    vertical: NazarSpacing.sm,
                  ),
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
                                AnimatedRotation(
                                  turns: expanded == t.category ? 0.25 : 0,
                                  duration: const Duration(milliseconds: 220),
                                  child: Icon(
                                    CupertinoIcons.chevron_right,
                                    size: 14,
                                    color: CupertinoDynamicColor.resolve(
                                      NazarColors.inkSecondary,
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: NazarSpacing.xxs),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                NazarRadius.pill,
                              ),
                              child: Stack(
                                children: [
                                  Container(height: 6, color: track),
                                  TweenAnimationBuilder<double>(
                                    tween: Tween(
                                      begin: 0,
                                      end: t.amountPaise / max,
                                    ),
                                    duration: Duration(
                                      milliseconds: 600 + i * 80,
                                    ),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, f, _) =>
                                        FractionallySizedBox(
                                          widthFactor: f,
                                          child: Container(
                                            height: 6,
                                            color: t.category.tileColor,
                                          ),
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
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: expanded != t.category
                  ? const SizedBox(width: double.infinity)
                  : Column(
                      children: [
                        for (final tx in store.transactions.where(
                          (x) =>
                              x.isDebit &&
                              x.category == t.category &&
                              !x.date.isBefore(from) &&
                              x.date.isBefore(to),
                        ))
                          TransactionRow(
                            transaction: tx,
                            onTap: () => openTransactionDetail(context, tx.id),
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
