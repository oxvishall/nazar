import 'package:flutter/foundation.dart' show ChangeNotifier;

import 'models/category.dart';
import 'models/transaction.dart';
import 'repositories/transaction_repository.dart';

/// The single source of truth the UI reads from and writes to.
///
/// Holds all transactions in memory (newest first), persists changes through
/// a [TransactionRepository], and exposes the derived numbers screens need.
/// Call [load] once at startup. Listeners are notified after every change.
class TransactionStore extends ChangeNotifier {
  /// Creates a store backed by [repository].
  ///
  /// [clock] defaults to `DateTime.now`; tests pass a fixed clock so
  /// "this month" is predictable.
  TransactionStore({
    required this._repository,
    DateTime Function()? clock,
    this._monthlyBudgetPaise = 3000000,
  }) : _clock = clock ?? DateTime.now;

  final TransactionRepository _repository;
  final DateTime Function() _clock;
  List<Transaction> _transactions = const [];
  int _monthlyBudgetPaise;
  bool _loaded = false;
  int _idCounter = 0;

  /// All transactions, newest first. Unmodifiable.
  List<Transaction> get transactions => _transactions;

  /// True once [load] has finished.
  bool get isLoaded => _loaded;

  /// The user's monthly spending budget, in paise.
  int get monthlyBudgetPaise => _monthlyBudgetPaise;

  /// The current time according to the store's clock.
  DateTime get now => _clock();

  /// Reads everything from the repository. Safe to call again to refresh.
  Future<void> load() async {
    _setTransactions(await _repository.loadAll());
    _loaded = true;
    notifyListeners();
  }

  // ---- Derived data --------------------------------------------------------

  /// Total spent (debits only) in the calendar month containing [month],
  /// defaulting to the current month.
  int spentInMonth([DateTime? month]) {
    final m = month ?? now;
    return _transactions
        .where(
          (t) => t.isDebit && t.date.year == m.year && t.date.month == m.month,
        )
        .fold(0, (sum, t) => sum + t.amountPaise);
  }

  /// Fraction of the monthly budget spent this month. Can exceed 1.0.
  double get budgetUsed =>
      _monthlyBudgetPaise == 0 ? 0 : spentInMonth() / _monthlyBudgetPaise;

  /// The [count] most recent transactions.
  List<Transaction> latest([int count = 5]) =>
      _transactions.take(count).toList(growable: false);

  /// Number of transactions the app wants the user to confirm.
  int get needsReviewCount => _transactions.where((t) => t.needsReview).length;

  /// Looks up a transaction by id, or null if it was deleted.
  Transaction? byId(String id) {
    for (final t in _transactions) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Transactions grouped by calendar day, newest day first. Each day's list
  /// keeps newest-first order. Optionally filtered by [query] (matches payee
  /// or note, case-insensitive) and [category].
  List<DayGroup> groupedByDay({String query = '', Category? category}) {
    final q = query.trim().toLowerCase();
    final groups = <DayGroup>[];
    for (final t in _transactions) {
      if (category != null && t.category != category) continue;
      if (q.isNotEmpty &&
          !t.payee.toLowerCase().contains(q) &&
          !(t.note?.toLowerCase().contains(q) ?? false)) {
        continue;
      }
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      if (groups.isEmpty || groups.last.day != day) {
        groups.add(DayGroup(day, []));
      }
      groups.last.transactions.add(t);
    }
    return groups;
  }

  /// Total spent per category between [from] (inclusive) and [to]
  /// (exclusive), largest first. Categories with no spending are omitted.
  List<CategoryTotal> totalsByCategory(DateTime from, DateTime to) {
    final totals = <Category, int>{};
    for (final t in _transactions) {
      if (!t.isDebit || t.date.isBefore(from) || !t.date.isBefore(to)) continue;
      totals.update(
        t.category,
        (v) => v + t.amountPaise,
        ifAbsent: () => t.amountPaise,
      );
    }
    final list = [for (final e in totals.entries) CategoryTotal(e.key, e.value)]
      ..sort((a, b) => b.amountPaise.compareTo(a.amountPaise));
    return list;
  }

  // ---- Mutations -----------------------------------------------------------

  /// Adds a manually entered debit and returns it.
  Future<Transaction> addManual({
    required int amountPaise,
    required String payee,
    required Category category,
    DateTime? date,
    String? note,
  }) async {
    final t = Transaction(
      id: 'm-${now.microsecondsSinceEpoch}-${_idCounter++}',
      amountPaise: amountPaise,
      payee: payee,
      category: category,
      date: date ?? now,
      note: note,
    );
    await _repository.save(t);
    _setTransactions([..._transactions, t]);
    notifyListeners();
    return t;
  }

  /// Saves an edited [transaction] (matched by id).
  Future<void> update(Transaction transaction) async {
    await _repository.save(transaction);
    _setTransactions([
      for (final t in _transactions) t.id == transaction.id ? transaction : t,
    ]);
    notifyListeners();
  }

  /// Changes a transaction's category and marks it as reviewed.
  Future<void> setCategory(String id, Category category) async {
    final t = byId(id);
    if (t == null) return;
    await update(t.copyWith(category: category, needsReview: false));
  }

  /// Deletes the transaction with [id].
  Future<void> delete(String id) async {
    await _repository.delete(id);
    _setTransactions(_transactions.where((t) => t.id != id).toList());
    notifyListeners();
  }

  /// Sets the monthly budget. Not persisted yet (settings storage is TODO).
  void setMonthlyBudget(int paise) {
    _monthlyBudgetPaise = paise;
    notifyListeners();
  }

  void _setTransactions(List<Transaction> items) {
    final sorted = [...items]..sort((a, b) => b.date.compareTo(a.date));
    _transactions = List.unmodifiable(sorted);
  }
}

/// Transactions that happened on one calendar [day].
class DayGroup {
  /// Creates a group for [day] (time part is midnight).
  DayGroup(this.day, this.transactions);

  /// The day, at midnight local time.
  final DateTime day;

  /// That day's transactions, newest first.
  final List<Transaction> transactions;

  /// Total spent (debits only) on this day.
  int get spentPaise => transactions
      .where((t) => t.isDebit)
      .fold(0, (sum, t) => sum + t.amountPaise);
}

/// Amount spent in one [category].
class CategoryTotal {
  /// Creates a total.
  const CategoryTotal(this.category, this.amountPaise);

  /// The category.
  final Category category;

  /// Amount spent, in paise.
  final int amountPaise;
}
