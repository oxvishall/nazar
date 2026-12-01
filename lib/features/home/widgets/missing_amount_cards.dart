import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../core/format/currency.dart';
import '../../../core/format/date.dart';
import '../../../core/theme/theme.dart';
import '../../../data/app_scope.dart';
import '../../../data/models/category.dart';
import '../../../data/settings_store.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/toast.dart';
import '../../quick_add/quick_add_sheet.dart';
import '../balance_gaps.dart';

/// "Missing amount" cards on Home: money that left a bank account without
/// Nazar logging it (see [findBalanceGaps]), with three choices: add it as
/// an expense (Quick add, amount filled in, the user picks the category),
/// it was a cash withdrawal, or ignore. Nothing is added without a tap.
///
/// Shows the two newest; hidden when there are none.
class MissingAmountCards extends StatelessWidget {
  /// Creates the cards for [gaps] (newest first).
  const MissingAmountCards({super.key, required this.gaps});

  /// Gaps to ask about.
  final List<BalanceGap> gaps;

  @override
  Widget build(BuildContext context) {
    if (gaps.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final g in gaps.take(2))
          Padding(
            padding: const EdgeInsets.only(top: NazarSpacing.sm),
            child: _GapCard(key: ValueKey(g.id), gap: g),
          ),
      ],
    );
  }
}

/// "since 9:40 AM", "since yesterday", "since Mon, 16 Nov".
String sinceLabel(DateTime since, DateTime now) {
  final label = formatDayLabel(since, now);
  return switch (label) {
    'Today' => 'since ${formatTime(since)}',
    'Yesterday' => 'since yesterday',
    _ => 'since $label',
  };
}

class _GapCard extends StatelessWidget {
  const _GapCard({super.key, required this.gap});

  final BalanceGap gap;

  void _addAsExpense(BuildContext context) {
    HapticFeedback.lightImpact();
    showQuickAddSheet(
      context,
      prefill: QuickAddPrefill(
        amountPaise: gap.amountPaise,
        date: gap.until,
        hint:
            '${formatRupees(gap.amountPaise)} left ${gap.accountLabel} '
            '${sinceLabel(gap.since, AppScope.read(context).now)}. '
            'What was it?',
        bank: gap.bank,
        account: gap.account,
      ),
    );
  }

  Future<void> _cash(BuildContext context) async {
    final store = AppScope.read(context);
    final t = await store.addManual(
      amountPaise: gap.amountPaise,
      payee: 'Cash withdrawal',
      category: Category.cash,
      date: gap.until,
      bank: gap.bank,
      account: gap.account,
    );
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    showToast(
      context,
      'Logged ${formatRupees(t.amountPaise)} as cash',
      actionLabel: 'Undo',
      onAction: () => store.delete(t.id),
    );
  }

  void _ignore(BuildContext context) {
    HapticFeedback.lightImpact();
    final settings = SettingsScope.read(context);
    settings.dismissGap(gap.id);
    showToast(
      context,
      'Ignored ${formatRupees(gap.amountPaise)} on ${gap.accountLabel}',
      actionLabel: 'Undo',
      onAction: () => settings.undismissGap(gap.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = AppScope.of(context).now;
    final accent = CupertinoDynamicColor.resolve(NazarColors.deepMint, context);
    return Container(
      padding: const EdgeInsets.all(NazarSpacing.md),
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(NazarColors.glassCard, context),
        borderRadius: BorderRadius.circular(NazarRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: NazarSize.badge,
                height: NazarSize.badge,
                decoration: const BoxDecoration(
                  color: NazarColors.peach,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.question,
                  size: NazarSize.badgeIcon,
                  color: NazarColors.onTile,
                ),
              ),
              const SizedBox(width: NazarSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatRupees(gap.amountPaise)} unaccounted',
                      style: NazarText.title.resolve(context),
                    ),
                    const SizedBox(height: NazarSpacing.xxs),
                    Text(
                      'On ${gap.accountLabel} '
                      '${sinceLabel(gap.since, now)}. Add it?',
                      style: NazarText.caption.resolve(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: NazarSpacing.sm),
          Wrap(
            spacing: NazarSpacing.xs,
            runSpacing: NazarSpacing.xs,
            children: [
              _Pill(
                label: 'Add as expense',
                fill: accent,
                ink: CupertinoDynamicColor.resolve(
                  NazarColors.onAccent,
                  context,
                ),
                onTap: () => _addAsExpense(context),
              ),
              _Pill(
                label: 'It was cash',
                fill: CupertinoDynamicColor.resolve(NazarColors.track, context),
                ink: CupertinoDynamicColor.resolve(NazarColors.ink, context),
                onTap: () => _cash(context),
              ),
              _Pill(
                label: 'Ignore',
                fill: NazarColors.clear,
                ink: CupertinoDynamicColor.resolve(
                  NazarColors.inkSecondary,
                  context,
                ),
                onTap: () => _ignore(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.fill,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final Color fill;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Semantics(
      button: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: NazarSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: NazarSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(NazarRadius.pill),
        ),
        child: Text(
          label,
          style: NazarText.caption
              .copyWith(color: ink, fontWeight: FontWeight.w600)
              .resolve(context),
        ),
      ),
    ),
  );
}
