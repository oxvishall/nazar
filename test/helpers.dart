import 'package:flutter/cupertino.dart';
import 'package:nazar/data/app_scope.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/settings_store.dart';
import 'package:nazar/data/transaction_store.dart';
import 'package:nazar/widgets/theme_reveal.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fixed "now" used across widget tests (Friday 20 Nov 2026, noon).
final testNow = DateTime(2026, 11, 20, 12);

/// Stores built for a widget test.
class TestStores {
  /// Creates the pair.
  TestStores(this.store, this.settings);

  /// Transactions.
  final TransactionStore store;

  /// Preferences (backed by in-memory SharedPreferences).
  final SettingsStore settings;
}

/// Builds loaded stores seeded with [transactions] and [prefs].
Future<TestStores> makeStores({
  List<Transaction> transactions = const [],
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = TransactionStore(
    repository: InMemoryTransactionRepository(transactions),
    clock: () => testNow,
  );
  await store.load();
  return TestStores(store, await SettingsStore.load());
}

/// Wraps [home] in a CupertinoApp with both scopes, like the real app.
Widget wrapApp(TestStores stores, Widget home) {
  return SettingsScope(
    settings: stores.settings,
    child: AppScope(
      store: stores.store,
      child: CupertinoApp(
        builder: (context, child) => ThemeReveal(child: child!),
        home: home,
      ),
    ),
  );
}
