import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/models/category.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/data/repositories/transaction_repository.dart';
import 'package:nazar/data/transaction_store.dart';
import 'package:nazar/features/sms/sms_repair.dart';

/// Payments saved by older parser versions, with made-up SMS.
void main() {
  final at = DateTime(2026, 10, 14, 18, 30);

  Transaction old(
    String id,
    String payee,
    String sms, {
    Direction direction = Direction.debit,
    int paise = 200000,
    Category category = Category.other,
  }) => Transaction(
    id: id,
    amountPaise: paise,
    payee: payee,
    category: category,
    date: at,
    direction: direction,
    source: TransactionSource.sms,
    rawSms: sms,
  );

  test('fixes withdrawals, flipped credits and card bill receipts', () async {
    final store = TransactionStore(
      repository: InMemoryTransactionRepository([
        old(
          'atm',
          'Icici Bank Atm Mg Road Bangalore',
          'Acct XX123 debited with INR 2,000.00 on 12-Oct-26 at ICICI BANK '
              'ATM MG ROAD BANGALORE. Avl Bal INR 10,000.00',
        ),
        old(
          'in',
          'UPI payment',
          'Amit K has sent you Rs.2000.00 to your Kotak Bank a/c X1234 on '
              '12-10-26. UPI Ref 512345678901',
        ),
        old(
          'card',
          'Money received',
          'Thank you for your payment of Rs.2,000.00 towards your SBI Credit '
              'Card XX1234.',
          direction: Direction.credit,
          category: Category.income,
        ),
      ]),
      clock: () => at,
    );
    await store.load();

    expect(await repairSmsPayments(store), 3);

    final atm = store.byId('atm')!;
    expect(atm.payee, 'Cash withdrawal');
    expect(atm.category, Category.cash);

    final received = store.byId('in')!;
    expect(received.direction, Direction.credit);
    expect(received.excluded, isFalse);

    expect(store.byId('card')!.excluded, isTrue);
    expect(store.spentInMonth(), 200000);
    expect(store.receivedInMonth(), 200000);

    // Running it again changes nothing.
    expect(await repairSmsPayments(store), 0);
  });
}
