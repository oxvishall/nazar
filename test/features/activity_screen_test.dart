import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/app_scope.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';
import 'package:nazar/features/activity/activity_screen.dart';

void main() {
  final now = DateTime(2026, 11, 20, 12);

  Future<TransactionStore> pump(WidgetTester tester) async {
    final store = TransactionStore(
      repository: InMemoryTransactionRepository([
        Transaction(
          id: 'a',
          amountPaise: 25000,
          payee: 'Swiggy',
          category: Category.food,
          date: now,
        ),
        Transaction(
          id: 'b',
          amountPaise: 18900,
          payee: 'Uber',
          category: Category.travel,
          date: now.subtract(const Duration(days: 1)),
        ),
      ]),
      clock: () => now,
    );
    await store.load();
    await tester.pumpWidget(
      AppScope(
        store: store,
        child: const CupertinoApp(home: ActivityScreen()),
      ),
    );
    return store;
  }

  testWidgets('groups by day with day totals', (tester) async {
    await pump(tester);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Swiggy'), findsOneWidget);
    expect(find.text('Uber'), findsOneWidget);
  });

  testWidgets('search narrows the list', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(CupertinoSearchTextField), 'ub');
    await tester.pump();
    expect(find.text('Swiggy'), findsNothing);
    expect(find.text('Uber'), findsOneWidget);
  });

  testWidgets('swipe right and confirm deletes', (tester) async {
    final store = await pump(tester);
    await tester.drag(find.text('Swiggy'), const Offset(500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.byId('a'), isNull);
    expect(find.text('Swiggy'), findsNothing);
  });

  testWidgets('tapping a row opens the detail screen', (tester) async {
    final store = await pump(tester);
    await tester.tap(find.text('Uber'));
    await tester.pumpAndSettle();
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('₹189.00'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
    expect(store.byId('b'), isNotNull);
  });
}
