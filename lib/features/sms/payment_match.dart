import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import 'sms_parser.dart';

/// How far apart a bank SMS and an app notification about the same payment
/// can be (when neither has the UPI reference).
const sameMomentWindow = Duration(minutes: 3);

/// True when a payment app alert says the money moved between the user's
/// own accounts: "Self transfer", "sent to self", "transferred to your own
/// account", "between your accounts". Merely mentioning an account the
/// money came *from* ("from your own bank account") doesn't count.
bool isOwnTransferText(String text) =>
    _ownTransfer.hasMatch(text.toLowerCase());

final _ownTransfer = RegExp(
  r'\bself[- ]?transfer\b'
  r'|\b(sent|paid|transferred|moved|added) to (self|your own (bank )?(a/?c|account))\b'
  r'|\bbetween your (own )?accounts\b',
);

/// True when [t] is the user's own-account transfer as an app alert said
/// (alone, or merged with its bank SMS): left out of totals, in Transfers,
/// with the alert text saying so.
bool isSelfTransferAlert(Transaction t) =>
    t.excluded &&
    t.category == Category.transfer &&
    t.rawNotification != null &&
    isOwnTransferText(t.rawNotification!);

/// True when [t] has only a stand-in name ("UPI payment"), not a payee.
bool hasNoPayee(Transaction t) => SmsParser.fallbackPayees.contains(t.payee);

/// True when [a] and [b], from different sources (bank SMS, app
/// notification), are one payment:
/// - the same UPI reference and direction, or
/// - the same amount and direction within [sameMomentWindow], with payees
///   that look alike or where one has no payee.
///
/// Two different 12-digit UPI references mean two payments, however close.
bool samePayment(Transaction a, Transaction b) {
  if (a.direction != b.direction) return false;
  final ra = a.reference;
  final rb = b.reference;
  if (ra != null && rb != null) {
    if (ra == rb) return true;
    if (_upiRef.hasMatch(ra) && _upiRef.hasMatch(rb)) return false;
  }
  return a.amountPaise == b.amountPaise &&
      a.date.difference(b.date).abs() <= sameMomentWindow &&
      (hasNoPayee(a) || hasNoPayee(b) || payeesMatch(a.payee, b.payee));
}

final _upiRef = RegExp(r'^\d{12}$');

const _filler = {
  'the',
  'and',
  'pvt',
  'ltd',
  'private',
  'limited',
  'store',
  'stores',
  'shop',
  'mr',
  'mrs',
  'ms',
};

/// Loose name match: "RAJU TEA STALL" ~ "Raju Tea", "swiggy" ~ "Swiggy
/// Limited", "amit k" ~ "Amit Kumar".
bool payeesMatch(String a, String b) {
  String norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  final na = norm(a);
  final nb = norm(b);
  if (na.isEmpty || nb.isEmpty) return false;
  if (na == nb) return true;
  final ca = na.replaceAll(' ', '');
  final cb = nb.replaceAll(' ', '');
  if (ca.length >= 3 &&
      cb.length >= 3 &&
      (ca.contains(cb) || cb.contains(ca))) {
    return true;
  }
  Set<String> words(String s) => {
    for (final w in s.split(' '))
      if (w.length >= 3 && !_filler.contains(w)) w,
  };
  return words(na).intersection(words(nb)).isNotEmpty;
}

/// One payment from the bank's [sms] and the app's [notification]. The
/// bank's values win (amount, date, reference, account, balance); the
/// notification fills gaps (a real payee name instead of "UPI payment").
/// Both texts are kept so the user can see where it came from.
///
/// The category of the one already saved ([smsWasSaved] says which) wins,
/// since the user may have changed it; the newcomer's guess is only used
/// when the saved one is still an unconfirmed Other.
///
/// The result keeps the SMS payment's id.
Transaction mergeSmsWithNotification({
  required Transaction sms,
  required Transaction notification,
  required bool smsWasSaved,
}) {
  final payee = hasNoPayee(sms) && !hasNoPayee(notification)
      ? notification.payee
      : sms.payee;
  final saved = smsWasSaved ? sms : notification;
  final fresh = smsWasSaved ? notification : sms;
  final keepSaved = saved.category != Category.other || !saved.needsReview;
  final category = keepSaved ? saved.category : fresh.category;
  final needsReview = keepSaved ? saved.needsReview : fresh.needsReview;
  return Transaction(
    id: sms.id,
    amountPaise: sms.amountPaise,
    payee: payee,
    category: category,
    date: sms.date,
    direction: sms.direction,
    source: TransactionSource.sms,
    note: sms.note ?? notification.note,
    rawSms: sms.rawSms,
    reference: sms.reference ?? notification.reference,
    bank: sms.bank ?? notification.bank,
    needsReview: needsReview,
    excluded: sms.excluded || notification.excluded,
    account: sms.account ?? notification.account,
    balancePaise: sms.balancePaise,
    rawNotification: notification.rawNotification,
    app: notification.app,
  );
}

/// The payment in [candidates] closest in time to [t] that [samePayment]
/// says is the same, or null.
Transaction? closestTwin(Transaction t, Iterable<Transaction> candidates) {
  Transaction? best;
  for (final o in candidates) {
    if (o.id == t.id || !samePayment(o, t)) continue;
    if (best == null ||
        o.date.difference(t.date).abs() < best.date.difference(t.date).abs()) {
      best = o;
    }
  }
  return best;
}
