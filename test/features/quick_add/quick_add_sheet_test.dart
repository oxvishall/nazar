import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/features/home/home_screen.dart';

import '../../helpers.dart';

void main() {
  testWidgets('+ opens Quick add and saving adds a payment', (tester) async {
    final stores = await makeStores();
    final store = stores.store;
    await tester.pumpWidget(wrapApp(stores, const HomeScreen()));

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
