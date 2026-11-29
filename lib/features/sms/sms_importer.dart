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
/// - another payment already has the same reference (bank and UPI app both
///   texting about one payment);
/// - another payment has the same amount and direction within 3 minutes and
///   neither has a reference (the plan's "merge duplicates" rule).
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
    final knownRefs = {
      for (final t in known)
        if (t.reference != null) t.reference!,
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
          (t.reference != null && knownRefs.contains(t.reference)) ||
          nearDuplicate(t);
      if (dupe) {
        duplicates++;
        continue;
      }
      added.add(t);
      knownIds.add(t.id);
      if (t.reference != null) knownRefs.add(t.reference!);
      if (t.bank != null) {
        banks.update(t.bank!, (n) => n + 1, ifAbsent: () => 1);
      }
    }

    await store.addAll(added);
    return SmsImportResult(
      added: added,
      duplicates: duplicates,
      ignored: ignored,
      banks: banks,
    );
  }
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
