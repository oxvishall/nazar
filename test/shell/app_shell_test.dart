import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/app.dart';
import 'package:nazar/shell/glass_tab_bar.dart';

import '../helpers.dart';

void main() {
  testWidgets('floating glass bar shows four tabs and switches', (
    tester,
  ) async {
    final stores = await makeStores();
    await tester.pumpWidget(
      NazarApp(store: stores.store, settings: stores.settings),
    );
    // The launch logo plays first, then reveals the app.
    expect(find.text('Every rupee, noticed.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Every rupee, noticed.'), findsNothing);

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
