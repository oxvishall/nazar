/// The user's money month: from their salary day to the day before the
/// next one. With start day 1 it is the calendar month.
///
/// Home's total, budget and income, the nudges, Insights' "Month" and
/// Export's "This month" / "Last month" all use it, so they always agree.
class MonthCycle {
  /// Creates a cycle starting on [startDay] (1–28; 29–31 don't exist in
  /// every month).
  const MonthCycle([this.startDay = 1])
    : assert(startDay >= 1 && startDay <= 28, 'startDay must be 1–28');

  /// Day of the month the cycle starts on.
  final int startDay;

  /// True for plain calendar months.
  bool get isCalendar => startDay == 1;

  /// "month" or "cycle", for copy like "This month" / "This cycle".
  String get noun => isCalendar ? 'month' : 'cycle';

  /// First moment of the cycle containing [d].
  DateTime startOf(DateTime d) {
    final s = DateTime(d.year, d.month, startDay);
    return d.isBefore(s) ? DateTime(d.year, d.month - 1, startDay) : s;
  }

  /// First moment of the cycle after the one containing [d] (exclusive end).
  DateTime endOf(DateTime d) {
    final s = startOf(d);
    return DateTime(s.year, s.month + 1, startDay);
  }

  /// Start of the cycle [offset] cycles away from the one containing [d].
  DateTime shift(DateTime d, int offset) {
    final s = startOf(d);
    return DateTime(s.year, s.month + offset, startDay);
  }

  /// Number of days in the cycle containing [d].
  int lengthOf(DateTime d) => endOf(d).difference(startOf(d)).inHours ~/ 24;

  /// Which day of its cycle [d] is (1 on the start day).
  int dayOf(DateTime d) {
    final s = startOf(d);
    return DateTime(d.year, d.month, d.day).difference(s).inHours ~/ 24 + 1;
  }

  /// "November" for calendar months, else "25 Oct – 24 Nov".
  String label(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    const long = [
      'January', 'February', 'March', 'April', 'May', 'June', //
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final s = startOf(d);
    if (isCalendar) return long[s.month - 1];
    final e = endOf(d).subtract(const Duration(days: 1));
    return '${s.day} ${m[s.month - 1]} – ${e.day} ${m[e.month - 1]}';
  }
}

/// "1st", "2nd", "23rd", "28th".
String ordinal(int n) {
  if (n >= 11 && n <= 13) return '${n}th';
  return switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  };
}
