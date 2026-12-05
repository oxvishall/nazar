import '../../data/categorize.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/transaction_store.dart';
import '../sms/sms_parser.dart';
import 'notification_parser.dart';

/// Re-reads saved payment-app alerts with the current rules and fixes what
/// older versions got wrong:
/// - a credit card's "payment received towards your credit card" receipt
///   was saved as money in; it is removed (the bill payment itself is the
///   bank debit or the app's "Paid … to … Credit Card");
/// - "You've received a payment. Neha has paid you ₹750" was saved as "UPI
///   received"; it gets the person's name.
///
/// The user's category choices are kept. Returns how many payments changed
/// or were removed. Safe to run more than once.
Future<int> repairNotificationPayments(TransactionStore store) async {
  final categorizer = store.categories?.categorizer ?? const Categorizer();
  final remove = <String>[];
  final changed = <Transaction>[];
  for (final t in store.transactions) {
    final raw = t.rawNotification;
    if (t.source != TransactionSource.notification || raw == null) continue;
    if (SmsParser.isCardBillPayment(raw.toLowerCase())) {
      remove.add(t.id);
      continue;
    }
    if (!SmsParser.fallbackPayees.contains(t.payee)) continue;
    final name = NotificationParser.payeeIn(raw, t.direction);
    if (name == null) continue;
    final userChose = categorizer.rules.containsKey(payeeKey(t.payee));
    final category = userChose
        ? null
        : categorizer.categorize(name, direction: t.direction, text: raw);
    changed.add(
      t.copyWith(
        payee: name,
        category: category,
        needsReview: category == null ? null : category == Category.other,
      ),
    );
  }
  await store.removeAll(remove);
  await store.updateAll(changed);
  return remove.length + changed.length;
}
