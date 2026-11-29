import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/features/settings/settings_screen.dart';

import '../../helpers.dart';

void main() {
  testWidgets('Settings opens Export; ranges show live counts', (tester) async {
    tester.view
      ..physicalSize = const Size(1170, 3000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final stores = await makeStores(
      transactions: [
        Transaction(
          id: 'a',
          amountPaise: 25000,
          payee: 'Swiggy',
          category: Category.food,
          date: testNow.subtract(const Duration(hours: 2)),
        ),
        Transaction(
          id: 'b',
          amountPaise: 100000,
          payee: 'Rent',
          category: Category.bills,
          date: testNow.subtract(const Duration(days: 20)),
        ),
      ],
    );
    await tester.pumpWidget(wrapApp(stores, const SettingsScreen()));

    await tester.tap(find.text('Export to Excel or PDF'));
    await tester.pumpAndSettle();

    expect(find.text('Last 24 hours'), findsOneWidget);
    expect(find.text('1 payment · ₹250'), findsNWidgets(2)); // 24 h, 7 days
    expect(find.text('2 payments · ₹1,250'), findsNWidgets(3));
    expect(find.text('Export Excel & share'), findsOneWidget);
    expect(find.text('nazar-report-1m-2026-11-20.xlsx'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp('^PDF')));
    await tester.pumpAndSettle();
    expect(find.text('Export PDF & share'), findsOneWidget);
    expect(find.text('nazar-report-1m-2026-11-20.pdf'), findsOneWidget);

    await tester.tap(find.text('Last 24 hours'));
    await tester.pumpAndSettle();
    expect(find.text('nazar-report-24h-2026-11-20.pdf'), findsOneWidget);
  });
}
