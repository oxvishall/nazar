import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/features/home/home_screen.dart';
import 'package:nazar/features/home/widgets/month_summary_card.dart';

import '../helpers.dart';

void main() {
  testWidgets('shows month total, budget status and review chip', (
    tester,
  ) async {
    final stores = await makeStores(
      transactions: [
        Transaction(
          id: 'a',
          amountPaise: 25000,
          payee: 'Swiggy',
          category: Category.food,
          date: testNow,
        ),
        Transaction(
          id: 'b',
          amountPaise: 149900,
          payee: 'AMZN Mktp',
          category: Category.other,
          date: testNow,
          needsReview: true,
        ),
      ],
      prefs: {'monthly_budget_paise': 1000000},
    );

    await tester.pumpWidget(wrapApp(stores, const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Good afternoon'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('Spent in November'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MonthSummaryCard),
        matching: find.text('₹1,749'),
      ),
      findsOneWidget,
    );
    expect(find.text('₹8,251 left of ₹10,000'), findsOneWidget);
    expect(find.text('1 needs review'), findsOneWidget);
    expect(find.text('Swiggy'), findsOneWidget);
  });

  testWidgets('review chip opens the review flow and fixes a category', (
    tester,
  ) async {
    final stores = await makeStores(
      transactions: [
        Transaction(
          id: 'b',
          amountPaise: 149900,
          payee: 'AMZN Mktp',
          category: Category.other,
          date: testNow,
          needsReview: true,
        ),
      ],
    );
    await tester.pumpWidget(wrapApp(stores, const HomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1 needs review'));
    await tester.pumpAndSettle();
    expect(find.text('What was this?'), findsOneWidget);

    await tester.tap(find.text('Shopping'));
    await tester.pump(const Duration(milliseconds: 300)); // selection beat
    await tester.pumpAndSettle();
    expect(stores.store.byId('b')!.category, Category.shopping);
    expect(find.text('All caught up'), findsOneWidget);
  });

  testWidgets('tapping the highlighted guess confirms it in one tap', (
    tester,
  ) async {
    final stores = await makeStores(
      transactions: [
        Transaction(
          id: 'b',
          amountPaise: 149900,
          payee: 'AMZN Mktp',
          category: Category.shopping,
          date: testNow,
          needsReview: true,
        ),
      ],
    );
    await tester.pumpWidget(wrapApp(stores, const HomeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 needs review'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Looks right'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Shopping, suggested'));
    await tester.pump(const Duration(milliseconds: 300)); // selection beat
    await tester.pumpAndSettle();
    expect(stores.store.byId('b')!.needsReview, isFalse);
    expect(stores.store.byId('b')!.category, Category.shopping);
    expect(find.text('All caught up'), findsOneWidget);
  });
}
