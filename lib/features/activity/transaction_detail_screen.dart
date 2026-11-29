import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/format/date.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/models/transaction.dart';
import '../../widgets/category_picker.dart';
import '../categories/apply_category.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/transaction_row.dart' show categoryHeroTag;
import 'activity_screen.dart' show deleteWithUndo;
import '../../widgets/nazar_button.dart';

/// Opens the detail screen for the transaction with [id] on the current
/// tab's navigation stack.
void openTransactionDetail(BuildContext context, String id) {
  Navigator.of(context).push(
    CupertinoPageRoute<void>(
      builder: (_) => TransactionDetailScreen(transactionId: id),
    ),
  );
}

/// One payment in full: amount, payee, category, date, source, note and the
/// original SMS. The category, note, direction (Paid / Received) and whether
/// it counts in totals can be changed here.
///
/// Looks the transaction up by id on every build, so edits made elsewhere
/// show immediately; if it gets deleted the screen closes.
class TransactionDetailScreen extends StatelessWidget {
  /// Creates the detail screen for [transactionId].
  const TransactionDetailScreen({super.key, required this.transactionId});

  /// Id of the transaction to show.
  final String transactionId;

  Future<void> _pickCategory(BuildContext context, Transaction t) async {
    final choice = await showCategoryPicker(context, current: t.category);
    final picked = choice?.category;
    if (picked == null || !context.mounted) return;
    await applyCategory(context, t, picked);
  }

  Future<void> _editNote(BuildContext context, Transaction t) async {
    final store = AppScope.read(context);
    final controller = TextEditingController(text: t.note);
    final note = await showCupertinoDialog<String>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Note'),
        content: Padding(
          padding: const EdgeInsets.only(top: NazarSpacing.sm),
          child: CupertinoTextField(
            controller: controller,
            autofocus: true,
            placeholder: 'Add a note',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note != null) await store.update(t.copyWith(note: note));
  }

  /// Closes the screen and deletes [t], offering Undo in a toast.
  void _delete(BuildContext context, Transaction t) {
    final navigator = Navigator.of(context);
    final toastContext = navigator.context;
    navigator.pop();
    deleteWithUndo(toastContext, t);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final t = store.byId(transactionId);
    if (t == null) {
      return const CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(),
        child: Center(child: Text('This payment was deleted.')),
      );
    }

    final amount = formatRupees(t.amountPaise, showPaise: true);

    return CupertinoPageScaffold(
      backgroundColor: NazarColors.groupedBackground,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Payment'),
        previousPageTitle: 'Back',
      ),
      child: SafeArea(
        child: ListView(
          children: [
            const SizedBox(height: NazarSpacing.xl),
            Center(
              child: Hero(
                tag: categoryHeroTag(t.id),
                child: CategoryTile(category: t.category, size: 56),
              ),
            ),
            const SizedBox(height: NazarSpacing.sm),
            Center(
              child: Text(
                t.isDebit ? amount : '+$amount',
                style: NazarText.amountHero
                    .copyWith(
                      color: t.excluded
                          ? NazarColors.inkSecondary
                          : t.isDebit
                          ? null
                          : NazarColors.deepMint,
                      decoration: t.excluded
                          ? TextDecoration.lineThrough
                          : null,
                    )
                    .resolve(context),
              ),
            ),
            Center(
              child: Text(
                '${t.isDebit ? 'Paid to' : 'Received from'} ${t.payee}',
                style: NazarText.secondary.resolve(context),
              ),
            ),
            const SizedBox(height: NazarSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NazarSpacing.lg),
              child: CupertinoSlidingSegmentedControl<Direction>(
                groupValue: t.direction,
                onValueChanged: (d) {
                  if (d == null) return;
                  HapticFeedback.selectionClick();
                  store.setDirection(t.id, d);
                },
                children: const {
                  Direction.debit: _SegmentLabel(
                    icon: CupertinoIcons.arrow_up_right,
                    label: 'Paid',
                  ),
                  Direction.credit: _SegmentLabel(
                    icon: CupertinoIcons.arrow_down_left,
                    label: 'Received',
                  ),
                },
              ),
            ),
            if (t.needsReview)
              Padding(
                padding: const EdgeInsets.only(top: NazarSpacing.md),
                child: Center(
                  child: NazarButton(
                    label: 'Looks right',
                    icon: CupertinoIcons.checkmark_alt,
                    style: NazarButtonStyle.tinted,
                    compact: true,
                    expand: false,
                    onPressed: () =>
                        store.update(t.copyWith(needsReview: false)),
                  ),
                ),
              ),
            CupertinoListSection.insetGrouped(
              children: [
                CupertinoListTile(
                  title: const Text('Category'),
                  additionalInfo: Text(t.category.label),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _pickCategory(context, t),
                ),
                CupertinoListTile(
                  title: const Text('Date'),
                  additionalInfo: Text(formatDateTime(t.date)),
                ),
                CupertinoListTile(
                  title: const Text('Logged from'),
                  additionalInfo: Text(
                    t.source == TransactionSource.sms
                        ? 'Bank SMS'
                        : 'Added by you',
                  ),
                ),
                CupertinoListTile(
                  title: const Text('Note'),
                  additionalInfo: Text(
                    (t.note?.isEmpty ?? true) ? 'Add' : t.note!,
                  ),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _editNote(context, t),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              footer: const Text(
                'Turn off for money moved between your own accounts, a '
                'reversal or a card bill, so it is not counted twice.',
              ),
              children: [
                CupertinoListTile(
                  title: Text(t.isDebit ? 'Count as spent' : 'Count as income'),
                  trailing: CupertinoSwitch(
                    value: !t.excluded,
                    activeTrackColor: CupertinoDynamicColor.resolve(
                      NazarColors.deepMint,
                      context,
                    ),
                    onChanged: (on) {
                      HapticFeedback.selectionClick();
                      store.setExcluded(t.id, excluded: !on);
                    },
                  ),
                ),
              ],
            ),
            if (t.rawSms != null)
              CupertinoListSection.insetGrouped(
                header: const Text('Original SMS'),
                footer: const Text('Stays on this phone.'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(NazarSpacing.md),
                    child: Text(
                      t.rawSms!,
                      style: NazarText.secondary.resolve(context),
                    ),
                  ),
                ],
              ),
            CupertinoListSection.insetGrouped(
              children: [
                CupertinoListTile(
                  title: Text(
                    'Delete payment',
                    style: const TextStyle(
                      color: NazarColors.overBudget,
                    ).resolve(context),
                  ),
                  onTap: () => _delete(context, t),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Icon + word inside the Paid / Received control.
class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NazarSpacing.xs),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: NazarSpacing.xxs),
        Text(label),
      ],
    ),
  );
}
