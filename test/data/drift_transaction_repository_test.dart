import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/db/database.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/data/repositories/drift_transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';

void main() {
  late NazarDatabase db;
  late DriftTransactionRepository repo;

  setUp(() {
    db = NazarDatabase.forTesting(NativeDatabase.memory());
    repo = DriftTransactionRepository(db);
  });
  tearDown(() => db.close());

  final full = Transaction(
    id: 'sms-1',
    amountPaise: 25050,
    payee: 'Swiggy',
    category: Category.food,
    date: DateTime(2026, 11, 29, 13, 10),
    source: TransactionSource.sms,
    note: 'Lunch',
    rawSms: 'Rs 250.50 debited from A/c XX0000 to swiggy@fakebank',
    reference: '000000000001',
    needsReview: true,
  );

  test('round-trips every field', () async {
    expect(await repo.isEmpty(), isTrue);
    await repo.save(full);
    final loaded = (await repo.loadAll()).single;

    expect(loaded.id, full.id);
    expect(loaded.amountPaise, 25050);
    expect(loaded.payee, 'Swiggy');
    expect(loaded.category, Category.food);
    expect(loaded.date, full.date);
    expect(loaded.direction, Direction.debit);
    expect(loaded.source, TransactionSource.sms);
    expect(loaded.note, 'Lunch');
    expect(loaded.rawSms, full.rawSms);
    expect(loaded.reference, '000000000001');
    expect(loaded.needsReview, isTrue);
    expect(await repo.isEmpty(), isFalse);
  });

  test('save updates an existing row; delete removes it', () async {
    await repo.save(full);
    await repo.save(
      full.copyWith(category: Category.groceries, needsReview: false),
    );
    final loaded = (await repo.loadAll()).single;
    expect(loaded.category, Category.groceries);
    expect(loaded.needsReview, isFalse);

    await repo.delete('sms-1');
    expect(await repo.loadAll(), isEmpty);
  });

  test('a store backed by the database keeps data across reloads', () async {
    final store = TransactionStore(repository: repo);
    await store.load();
    final added = await store.addManual(
      amountPaise: 20000,
      payee: 'Petrol',
      category: Category.fuel,
    );

    // A fresh store over the same database = the app after a restart.
    final restarted = TransactionStore(repository: repo);
    await restarted.load();
    expect(restarted.byId(added.id)?.payee, 'Petrol');
  });
}
