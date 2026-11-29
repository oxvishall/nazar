import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/features/categories/categories_screen.dart';

import '../helpers.dart';

void main() {
  tearDown(() => Category.setCustom(const []));

  testWidgets('add a category: description required, files old payments', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1170, 5000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final stores = await makeStores(
      transactions: [
        Transaction(
          id: 'a',
          amountPaise: 89900,
          payee: 'Supertails',
          category: Category.other,
          date: testNow,
          source: TransactionSource.sms,
          needsReview: true,
        ),
      ],
    );
    await tester.pumpWidget(wrapApp(stores, const CategoriesScreen()));
    expect(find.text('Investment'), findsOneWidget); // new built-ins listed

    await tester.tap(find.text('New category'));
    await tester.pumpAndSettle();

    final fields = find.byType(CupertinoTextField);
    await tester.enterText(fields.at(0), 'Pets');
    await tester.pump();
    // Name alone is not enough: the description is required.
    final add = find.widgetWithText(CupertinoButton, 'Add category');
    expect(tester.widget<CupertinoButton>(add).onPressed, isNull);

    await tester.enterText(fields.at(1), 'Supertails, vet, dog food');
    await tester.pump();
    await tester.tap(add);
    await tester.pumpAndSettle();

    expect(Category.custom.single.label, 'Pets');
    expect(stores.store.byId('a')!.category.label, 'Pets');
    expect(find.text('Pets saved · 1 payment moved in'), findsOneWidget);
    expect(find.text('Pets'), findsOneWidget);
  });
}
