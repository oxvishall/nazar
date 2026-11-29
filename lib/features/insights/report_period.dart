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
  (DateTime, DateTime) rangeAround(DateTime now) {
    switch (this) {
      case ReportPeriod.week:
        final monday = DateTime(
          now.year,
          now.month,
          now.day - (now.weekday - 1),
        );
        return (monday, DateTime(monday.year, monday.month, monday.day + 7));
      case ReportPeriod.month:
        return (
          DateTime(now.year, now.month),
          DateTime(now.year, now.month + 1),
        );
      case ReportPeriod.year:
        return (DateTime(now.year), DateTime(now.year + 1));
    }
  }
}
