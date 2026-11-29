import 'package:flutter/widgets.dart';

import 'transaction_store.dart';

/// Makes the [TransactionStore] available to every widget below it and
/// rebuilds dependents whenever the store notifies.
class AppScope extends InheritedNotifier<TransactionStore> {
  /// Wraps [child] with access to [store].
  const AppScope({
    super.key,
    required TransactionStore store,
    required super.child,
  }) : super(notifier: store);

  /// Returns the nearest store and subscribes [context] to its changes.
  ///
  /// Throws if there is no [AppScope] above [context].
  static TransactionStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget.');
    return scope!.notifier!;
  }

  /// Returns the nearest store without subscribing to changes. Use in
  /// callbacks (button presses) rather than in `build`.
  static TransactionStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget.');
    return scope!.notifier!;
  }
}
