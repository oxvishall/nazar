import '../../data/categorize.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/transaction_store.dart';
import 'sms_importer.dart';
import 'sms_parser.dart';

/// Fallback payees the parser uses when the SMS names no one; a better name
/// found by newer rules replaces these.
const _fallbackPayees = {
  'UPI payment',
  'UPI received',
  'Card payment',
  'Bank transfer',
  'Bank transfer received',
  'Payment',
  'Money received',
};

/// Re-reads every stored bank SMS with the current parser rules and fixes
/// what older versions got wrong:
/// - direction (paid ↔ received) and amount;
/// - payee for cash withdrawals/deposits (was the ATM's address) and for
///   payments that only had a fallback name;
/// - messages the parser now ignores (card bill receipts) are left out of
///   totals, not deleted;
/// - own-account transfers and reversals are paired and left out of totals.
///
/// The user's category choices (learned payee rules) are kept. Returns how
/// many payments changed. Safe to run more than once.
Future<int> repairSmsPayments(TransactionStore store) async {
  final categorizer = store.categories?.categorizer ?? const Categorizer();
  final changed = <String, Transaction>{};

  for (final t in store.transactions) {
    final raw = t.rawSms;
    if (t.source != TransactionSource.sms || raw == null) continue;
    final p = SmsParser.parseText(body: raw, received: t.date);
    if (p == null) {
      if (!t.excluded) changed[t.id] = t.copyWith(excluded: true);
      continue;
    }
    final cash =
        p.channel == PaymentChannel.atm ||
        p.channel == PaymentChannel.cashDeposit;
    final betterName =
        p.payee != t.payee &&
        (cash ||
            (_fallbackPayees.contains(t.payee) &&
                !_fallbackPayees.contains(p.payee)));
    final payee = betterName ? p.payee : t.payee;
    final flipped = p.direction != t.direction;
    if (!flipped && !betterName && p.amountPaise == t.amountPaise) continue;

    final userChose = categorizer.rules.containsKey(payeeKey(t.payee));
    Category? category;
    if (!userChose && (flipped || betterName)) {
      category = categorizer.categorize(
        payee,
        direction: p.direction,
        text: raw,
      );
    }
    changed[t.id] = t.copyWith(
      direction: p.direction,
      amountPaise: p.amountPaise,
      payee: payee,
      category: category,
      needsReview: category == null ? null : category == Category.other,
    );
  }

  final current = [for (final t in store.transactions) changed[t.id] ?? t];
  for (final t in findOwnTransfers(current)) {
    changed[t.id] = t;
  }
  await store.updateAll(changed.values.toList());
  return changed.length;
}
