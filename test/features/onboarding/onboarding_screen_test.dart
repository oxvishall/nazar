import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/app.dart';
import 'package:nazar/shell/app_shell.dart';

import '../../helpers.dart';

void main() {
  Future<TestStores> pumpFresh(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final stores = await makeStores(
      prefs: {'onboarding_done': false, 'tour_done': true},
    );
    await tester.pumpWidget(
      NazarApp(
        store: stores.store,
        settings: stores.settings,
        sms: stores.sms,
        categories: stores.categories,
        showIntro: false,
      ),
    );
    await tester.pumpAndSettle();
    return stores;
  }

  testWidgets('first run walks through welcome, SMS, income and budget', (
    tester,
  ) async {
    final stores = await pumpFresh(tester);
    expect(find.text('Every rupee, noticed.'), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Your money stays on your phone'), findsOneWidget);
    await tester.tap(find.text('Turn on bank SMS'));
    await tester.pumpAndSettle();
    expect(stores.settings.smsEnabled, isTrue);

    expect(find.text('Skip for now'), findsOneWidget);
    await tester.enterText(find.byType(CupertinoTextField), '50000');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Budget suggested at 70% of income.
    expect(find.text('35000'), findsOneWidget);
    await tester.tap(find.text('80% of income'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start using Nazar'));
    await tester.pumpAndSettle();

    expect(stores.settings.onboardingDone, isTrue);
    expect(stores.settings.monthlyIncomePaise, 5000000);
    expect(stores.settings.monthlyBudgetPaise, 4000000);
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('Skip goes straight to the app', (tester) async {
    final stores = await pumpFresh(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(stores.settings.onboardingDone, isTrue);
    expect(stores.settings.hasIncome, isFalse);
    expect(find.byType(AppShell), findsOneWidget);
  });
}
