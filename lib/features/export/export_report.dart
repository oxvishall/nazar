import '../../data/models/category.dart';
import '../../data/models/transaction.dart';

/// How far back an export reaches. Everything is computed on the device from
/// the payments stored there.
enum ExportRange {
  /// The last 24 hours up to now.
  day('Last 24 hours', '24h'),

  /// The last 7 days up to now.
  week('Last 7 days', '7d'),

  /// This calendar month: the 1st at midnight up to now. Matches the
  /// "Spent in November" number on Home.
  month('This month', 'month'),

  /// The whole previous calendar month.
  lastMonth('Last month', 'last-month'),

  /// The last 6 months up to now.
  sixMonths('Last 6 months', '6m'),

  /// The last year up to now.
  year('Last year', '1y');

  const ExportRange(this.label, this.short);

  /// Name shown in the app.
  final String label;

  /// Short tag used in file names, e.g. "1m".
  final String short;

  /// Start of the range, as seen at [now] (inclusive).
  DateTime startFrom(DateTime now) => switch (this) {
    ExportRange.day => now.subtract(const Duration(hours: 24)),
    ExportRange.week => now.subtract(const Duration(days: 7)),
    ExportRange.month => DateTime(now.year, now.month),
    ExportRange.lastMonth => DateTime(now.year, now.month - 1),
    ExportRange.sixMonths => _monthsBack(now, 6),
    ExportRange.year => _monthsBack(now, 12),
  };

  /// End of the range, as seen at [now] (inclusive): now, or the last
  /// moment of last month.
  DateTime endFrom(DateTime now) => this == ExportRange.lastMonth
      ? DateTime(now.year, now.month).subtract(const Duration(microseconds: 1))
      : now;

  /// True for ranges that are exactly one calendar month.
  bool get isCalendarMonth => this == month || this == lastMonth;

  /// Whether the daily breakdown should be grouped by month instead (long
  /// ranges would otherwise give hundreds of rows).
  bool get groupsByMonth => this == sixMonths || this == year;

  /// Same day-of-month and time [months] earlier, clamped to the last day of
  /// shorter months (31 Mar → 28/29 Feb).
  static DateTime _monthsBack(DateTime now, int months) {
    final target = DateTime(now.year, now.month - months);
    final lastDay = DateTime(target.year, target.month + 1, 0).day;
    final day = now.day > lastDay ? lastDay : now.day;
    return DateTime(
      target.year,
      target.month,
      day,
      now.hour,
      now.minute,
      now.second,
    );
  }
}

/// Spending in one category within a report.
class CategoryLine {
  /// Creates a line.
  const CategoryLine(this.category, this.count, this.paise, this.share);

  /// The category.
  final Category category;

  /// Number of payments (debits).
  final int count;

  /// Amount spent, in paise.
  final int paise;

  /// Fraction of total spending, 0..1.
  final double share;
}

/// Spending in one period bucket (a day, or a month for long ranges).
class PeriodLine {
  /// Creates a line.
  const PeriodLine(this.start, this.count, this.paise);

  /// First moment of the bucket (midnight, or the 1st of the month).
  final DateTime start;

  /// Number of payments (debits).
  final int count;

  /// Amount spent, in paise.
  final int paise;
}

/// Everything an Excel or PDF export needs, computed once from the
/// payments on the device.
class ExportReport {
  ExportReport._({
    required this.range,
    required this.from,
    required this.to,
    required this.generatedAt,
    required this.transactions,
    required this.categories,
    required this.periods,
  });

  /// Builds a report for [range] ending at [now] from [all] transactions.
  ///
  /// [transactions] come out oldest first, which is how people read a
  /// statement.
  factory ExportReport.build({
    required List<Transaction> all,
    required ExportRange range,
    required DateTime now,
  }) {
    final from = range.startFrom(now);
    final to = range.endFrom(now);
    final items =
        all.where((t) => !t.date.isBefore(from) && !t.date.isAfter(to)).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    // Same rule as Home and Insights: excluded payments are listed but not
    // counted.
    final debits = items.where((t) => t.countsAsSpend);
    final spent = debits.fold(0, (sum, t) => sum + t.amountPaise);

    final byCat = <Category, (int, int)>{};
    for (final t in debits) {
      final (c, p) = byCat[t.category] ?? (0, 0);
      byCat[t.category] = (c + 1, p + t.amountPaise);
    }
    final categories = [
      for (final e in byCat.entries)
        CategoryLine(
          e.key,
          e.value.$1,
          e.value.$2,
          spent == 0 ? 0 : e.value.$2 / spent,
        ),
    ]..sort((a, b) => b.paise.compareTo(a.paise));

    DateTime bucket(DateTime d) => range.groupsByMonth
        ? DateTime(d.year, d.month)
        : DateTime(d.year, d.month, d.day);
    final byPeriod = <DateTime, (int, int)>{};
    for (final t in debits) {
      final k = bucket(t.date);
      final (c, p) = byPeriod[k] ?? (0, 0);
      byPeriod[k] = (c + 1, p + t.amountPaise);
    }
    final periods = [
      for (final e in byPeriod.entries)
        PeriodLine(e.key, e.value.$1, e.value.$2),
    ]..sort((a, b) => a.start.compareTo(b.start));

    return ExportReport._(
      range: range,
      from: from,
      to: to,
      generatedAt: now,
      transactions: List.unmodifiable(items),
      categories: List.unmodifiable(categories),
      periods: List.unmodifiable(periods),
    );
  }

  /// The range this report covers.
  final ExportRange range;

  /// Start of the period (inclusive).
  final DateTime from;

  /// End of the period (inclusive).
  final DateTime to;

  /// When the report was made.
  final DateTime generatedAt;

  /// Payments in the period, oldest first.
  final List<Transaction> transactions;

  /// Spending per category, largest first.
  final List<CategoryLine> categories;

  /// Spending per day (or per month for 6 months / 1 year), oldest first.
  final List<PeriodLine> periods;

  /// Money out (counted debits), in paise.
  int get spentPaise => categories.fold(0, (sum, c) => sum + c.paise);

  /// Money in (counted credits: salary, refunds, transfers in), in paise.
  int get receivedPaise => transactions
      .where((t) => t.countsAsIncome)
      .fold(0, (sum, t) => sum + t.amountPaise);

  /// Money in minus money out: negative when more went out.
  int get netPaise => receivedPaise - spentPaise;

  /// Number of counted debits.
  int get paymentCount => transactions.where((t) => t.countsAsSpend).length;

  /// Average spent per day over the range, in paise.
  int get averagePerDayPaise {
    final days = to.difference(from).inHours / 24;
    return days <= 0
        ? spentPaise
        : (spentPaise / days.clamp(1, double.infinity)).round();
  }

  /// True when there is nothing in the period.
  bool get isEmpty => transactions.isEmpty;

  /// Suggested file name without extension: "nazar-report-2026-11" for a
  /// calendar month, else e.g. "nazar-report-7d-2026-11-29".
  String get fileStem {
    String two(int v) => v.toString().padLeft(2, '0');
    if (range.isCalendarMonth) {
      return 'nazar-report-${from.year}-${two(from.month)}';
    }
    return 'nazar-report-${range.short}-'
        '${to.year}-${two(to.month)}-${two(to.day)}';
  }
}
