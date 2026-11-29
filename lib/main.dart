import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import 'app.dart';
import 'data/repositories/sample_data.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/settings_store.dart';
import 'data/transaction_store.dart';

/// Entry point. Loads transactions and settings, then runs [NazarApp].
///
/// Debug builds start with fake sample transactions so screens are not empty.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = InMemoryTransactionRepository(
    kDebugMode ? buildSampleTransactions(DateTime.now()) : const [],
  );
  final store = TransactionStore(repository: repository);
  final (settings, _) = await (SettingsStore.load(), store.load()).wait;

  runApp(NazarApp(store: store, settings: settings));
}
