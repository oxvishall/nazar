import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/features/export/export_report.dart';

void main() {
  final now = DateTime(2026, 11, 29, 14, 30);

  Transaction tx(
    String id,
    int paise,
    DateTime date, {
    Category category = Category.food,
    Direction direction = Direction.debit,
  }) => Transaction(
    id: id,
    amountPaise: paise,
    payee: 'P$id',
    category: category,
    date: date,
    direction: direction,
  );

  group('ExportRange.startFrom', () {
    test('short ranges subtract time', () {
      expect(ExportRange.day.startFrom(now), DateTime(2026, 11, 28, 14, 30));
      expect(ExportRange.week.startFrom(now), DateTime(2026, 11, 22, 14, 30));
    });

    test('this month and last month are calendar months', () {
      expect(ExportRange.month.startFrom(now), DateTime(2026, 11));
      expect(ExportRange.month.endFrom(now), now);
      expect(ExportRange.lastMonth.startFrom(now), DateTime(2026, 10));
      expect(
        ExportRange.lastMonth.endFrom(now),
        DateTime(2026, 11).subtract(const Duration(microseconds: 1)),
      );
      expect(
        ExportRange.lastMonth.startFrom(DateTime(2026, 1, 5)),
        DateTime(2025, 12),
      );
    });

    test('long ranges keep day and time, clamping short months', () {
      expect(
        ExportRange.sixMonths.startFrom(now),
        DateTime(2026, 5, 29, 14, 30),
      );
      expect(ExportRange.year.startFrom(now), DateTime(2025, 11, 29, 14, 30));
      expect(
        ExportRange.sixMonths.startFrom(DateTime(2026, 8, 31)),
        DateTime(2026, 2, 28),
      );
    });
  });

  test('report filters, sorts oldest first and totals', () {
    final report = ExportReport.build(
      all: [
        tx('a', 25000, DateTime(2026, 11, 29, 9)),
        tx('b', 10000, DateTime(2026, 11, 25), category: Category.travel),
        tx('c', 5000, DateTime(2026, 11, 26), direction: Direction.credit),
        tx('d', 99900, DateTime(2026, 11, 1)), // outside 7 days
        tx('e', 15000, DateTime(2026, 11, 29, 8)),
      ],
      range: ExportRange.week,
      now: now,
    );

    expect(report.transactions.map((t) => t.id), ['b', 'c', 'e', 'a']);
    expect(report.spentPaise, 50000);
    expect(report.receivedPaise, 5000);
    expect(report.paymentCount, 3);
    expect(report.categories.first.category, Category.food);
    expect(report.categories.first.count, 2);
    expect(report.categories.first.share, closeTo(0.8, 0.001));
    expect(report.periods.map((p) => p.start.day), [25, 29]);
    expect(report.periods.last.paise, 40000);
    expect(report.fileStem, 'nazar-report-7d-2026-11-29');
  });

  test('long ranges group by month', () {
    final report = ExportReport.build(
      all: [
        tx('a', 100, DateTime(2026, 7, 3)),
        tx('b', 200, DateTime(2026, 7, 20)),
        tx('c', 300, DateTime(2026, 11, 2)),
      ],
      range: ExportRange.sixMonths,
      now: now,
    );
    expect(report.periods.map((p) => (p.start, p.paise)), [
      (DateTime(2026, 7), 300),
      (DateTime(2026, 11), 300),
    ]);
  });

  test('This month matches Home: calendar month, excluded left out', () {
    final all = [
      tx('a', 25000, DateTime(2026, 11, 1, 0, 5)),
      tx('b', 10000, DateTime(2026, 10, 30)), // last month, within 30 days
      tx('c', 300000, DateTime(2026, 11, 2), direction: Direction.credit),
      tx('d', 50000, DateTime(2026, 11, 3)).copyWith(excluded: true),
    ];
    final report = ExportReport.build(
      all: all,
      range: ExportRange.month,
      now: now,
    );
    expect(report.transactions.map((t) => t.id), ['a', 'c', 'd']);
    expect(report.spentPaise, 25000);
    expect(report.receivedPaise, 300000);
    expect(report.netPaise, 275000);
    expect(report.paymentCount, 1);
    expect(report.fileStem, 'nazar-report-2026-11');

    final last = ExportReport.build(
      all: all,
      range: ExportRange.lastMonth,
      now: now,
    );
    expect(last.transactions.map((t) => t.id), ['b']);
    expect(last.fileStem, 'nazar-report-2026-10');
  });
}
