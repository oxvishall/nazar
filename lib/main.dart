import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/db/database.dart';
import 'data/repositories/drift_transaction_repository.dart';
import 'data/repositories/sample_data.dart';
import 'data/settings_store.dart';
import 'data/transaction_store.dart';
import 'features/sms/sms_source.dart';
import 'features/sms/sms_sync.dart';

/// Entry point. Opens the on-device database, loads payments and settings,
/// then runs [NazarApp].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = DriftTransactionRepository(NazarDatabase());
  if (kDebugMode) await _seedSampleDataOnce(repository);

  final store = TransactionStore(repository: repository);
  final (settings, _) = await (SettingsStore.load(), store.load()).wait;

  final sms = SmsSync(
    store: store,
    settings: settings,
    source: PlatformSmsSource(),
  );
  // Catches up on bank SMS in the background if the user turned it on.
  unawaited(sms.start());

  runApp(NazarApp(store: store, settings: settings, sms: sms));
}

/// Debug builds only: fills an empty database with fake sample payments the
/// first time, so screens aren't blank during development. Never runs again
/// after that (even if you delete everything), and never in release builds.
Future<void> _seedSampleDataOnce(DriftTransactionRepository repository) async {
  const key = 'debug_sample_seeded';
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(key) ?? false) return;
  if (await repository.isEmpty()) {
    for (final t in buildSampleTransactions(DateTime.now())) {
      await repository.save(t);
    }
  }
  await prefs.setBool(key, true);
}
