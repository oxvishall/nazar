import 'package:flutter/cupertino.dart';

import 'core/theme/theme.dart';
import 'data/app_scope.dart';
import 'data/transaction_store.dart';
import 'shell/app_shell.dart';

/// Root widget: provides the [TransactionStore] and the Nazar theme, then
/// shows the tab shell.
class NazarApp extends StatelessWidget {
  /// Creates the app around an already-created [store].
  const NazarApp({super.key, required this.store});

  /// The store every screen reads from.
  final TransactionStore store;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: CupertinoApp(
        title: 'Nazar',
        debugShowCheckedModeBanner: false,
        theme: buildNazarTheme(),
        home: const AppShell(),
      ),
    );
  }
}
