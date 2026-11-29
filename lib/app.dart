import 'package:flutter/cupertino.dart';

import 'core/theme/theme.dart';
import 'data/app_scope.dart';
import 'data/settings_store.dart';
import 'data/transaction_store.dart';
import 'shell/app_shell.dart';
import 'widgets/theme_reveal.dart';

/// Root widget: provides the stores and the Nazar theme, then shows the tab
/// shell.
///
/// The theme follows [SettingsStore.themeMode] (system, light or dark);
/// changes made through [ThemeReveal] animate with a circular reveal.
class NazarApp extends StatelessWidget {
  /// Creates the app around already-loaded stores.
  const NazarApp({super.key, required this.store, required this.settings});

  /// Transactions every screen reads from.
  final TransactionStore store;

  /// User preferences (theme, budget).
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      settings: settings,
      child: AppScope(
        store: store,
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => CupertinoApp(
            title: 'Nazar',
            debugShowCheckedModeBanner: false,
            theme: buildNazarTheme(brightness: settings.themeMode.brightness),
            builder: (context, child) => ThemeReveal(child: child!),
            home: const AppShell(),
          ),
        ),
      ),
    );
  }
}
