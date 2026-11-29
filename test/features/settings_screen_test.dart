import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/app_scope.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';
import 'package:nazar/features/settings/settings_screen.dart';

void main() {
  testWidgets('editing the monthly budget updates the store', (tester) async {
    final store = TransactionStore(
      repository: InMemoryTransactionRepository(),
      monthlyBudgetPaise: 3000000,
    );
    await store.load();
    await tester.pumpWidget(
      AppScope(
        store: store,
        child: const CupertinoApp(home: SettingsScreen()),
      ),
    );

    expect(find.text('₹30,000'), findsOneWidget);
    await tester.tap(find.text('Monthly budget'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoTextField), '25000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(store.monthlyBudgetPaise, 2500000);
    expect(find.text('₹25,000'), findsOneWidget);
  });
}
