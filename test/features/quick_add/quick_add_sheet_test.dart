import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/app_scope.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';
import 'package:nazar/features/home/home_screen.dart';

void main() {
  testWidgets('+ opens Quick add and saving adds a payment', (tester) async {
    final store = TransactionStore(
      repository: InMemoryTransactionRepository(),
      clock: () => DateTime(2026, 11, 20, 12),
    );
    await store.load();
    await tester.pumpWidget(
      AppScope(
        store: store,
        child: const CupertinoApp(home: HomeScreen()),
      ),
    );

    await tester.tap(find.byIcon(CupertinoIcons.add_circled_solid));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoTextField), '200 petrol');
    await tester.pump();
    expect(find.text('Petrol'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = store.transactions.single;
    expect(saved.amountPaise, 20000);
    expect(saved.category, Category.fuel);
    expect(find.text('Quick add'), findsNothing);
  });
}
