import '../../data/models/transaction.dart';
import '../notifications/payment_apps.dart';
import 'usage_source.dart';

/// One stretch of time a payment app was open.
class AppSession {
  /// Creates a session.
  const AppSession({
    required this.packageName,
    required this.start,
    required this.end,
  });

  /// Android package of the payment app.
  final String packageName;

  /// When it came to the front.
  final DateTime start;

  /// When it went away.
  final DateTime end;

  /// "Google Pay".
  String get appName => paymentApps[packageName]?.name ?? 'a payment app';

  /// Stable id, for remembering that the user said "No".
  String get id => '$packageName|${start.millisecondsSinceEpoch}';

  @override
  bool operator ==(Object other) =>
      other is AppSession &&
      other.packageName == packageName &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(packageName, start, end);
}

/// Screens inside one app come and go (scan → pay → PIN), and people pop
/// back to check a payment went through; gaps up to this long are one
/// session.
const sessionJoinGap = Duration(minutes: 3);

/// Turns start/end [events] (oldest first) into sessions, oldest first.
/// An end without a start (opened before the events begin) or a start
/// without an end is left out.
List<AppSession> buildSessions(List<UsageEvent> events) {
  final open = <String, DateTime>{};
  final sessions = <AppSession>[];
  for (final e in [...events]..sort((a, b) => a.time.compareTo(b.time))) {
    if (e.start) {
      open.putIfAbsent(e.packageName, () => e.time);
      continue;
    }
    final start = open.remove(e.packageName);
    if (start == null) continue;
    final i = sessions.lastIndexWhere((s) => s.packageName == e.packageName);
    if (i >= 0 && start.difference(sessions[i].end) <= sessionJoinGap) {
      sessions[i] = AppSession(
        packageName: e.packageName,
        start: sessions[i].start,
        end: e.time,
      );
    } else {
      sessions.add(
        AppSession(packageName: e.packageName, start: start, end: e.time),
      );
    }
  }
  return sessions..sort((a, b) => a.start.compareTo(b.start));
}

/// Shortest session that could be a payment (open, type, PIN).
const minPaymentSession = Duration(seconds: 5);

/// A payment logged from this long before a session to this long after it
/// (bank SMS can be slow) explains it.
const sessionMatchBefore = Duration(minutes: 2);

/// See [sessionMatchBefore].
const sessionMatchAfter = Duration(minutes: 10);

/// Payment app [sessions] in the last [lookback] before [now] with no
/// payment logged around them (in [all], either way, from any source):
/// probably money sent that left no SMS or alert. Newest first, without
/// [dismissed] ids.
///
/// Never adds anything: the card asks the user.
List<AppSession> findUnloggedSessions(
  List<AppSession> sessions,
  List<Transaction> all, {
  required DateTime now,
  Set<String> dismissed = const {},
  Duration lookback = const Duration(hours: 24),
}) {
  final cutoff = now.subtract(lookback);
  final found = [
    for (final s in sessions)
      if (!s.end.isBefore(cutoff) &&
          s.end.difference(s.start) >= minPaymentSession &&
          !dismissed.contains(s.id) &&
          !all.any(
            (t) =>
                !t.date.isBefore(s.start.subtract(sessionMatchBefore)) &&
                !t.date.isAfter(s.end.add(sessionMatchAfter)),
          ))
        s,
  ];
  return found..sort((a, b) => b.start.compareTo(a.start));
}
