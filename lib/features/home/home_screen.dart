import 'package:flutter/cupertino.dart';

import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/settings_store.dart';
import '../../widgets/transaction_row.dart';
import '../activity/transaction_detail_screen.dart';
import '../quick_add/quick_add_sheet.dart';
import 'widgets/month_summary_card.dart';
import '../../widgets/sliver_bottom_inset.dart';

/// Home tab: this month's total and budget ring, a "needs review" chip when
/// the app is unsure about some payments, and the 5 latest payments. The +
/// button opens Quick add.
class HomeScreen extends StatelessWidget {
  /// Creates the Home tab.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final latest = store.latest();
    final reviewCount = store.needsReviewCount;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Home'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => showQuickAddSheet(context),
              child: Semantics(
                label: 'Quick add',
                child: const Icon(CupertinoIcons.add_circled_solid, size: 28),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              NazarSpacing.lg,
              NazarSpacing.xs,
              NazarSpacing.lg,
              0,
            ),
            sliver: SliverList.list(
              children: [
                MonthSummaryCard(
                  month: store.now,
                  spentPaise: store.spentInMonth(),
                  budgetPaise: SettingsScope.of(context).monthlyBudgetPaise,
                ),
                if (reviewCount > 0) ...[
                  const SizedBox(height: NazarSpacing.sm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _ReviewChip(count: reviewCount),
                  ),
                ],
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: latest.isEmpty
                ? const _EmptyLatest()
                : CupertinoListSection.insetGrouped(
                    header: const Text('Latest'),
                    children: [
                      for (final t in latest)
                        TransactionRow(
                          transaction: t,
                          onTap: () => openTransactionDetail(context, t.id),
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

/// Pill showing how many payments need the user's confirmation.
class _ReviewChip extends StatelessWidget {
  const _ReviewChip({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: NazarSpacing.sm,
        vertical: NazarSpacing.xs - 2,
      ),
      decoration: BoxDecoration(
        color: NazarColors.butter,
        borderRadius: BorderRadius.circular(NazarRadius.pill),
      ),
      child: Text(
        count == 1 ? '1 needs review' : '$count need review',
        style: NazarText.caption
            .copyWith(color: NazarColors.onTile, fontWeight: FontWeight.w600)
            .resolve(context),
      ),
    );
  }
}

/// Shown on first launch before any payment is logged.
class _EmptyLatest extends StatelessWidget {
  const _EmptyLatest();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(NazarSpacing.xxl),
      child: Text(
        'No payments yet. They will show up here as soon as one is logged.',
        textAlign: TextAlign.center,
        style: NazarText.secondary.resolve(context),
      ),
    );
  }
}
