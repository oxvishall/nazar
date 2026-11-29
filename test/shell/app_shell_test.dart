import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/app.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';
import 'package:nazar/shell/glass_tab_bar.dart';

void main() {
  testWidgets('floating glass bar shows four tabs and switches', (
    tester,
  ) async {
    final store = TransactionStore(repository: InMemoryTransactionRepository());
    await store.load();
    await tester.pumpWidget(NazarApp(store: store));

    expect(find.byType(GlassTabBar), findsOneWidget);
    for (final label in ['Home', 'Activity', 'Insights', 'Settings']) {
      expect(find.bySemanticsLabel(label), findsWidgets);
    }

    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.gear_solid), findsOneWidget);
    expect(find.text('Monthly budget'), findsOneWidget);
  });
}
