import '../../data/categorize.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../sms/payment_match.dart' show isOwnTransferText;
import '../sms/sms_importer.dart' show fnv1aHex;
import '../sms/sms_parser.dart';
import 'payment_apps.dart';

/// One notification from a payment app, as the Android listener queued it.
class PaymentNotification {
  /// Creates a notification.
  const PaymentNotification({
    this.queueId = '',
    required this.packageName,
    required this.key,
    required this.title,
    required this.text,
    required this.posted,
  });

  /// Its id in the Android listener's queue, used to remove it once saved.
  final String queueId;

  /// Android package of the app that posted it.
  final String packageName;

  /// Android's key for the notification (same when the app updates it).
  final String key;

  /// Title line.
  final String title;

  /// Body text (the expanded text when there is one).
  final String text;

  /// When the app says it happened.
  final DateTime posted;

  /// Title and text as one line, without repeating the title.
  String get fullText {
    final t = title.trim();
    final b = text.trim();
    if (t.isEmpty || b.toLowerCase().contains(t.toLowerCase())) return b;
    if (b.isEmpty) return t;
    return '${t.replaceFirst(RegExp(r'[.!:]+$'), '')}. $b';
  }

  /// Stable id: the same notification shown again (or re-read when access
  /// is granted) never adds a second payment, while two payments with the
  /// same text ("Paid ₹20 to Raju" twice) stay two.
  String get stableId =>
      'ntf-${fnv1aHex('$packageName|$key|${posted.millisecondsSinceEpoch}|$title|$text')}';
}

/// Turns payment-app notifications ("Paid ₹40 to Raju Tea Stall", "Rahul
/// paid you ₹500") into payments, on the device, with rules. Amounts,
/// payee clean-up and categories reuse the bank SMS pipeline
/// ([SmsParser], [Categorizer]).
///
/// Ignores apps outside [paymentApps], requests and collect requests,
/// failed or pending payments, reminders and bills due, offers, cashback
/// and scratch cards, wallet or UPI Lite top-ups, shopping order updates
/// (the bank's SMS covers those) and credit-card bill receipts.
abstract final class NotificationParser {
  /// Parses [n]; null when it isn't a completed payment.
  static ParsedSms? parse(PaymentNotification n) {
    final app = paymentApps[n.packageName];
    if (app == null) return null;
    final text = n.fullText.replaceAll(RegExp(r'\s+'), ' ').trim();
    final lower = text.toLowerCase();
    if (_rejects.any((r) => r.hasMatch(lower))) return null;
    if (SmsParser.isCardBillPayment(lower)) return null;
    final amount = SmsParser.amountIn(text);
    if (amount == null || amount <= 0) return null;
    if (isOwnTransferText(lower)) {
      final direction = _credit.hasMatch(lower)
          ? Direction.credit
          : Direction.debit;
      return ParsedSms(
        amountPaise: amount,
        direction: direction,
        payee: 'Self transfer',
        date: n.posted,
        channel: PaymentChannel.upi,
        category: Category.transfer,
        confident: true,
        account: SmsParser.accountIn(text),
        reference: _reference(text),
        bank: app.bank ?? SmsParser.bankName('', text),
        ownTransfer: true,
      );
    }
    final direction = _direction(lower);
    if (direction == null) return null;

    final found = _payee(text, direction) ?? _titleAsName(n.title, app);
    final payee =
        found ??
        (direction == Direction.debit ? 'UPI payment' : 'UPI received');
    return ParsedSms(
      amountPaise: amount,
      direction: direction,
      payee: payee,
      date: n.posted,
      channel: PaymentChannel.upi,
      category: const Categorizer().categorize(
        found ?? '',
        direction: direction,
        text: text,
      ),
      confident: found != null,
      account: SmsParser.accountIn(text),
      reference: _reference(text),
      bank: app.bank ?? SmsParser.bankName('', text),
    );
  }

  static final _rejects = [
    RegExp(r'\botp\b|verification code|\bpin\b'),
    RegExp(
      r'\b(failed|declined|unsuccessful|could not|couldn.t|pending|processing'
      r'|in progress|on hold|cancell?ed)\b',
    ),
    RegExp(r'will be|\bis due\b|\bdue (on|by|today|tomorrow)\b|\breminder\b'),
    RegExp(r'\bpay (now|before|by)\b|\bexpir|\bstatement\b|bill generated'),
    RegExp(r'\brequest(s|ed|ing)?\b|\bcollect\b'),
    RegExp(
      r'\bcashback\b|\breward|\bscratch|\boffer|% off|\bwin\b|\bwon\b'
      r'|\bcoupon|\bvoucher|\bup ?to\b|\bearn\b|\bget (₹|rs|inr)',
    ),
    RegExp(
      r'added to (your )?([\w.]+ )?wallet|\bupi lite\b.{0,30}\b(added|top|load)'
      r'|\btop[- ]?up\b|\bloaded\b',
    ),
    RegExp(r'\bmandate\b|auto ?pay (set|created|registered|activated)'),
    RegExp(r'\border\b|\bshipped\b|\bdelivered\b|\barriving\b'),
  ];

  static final _credit = RegExp(
    r'\b(paid|sent) you\b|\byou(.ve| have)? received\b'
    r'|\breceived (₹|rs|inr)|(₹|rs\.?|inr) ?[\d,.]+ (has been |was )?'
    r'(received|credited)|\breceived .{0,40}\bfrom\b'
    r'|\bcredited (to|in|into) your\b|\brefund(ed)?\b',
  );
  static final _debit = RegExp(
    r'\b(paid|sent|debited|transferred|spent)\b'
    r'|\bpayment (of|to|successful|done|complete)',
  );

  static Direction? _direction(String lower) {
    if (_credit.hasMatch(lower)) return Direction.credit;
    if (_debit.hasMatch(lower)) return Direction.debit;
    if (RegExp(r'\breceived\b').hasMatch(lower)) return Direction.credit;
    return null;
  }

  static const _stop =
      r'(?=\s+(?:on|via|ref|upi|using|from|with|for|is|was|has|successful'
      r'|successfully|completed|done|txn|transaction|in|avl|bal)\b'
      r'|\s*[;(!|·•]|\.\s|\.$|,|\s-\s|$)';

  static final _debitPayees = [
    RegExp(r'\bto\s+(?:vpa\s+)?(.+?)' + _stop, caseSensitive: false),
    RegExp(r'\bat\s+(.+?)' + _stop, caseSensitive: false),
  ];

  static final _creditPayees = [
    RegExp(
      r'\bfrom\s+(?:vpa\s+)?(?!your\b|a/?c\b)(.+?)' + _stop,
      caseSensitive: false,
    ),
    RegExp(r'^(.+?)\s+(?:has\s+)?(?:paid|sent)\s+you\b', caseSensitive: false),
  ];

  /// Who paid or was paid, from a saved notification's [text]; null when
  /// it names no one. Used to fix payments saved with a fallback name.
  static String? payeeIn(String text, Direction direction) =>
      _payee(text.replaceAll(RegExp(r'\s+'), ' ').trim(), direction);

  static String? _payee(String text, Direction direction) {
    final patterns = direction == Direction.debit
        ? _debitPayees
        : _creditPayees;
    // The whole text first, then each sentence alone: "You've received a
    // payment. Neha Verma has paid you ₹750" has the name only in the
    // second sentence.
    final sentences = text.split(RegExp(r'(?<=[.!:])\s+'));
    for (final part in [text, if (sentences.length > 1) ...sentences]) {
      for (final p in patterns) {
        for (final m in p.allMatches(part)) {
          final cleaned = SmsParser.cleanPayee(m.group(1)!);
          if (cleaned != null && !_noise.hasMatch(cleaned)) return cleaned;
        }
      }
    }
    return null;
  }

  /// Words that mean the "name" is really part of the message.
  static final _noise = RegExp(
    r'\b(payment|money|transaction|txn|paid|sent|received|success(ful)?'
    r'|debit(ed)?|credit(ed)?|alert|upi|bank|wallet|account)\b|[₹\d]',
    caseSensitive: false,
  );

  /// Some apps put the person in the title and "Paid you ₹500" in the text.
  static String? _titleAsName(String title, PaymentApp app) {
    final t = title.trim();
    if (t.isEmpty || _noise.hasMatch(t)) return null;
    if (t.toLowerCase().contains(app.name.toLowerCase())) return null;
    return SmsParser.cleanPayee(t);
  }

  static final _ref = RegExp(
    r'\b(?:upi\s*)?(?:ref(?:erence)?|rrn|utr)(?:\s*(?:no|number|id))?\.?'
    r'[\s:#-]*(\d{12})\b',
    caseSensitive: false,
  );

  /// The 12-digit UPI reference, the same one the bank SMS carries.
  static String? _reference(String text) => _ref.firstMatch(text)?.group(1);
}
