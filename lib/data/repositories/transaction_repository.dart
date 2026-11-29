import '../models/transaction.dart';

/// Storage for transactions. The UI never uses this directly; it goes through
/// `TransactionStore`.
///
/// Implementations: `DriftTransactionRepository` (on-device SQLite, used by
/// the app) and [InMemoryTransactionRepository] (tests).
abstract interface class TransactionRepository {
  /// Loads every stored transaction, in any order.
  Future<List<Transaction>> loadAll();

  /// Inserts [transaction], or replaces the one with the same id.
  Future<void> save(Transaction transaction);

  /// Inserts or replaces many transactions at once (one write).
  Future<void> saveAll(List<Transaction> transactions);

  /// Deletes the transaction with [id]. No-op if it does not exist.
  Future<void> delete(String id);
}

/// Keeps transactions in memory only; everything is lost on restart.
/// Used in tests.
class InMemoryTransactionRepository implements TransactionRepository {
  /// Creates a repository pre-filled with [seed].
  InMemoryTransactionRepository([List<Transaction> seed = const []])
    : _items = {for (final t in seed) t.id: t};

  final Map<String, Transaction> _items;

  @override
  Future<List<Transaction>> loadAll() async => _items.values.toList();

  @override
  Future<void> save(Transaction transaction) async {
    _items[transaction.id] = transaction;
  }

  @override
  Future<void> saveAll(List<Transaction> transactions) async {
    for (final t in transactions) {
      _items[t.id] = t;
    }
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
  }
}
