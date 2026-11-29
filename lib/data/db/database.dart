import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/category.dart';
import '../models/transaction.dart';

part 'database.g.dart';

/// The `payments` table: one row per [Transaction].
///
/// Enums are stored by name (text), so never rename an enum value; add new
/// ones instead. Dates are stored as Unix time (local time on read).
@DataClassName('PaymentRow')
class Payments extends Table {
  /// Stable unique id (primary key).
  TextColumn get id => text()();

  /// Amount in paise, always positive.
  IntColumn get amountPaise => integer()();

  /// Who was paid / who paid.
  TextColumn get payee => text()();

  /// [Category] name.
  TextColumn get category => textEnum<Category>()();

  /// When the payment happened.
  DateTimeColumn get date => dateTime()();

  /// [Direction] name (debit/credit).
  TextColumn get direction => textEnum<Direction>()();

  /// [TransactionSource] name (sms/manual).
  TextColumn get source => textEnum<TransactionSource>()();

  /// Optional user note.
  TextColumn get note => text().nullable()();

  /// Original SMS text (never leaves the phone).
  TextColumn get rawSms => text().nullable()();

  /// Bank/UPI reference, for spotting duplicates.
  TextColumn get reference => text().nullable()();

  /// Bank that sent the SMS (added in schema 2).
  TextColumn get bank => text().nullable()();

  /// Whether the app wants the user to confirm this payment.
  BoolColumn get needsReview => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Nazar's on-device SQLite database (file `nazar.sqlite` in the app's
/// documents folder). Nothing here is ever sent anywhere.
///
/// When the schema changes: bump [schemaVersion] and add a step to
/// [migration]; never edit an old step.
@DriftDatabase(tables: [Payments])
class NazarDatabase extends _$NazarDatabase {
  /// Opens the database file on the device.
  NazarDatabase() : super(driftDatabase(name: 'nazar'));

  /// Opens a database over [executor] (e.g. in-memory for tests).
  NazarDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS payments_date ON payments (date)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS payments_reference ON payments (reference)',
      );
    },
    onUpgrade: (m, from, to) async {
      // v2: remember which bank an SMS payment came from.
      if (from < 2) await m.addColumn(payments, payments.bank);
    },
  );
}

/// Converts between database rows and app [Transaction]s.
extension PaymentRowMapping on PaymentRow {
  /// This row as a [Transaction].
  Transaction toTransaction() => Transaction(
    id: id,
    amountPaise: amountPaise,
    payee: payee,
    category: category,
    date: date,
    direction: direction,
    source: source,
    note: note,
    rawSms: rawSms,
    reference: reference,
    bank: bank,
    needsReview: needsReview,
  );
}

/// Converts an app [Transaction] into an insertable row.
PaymentsCompanion paymentFrom(Transaction t) => PaymentsCompanion.insert(
  id: t.id,
  amountPaise: t.amountPaise,
  payee: t.payee,
  category: t.category,
  date: t.date,
  direction: t.direction,
  source: t.source,
  note: Value(t.note),
  rawSms: Value(t.rawSms),
  reference: Value(t.reference),
  bank: Value(t.bank),
  needsReview: Value(t.needsReview),
);
