import '../../data/month_cycle.dart';

/// Time window for the Insights report.
enum ReportPeriod {
  /// Monday of this week until now.
  week('Week'),

  /// The 1st of this month until now.
  month('Month'),

  /// 1 January this year until now.
  year('Year');

  const ReportPeriod(this.label);

  /// Label on the segmented control.
  final String label;

  /// Returns the `[from, to)` range of this period around [now]. `to` is the
  /// start of the next period, so the whole current period is covered.
  ///
  /// "Month" follows the user's [cycle] (calendar month, or from their
  /// salary day).
  (DateTime, DateTime) rangeAround(
    DateTime now, {
    MonthCycle cycle = const MonthCycle(),
  }) {
    switch (this) {
      case ReportPeriod.week:
        final monday = DateTime(
          now.year,
          now.month,
          now.day - (now.weekday - 1),
        );
        return (monday, DateTime(monday.year, monday.month, monday.day + 7));
      case ReportPeriod.month:
        return (cycle.startOf(now), cycle.endOf(now));
      case ReportPeriod.year:
        return (DateTime(now.year), DateTime(now.year + 1));
    }
  }

  /// The `[from, to)` range of the period just before the current one
  /// (last week, last month, last year).
  (DateTime, DateTime) previousRangeAround(
    DateTime now, {
    MonthCycle cycle = const MonthCycle(),
  }) {
    final (from, _) = rangeAround(now, cycle: cycle);
    return rangeAround(from.subtract(const Duration(days: 1)), cycle: cycle);
  }

  /// Name of the previous period, e.g. "last month".
  String get previousLabel => 'last $name';

  /// A date inside the period [offset] steps from the one containing [now]
  /// (−1 = previous week/month/year).
  DateTime shift(
    DateTime now,
    int offset, {
    MonthCycle cycle = const MonthCycle(),
  }) => switch (this) {
    ReportPeriod.week => DateTime(now.year, now.month, now.day + 7 * offset),
    ReportPeriod.month => cycle.shift(now, offset),
    ReportPeriod.year => DateTime(now.year + offset),
  };

  /// Title for the period containing [anchor], relative to [now]:
  /// "This month", "Last month", "September 2026", "17–23 Nov", "2025".
  String title(
    DateTime anchor,
    DateTime now, {
    MonthCycle cycle = const MonthCycle(),
  }) {
    final (from, to) = rangeAround(anchor, cycle: cycle);
    final (curFrom, _) = rangeAround(now, cycle: cycle);
    final (prevFrom, _) = previousRangeAround(now, cycle: cycle);
    final noun = this == ReportPeriod.month ? cycle.noun : name;
    if (from == curFrom) return 'This $noun';
    if (from == prevFrom) return 'Last $noun';
    if (this == ReportPeriod.month && !cycle.isCalendar) {
      return cycle.label(from);
    }
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', //
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    switch (this) {
      case ReportPeriod.week:
        final end = to.subtract(const Duration(days: 1));
        final m = months[end.month - 1].substring(0, 3);
        return from.month == end.month
            ? '${from.day}–${end.day} $m'
            : '${from.day} ${months[from.month - 1].substring(0, 3)} – ${end.day} $m';
      case ReportPeriod.month:
        return '${months[from.month - 1]} ${from.year}';
      case ReportPeriod.year:
        return '${from.year}';
    }
  }
}
