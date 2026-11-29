import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/features/insights/report_period.dart';

void main() {
  final now = DateTime(2026, 11, 20, 15); // Friday

  test('week starts on Monday', () {
    expect(ReportPeriod.week.rangeAround(now), (
      DateTime(2026, 11, 16),
      DateTime(2026, 11, 23),
    ));
  });

  test('month and year', () {
    expect(ReportPeriod.month.rangeAround(now), (
      DateTime(2026, 11),
      DateTime(2026, 12),
    ));
    expect(ReportPeriod.year.rangeAround(now), (
      DateTime(2026),
      DateTime(2027),
    ));
  });

  test('December rolls into next year', () {
    expect(
      ReportPeriod.month.rangeAround(DateTime(2026, 12, 5)).$2,
      DateTime(2027),
    );
  });

  test('previous period', () {
    expect(ReportPeriod.month.previousRangeAround(now), (
      DateTime(2026, 10),
      DateTime(2026, 11),
    ));
    expect(
      ReportPeriod.week.previousRangeAround(now).$1,
      DateTime(2026, 11, 9),
    );
    expect(ReportPeriod.year.previousLabel, 'last year');
  });
}
