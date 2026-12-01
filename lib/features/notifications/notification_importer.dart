import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/transaction_store.dart';
import '../sms/payment_match.dart';
import '../sms/sms_importer.dart' show findOwnTransfers;
import 'notification_parser.dart';
import 'payment_apps.dart';

/// What a notification import did.
class NotificationImportResult {
  /// Creates a result.
  const NotificationImportResult({
    required this.added,
    required this.merged,
    required this.ignored,
  });

  /// Payments newly logged (the bank sent no SMS about them, or not yet).
  final List<Transaction> added;

  /// Notifications about payments already logged from bank SMS; the
  /// notification was added to that payment (often a better payee name).
  final int merged;

  /// Notifications that weren't payments, or were already known. They are
  /// dropped, never stored.
  final int ignored;
}

/// Turns payment app notifications into payments, without duplicates.
///
/// - The same notification read twice is skipped (same
///   [PaymentNotification.stableId]). The Android listener also never
///   queues one notification twice, which covers alerts already merged
///   into a bank SMS payment.
/// - A bank SMS payment for the same money ([samePayment]) that has no
///   alert yet gets the notification merged in rather than a second
///   payment.
/// - Another app's notification about the same payment (Google Pay and the
///   bank's app both notifying) is skipped.
/// - Two notifications from the same app with the same amount a minute
///   apart (two ₹20 chais) are two payments.
class NotificationImporter {
  /// Creates an importer that saves into [store].
  NotificationImporter(this.store);

  /// Where payments are saved.
  final TransactionStore store;

  /// Parses and saves [items] (any order). Safe to call again with the
  /// same notifications.
  Future<NotificationImportResult> import(
    List<PaymentNotification> items,
  ) async {
    final sorted = [...items]..sort((a, b) => a.posted.compareTo(b.posted));
    final known = [...store.transactions];
    final knownIds = {for (final t in known) t.id};
    final categorizer = store.categories?.categorizer;
    final added = <Transaction>[];
    final updated = <String, Transaction>{};
    var ignored = 0;

    for (final n in sorted) {
      final parsed = NotificationParser.parse(n);
      if (parsed == null || knownIds.contains(n.stableId)) {
        ignored++;
        continue;
      }
      final text = n.fullText;
      // A self transfer is no spending or income: keep it out of totals.
      final category = parsed.ownTransfer
          ? Category.transfer
          : categorizer?.categorize(
                  parsed.payee,
                  direction: parsed.direction,
                  text: text,
                ) ??
                parsed.category;
      final t = Transaction(
        id: n.stableId,
        amountPaise: parsed.amountPaise,
        payee: parsed.payee,
        category: category,
        date: parsed.date,
        direction: parsed.direction,
        source: TransactionSource.notification,
        reference: parsed.reference,
        bank: parsed.bank,
        account: parsed.account,
        needsReview: category == Category.other,
        excluded: parsed.ownTransfer,
        rawNotification: text,
        app: paymentApps[n.packageName]!.name,
      );

      // 1. The bank's SMS for it, not yet merged with an alert.
      final sms = closestTwin(t, anyPayee: true, [
        for (final o in known)
          if (o.source == TransactionSource.sms && o.rawNotification == null) o,
      ]);
      if (sms != null) {
        final one = mergeSmsWithNotification(
          sms: sms,
          notification: t,
          smsWasSaved: true,
        );
        updated[one.id] = one;
        known[known.indexOf(sms)] = one;
        continue;
      }
      // 2. Another app's alert about the same payment (Google Pay and the
      // bank's app), alone or already merged. The same app's alert with
      // the same amount is another payment, unless the reference matches.
      final otherApp = closestTwin(t, [
        for (final o in known)
          if (o.rawNotification != null &&
              (o.app != t.app ||
                  (o.reference != null && o.reference == t.reference)))
            o,
      ]);
      if (otherApp != null) {
        ignored++;
        continue;
      }
      added.add(t);
      known.add(t);
      knownIds.add(t.id);
    }

    // A self transfer's bank credit on the other account is not income.
    for (final t in findOwnTransfers(
      known,
      among: [...added, ...updated.values],
    )) {
      final i = added.indexWhere((a) => a.id == t.id);
      if (i == -1) {
        updated[t.id] = t;
      } else {
        added[i] = t;
      }
    }
    await store.addAll(added);
    await store.updateAll(updated.values.toList());
    return NotificationImportResult(
      added: added,
      merged: updated.length,
      ignored: ignored,
    );
  }
}
