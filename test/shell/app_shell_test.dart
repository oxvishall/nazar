import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/app.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';

void main() {
  testWidgets('shows the four tabs and switches between them', (tester) async {
    final store = TransactionStore(repository: InMemoryTransactionRepository());
    await store.load();
    await tester.pumpWidget(NazarApp(store: store));

    for (final label in ['Home', 'Activity', 'Insights', 'Settings']) {
      expect(find.text(label), findsWidgets);
    }

    await tester.tap(find.byIcon(CupertinoIcons.gear_solid));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNWidgets(2)); // tab label + title
  });
}
