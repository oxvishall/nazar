import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/format/date.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../widgets/category_picker.dart';
import '../../widgets/transaction_row.dart';
import 'transaction_detail_screen.dart';
import '../../widgets/sliver_bottom_inset.dart';

/// Activity tab: every payment grouped by day, with search and a category
/// filter.
///
/// Swipe a row left to change its category, right to delete it.
class ActivityScreen extends StatefulWidget {
  /// Creates the Activity tab.
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String _query = '';
  Category? _filter;

  Future<void> _pickFilter() async {
    final choice = await showCategoryPicker(
      context,
      current: _filter,
      allowAll: true,
      title: 'Show',
    );
    if (choice != null) setState(() => _filter = choice.category);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final groups = store.groupedByDay(query: _query, category: _filter);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Activity'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _pickFilter,
              child: Semantics(
                label: 'Filter by category',
                child: Icon(
                  _filter == null
                      ? CupertinoIcons.line_horizontal_3_decrease_circle
                      : CupertinoIcons.line_horizontal_3_decrease_circle_fill,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                NazarSpacing.md,
                NazarSpacing.xs,
                NazarSpacing.md,
                0,
              ),
              child: CupertinoSearchTextField(
                placeholder: 'Search payee or note',
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          ),
          if (_filter != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NazarSpacing.lg,
                  NazarSpacing.sm,
                  NazarSpacing.lg,
                  0,
                ),
                child: Text(
                  'Showing ${_filter!.label} only',
                  style: NazarText.caption.resolve(context),
                ),
              ),
            ),
          if (groups.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No payments found',
                  style: NazarText.secondary.resolve(context),
                ),
              ),
            ),
          for (final group in groups)
            SliverToBoxAdapter(
              child: CupertinoListSection.insetGrouped(
                header: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatDayLabel(group.day, store.now)),
                    if (group.spentPaise > 0)
                      Text(formatRupees(group.spentPaise)),
                  ],
                ),
                children: [
                  for (final t in group.transactions)
                    _SwipeableRow(key: ValueKey(t.id), transaction: t),
                ],
              ),
            ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: NazarSpacing.xl),
          ),
          const SliverBottomInset(),
        ],
      ),
    );
  }
}

/// A [TransactionRow] with swipe actions: right deletes (after a confirm),
/// left opens the category picker. The row never actually slides away on a
/// left swipe; it snaps back once the category is chosen.
class _SwipeableRow extends StatelessWidget {
  const _SwipeableRow({super.key, required this.transaction});

  final Transaction transaction;

  Future<bool> _confirmDelete(BuildContext context) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete this payment?'),
        content: Text(
          '${formatRupees(transaction.amountPaise)} · ${transaction.payee}',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _changeCategory(BuildContext context) async {
    final store = AppScope.read(context);
    final choice = await showCategoryPicker(
      context,
      current: transaction.category,
    );
    final picked = choice?.category;
    if (picked != null) {
      await HapticFeedback.selectionClick();
      await store.setCategory(transaction.id, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss-${transaction.id}'),
      background: const _SwipeBackground(
        color: NazarColors.overBudget,
        icon: CupertinoIcons.delete,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: const _SwipeBackground(
        color: NazarColors.deepMint,
        icon: CupertinoIcons.tag,
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          await _changeCategory(context);
          return false;
        }
        return _confirmDelete(context);
      },
      onDismissed: (_) {
        HapticFeedback.mediumImpact();
        AppScope.read(context).delete(transaction.id);
      },
      child: TransactionRow(
        transaction: transaction,
        onTap: () => openTransactionDetail(context, transaction.id),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CupertinoDynamicColor.resolve(color, context),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NazarSpacing.lg),
          child: Icon(icon, color: CupertinoColors.white),
        ),
      ),
    );
  }
}
