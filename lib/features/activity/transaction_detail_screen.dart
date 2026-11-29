import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/format/date.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/models/transaction.dart';
import '../../widgets/category_picker.dart';
import '../../widgets/category_tile.dart';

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
/// original SMS. The category and note can be changed here.
///
/// Looks the transaction up by id on every build, so edits made elsewhere
/// show immediately; if it gets deleted the screen closes.
class TransactionDetailScreen extends StatelessWidget {
  /// Creates the detail screen for [transactionId].
  const TransactionDetailScreen({super.key, required this.transactionId});

  /// Id of the transaction to show.
  final String transactionId;

  Future<void> _pickCategory(BuildContext context, Transaction t) async {
    final store = AppScope.read(context);
    final choice = await showCategoryPicker(context, current: t.category);
    final picked = choice?.category;
    if (picked == null) return;
    HapticFeedback.selectionClick();
    await store.setCategory(t.id, picked);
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

  Future<void> _delete(BuildContext context, Transaction t) async {
    final store = AppScope.read(context);
    final navigator = Navigator.of(context);
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete this payment?'),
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
    if (ok != true) return;
    navigator.pop();
    HapticFeedback.mediumImpact();
    await store.delete(t.id);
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
            Center(child: CategoryTile(category: t.category, size: 56)),
            const SizedBox(height: NazarSpacing.sm),
            Center(
              child: Text(
                t.isDebit ? amount : '+$amount',
                style: NazarText.amountHero.resolve(context),
              ),
            ),
            Center(
              child: Text(t.payee, style: NazarText.secondary.resolve(context)),
            ),
            if (t.needsReview)
              Padding(
                padding: const EdgeInsets.only(top: NazarSpacing.md),
                child: Center(
                  child: CupertinoButton.tinted(
                    sizeStyle: CupertinoButtonSize.small,
                    borderRadius: BorderRadius.circular(NazarRadius.pill),
                    onPressed: () =>
                        store.update(t.copyWith(needsReview: false)),
                    child: const Text('Looks right'),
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
                  title: const Text('Type'),
                  additionalInfo: Text(t.isDebit ? 'Paid' : 'Received'),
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
