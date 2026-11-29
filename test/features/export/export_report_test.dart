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

    test('month ranges keep day and time, clamping short months', () {
      expect(ExportRange.month.startFrom(now), DateTime(2026, 10, 29, 14, 30));
      expect(
        ExportRange.sixMonths.startFrom(now),
        DateTime(2026, 5, 29, 14, 30),
      );
      expect(ExportRange.year.startFrom(now), DateTime(2025, 11, 29, 14, 30));
      expect(
        ExportRange.month.startFrom(DateTime(2026, 3, 31)),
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
}
