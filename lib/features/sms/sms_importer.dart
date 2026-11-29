import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/transaction_store.dart';
import 'sms_parser.dart';

/// One SMS as read from the phone.
class SmsMessage {
  /// Creates a message.
  const SmsMessage({
    required this.sender,
    required this.body,
    required this.received,
  });

  /// Sender ID, e.g. "AX-HDFCBK-S".
  final String sender;

  /// Full text.
  final String body;

  /// When the phone received it.
  final DateTime received;

  /// Stable id for this exact SMS, so re-scanning never adds it twice.
  String get stableId =>
      'sms-${_fnv1a('$sender|${received.millisecondsSinceEpoch}|$body')}';
}

/// What an import did.
class SmsImportResult {
  /// Creates a result.
  const SmsImportResult({
    required this.added,
    required this.duplicates,
    required this.ignored,
    required this.banks,
  });

  /// Payments newly saved.
  final List<Transaction> added;

  /// Payments skipped because they were already known.
  final int duplicates;

  /// Messages that weren't payments (OTPs, promos, personal…).
  final int ignored;

  /// Banks seen in this batch, with how many payments each.
  final Map<String, int> banks;
}

/// Turns SMS into saved payments, without duplicates.
///
/// A payment is skipped when:
/// - this exact SMS was imported before (same [SmsMessage.stableId]);
/// - another payment already has the same reference, amount and direction
///   (bank and UPI app both texting about one payment);
/// - another payment has the same amount and direction within 3 minutes and
///   neither has a reference (the plan's "merge duplicates" rule).
///
/// A debit and a credit that are the same money moving (own-account
/// transfer, reversal) are both kept but left out of totals; see
/// [findOwnTransfers].
class SmsImporter {
  /// Creates an importer that saves into [store].
  SmsImporter(this.store);

  /// Where payments are saved.
  final TransactionStore store;

  static const _window = Duration(minutes: 3);

  /// Parses and saves [messages] (any order). Safe to call repeatedly with
  /// overlapping batches.
  Future<SmsImportResult> import(List<SmsMessage> messages) async {
    final sorted = [...messages]
      ..sort((a, b) => a.received.compareTo(b.received));
    final known = [...store.transactions];
    final knownIds = {for (final t in known) t.id};
    String refKey(Transaction t) =>
        '${t.reference}|${t.amountPaise}|${t.direction.name}';
    final knownRefs = {
      for (final t in known)
        if (t.reference != null) refKey(t),
    };

    final categorizer = store.categories?.categorizer;
    final added = <Transaction>[];
    final banks = <String, int>{};
    var duplicates = 0;
    var ignored = 0;

    bool nearDuplicate(Transaction t) => [...known, ...added].any(
      (o) =>
          o.reference == null &&
          t.reference == null &&
          o.amountPaise == t.amountPaise &&
          o.direction == t.direction &&
          o.date.difference(t.date).abs() <= _window,
    );

    for (final m in sorted) {
      final parsed = SmsParser.parse(
        sender: m.sender,
        body: m.body,
        received: m.received,
      );
      if (parsed == null) {
        ignored++;
        continue;
      }
      // Use the user's categories and learned rules when available.
      final category =
          categorizer?.categorize(
            parsed.payee,
            direction: parsed.direction,
            text: m.body,
          ) ??
          parsed.category;
      final t = Transaction(
        id: m.stableId,
        amountPaise: parsed.amountPaise,
        payee: parsed.payee,
        category: category,
        date: parsed.date,
        direction: parsed.direction,
        source: TransactionSource.sms,
        rawSms: m.body,
        reference: parsed.reference,
        bank: parsed.bank,
        needsReview: category == Category.other,
      );
      final dupe =
          knownIds.contains(t.id) ||
          (t.reference != null && knownRefs.contains(refKey(t))) ||
          nearDuplicate(t);
      if (dupe) {
        duplicates++;
        continue;
      }
      added.add(t);
      knownIds.add(t.id);
      if (t.reference != null) knownRefs.add(refKey(t));
      if (t.bank != null) {
        banks.update(t.bank!, (n) => n + 1, ifAbsent: () => 1);
      }
    }

    final paired = {
      for (final t in findOwnTransfers([...known, ...added], among: added))
        t.id: t,
    };
    final saved = [for (final t in added) paired.remove(t.id) ?? t];
    await store.addAll(saved);
    if (paired.isNotEmpty) await store.updateAll(paired.values.toList());
    return SmsImportResult(
      added: saved,
      duplicates: duplicates,
      ignored: ignored,
      banks: banks,
    );
  }
}

/// Finds debits and credits in [all] that are the same money moving between
/// the user's own accounts (or a payment and its reversal), and returns them
/// marked [Transaction.excluded] with category Transfers, so they count
/// neither as spending nor as income.
///
/// A pair is the same amount in opposite directions, not already excluded,
/// with either the same reference, or (when one has no reference) different
/// banks within 10 minutes. When [among] is given, only pairs that include
/// one of those payments are returned (the rest were checked before).
List<Transaction> findOwnTransfers(
  List<Transaction> all, {
  List<Transaction>? among,
}) {
  final candidates = [
    for (final t in all)
      if (t.source == TransactionSource.sms && !t.excluded) t,
  ];
  final fresh = among == null ? null : {for (final t in among) t.id};
  final used = <String>{};
  final result = <Transaction>[];

  bool pairs(Transaction a, Transaction b) {
    if (a.direction == b.direction || a.amountPaise != b.amountPaise) {
      return false;
    }
    if (a.reference != null && b.reference != null) {
      return a.reference == b.reference;
    }
    return a.bank != null &&
        b.bank != null &&
        a.bank != b.bank &&
        a.date.difference(b.date).abs() <= const Duration(minutes: 10);
  }

  for (final debit in candidates.where((t) => t.isDebit)) {
    if (used.contains(debit.id)) continue;
    for (final credit in candidates.where((t) => !t.isDebit)) {
      if (used.contains(credit.id) || !pairs(debit, credit)) continue;
      if (fresh != null &&
          !fresh.contains(debit.id) &&
          !fresh.contains(credit.id)) {
        continue;
      }
      used
        ..add(debit.id)
        ..add(credit.id);
      for (final t in [debit, credit]) {
        result.add(
          t.copyWith(
            excluded: true,
            needsReview: false,
            category: Category.transfer,
          ),
        );
      }
      break;
    }
  }
  return result;
}

/// 64-bit FNV-1a hash as hex: short, stable across runs and platforms.
String _fnv1a(String input) {
  var hash = 0xcbf29ce484222325;
  const prime = 0x100000001b3;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * prime) & 0xFFFFFFFFFFFFFFFF;
  }
  return hash.toUnsigned(64).toRadixString(16);
}
