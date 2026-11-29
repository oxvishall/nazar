import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/app_scope.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';
import 'package:nazar/features/home/home_screen.dart';

void main() {
  testWidgets('shows month total, budget status and review chip', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 20, 12);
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
          amountPaise: 149900,
          payee: 'AMZN Mktp',
          category: Category.other,
          date: now,
          needsReview: true,
        ),
      ]),
      clock: () => now,
      monthlyBudgetPaise: 1000000,
    );
    await store.load();

    await tester.pumpWidget(
      AppScope(
        store: store,
        child: const CupertinoApp(home: HomeScreen()),
      ),
    );

    expect(find.text('Spent in November'), findsOneWidget);
    expect(find.text('₹1,749'), findsOneWidget);
    expect(find.text('₹8,251 left of ₹10,000'), findsOneWidget);
    expect(find.text('1 needs review'), findsOneWidget);
    expect(find.text('Swiggy'), findsOneWidget);
  });
}
