import '../models/category.dart';
import '../models/transaction.dart';

/// Fake transactions so screens have something to show during development.
/// Debug builds only: seeded once into an empty database by `main.dart`.
///
/// All payees and SMS texts are made up; account numbers are fake.
List<Transaction> buildSampleTransactions(DateTime now) {
  DateTime daysAgo(int days, int hour, int minute) =>
      DateTime(now.year, now.month, now.day - days, hour, minute);

  return [
    Transaction(
      id: 'sample-1',
      amountPaise: 25000,
      payee: 'Swiggy',
      category: Category.food,
      date: daysAgo(0, 13, 10),
      source: TransactionSource.sms,
      rawSms:
          'Rs 250.00 debited from A/c XX0000 to VPA swiggy@fakebank on '
          'today. UPI Ref 000000000001.',
    ),
    Transaction(
      id: 'sample-2',
      amountPaise: 60000,
      payee: 'Ramesh Dairy',
      category: Category.groceries,
      date: daysAgo(0, 8, 5),
      note: 'Milk for the month',
    ),
    Transaction(
      id: 'sample-3',
      amountPaise: 18900,
      payee: 'Uber',
      category: Category.travel,
      date: daysAgo(1, 19, 42),
      source: TransactionSource.sms,
    ),
    Transaction(
      id: 'sample-4',
      amountPaise: 149900,
      payee: 'AMZN Mktp',
      category: Category.other,
      date: daysAgo(1, 11, 0),
      source: TransactionSource.sms,
      needsReview: true,
      rawSms:
          'Rs 1499.00 debited from A/c XX0000 to AMZN Mktp. '
          'UPI Ref 000000000002.',
    ),
    Transaction(
      id: 'sample-5',
      amountPaise: 200000,
      payee: 'Indian Oil',
      category: Category.fuel,
      date: daysAgo(2, 9, 30),
      source: TransactionSource.sms,
    ),
    Transaction(
      id: 'sample-6',
      amountPaise: 79900,
      payee: 'Airtel',
      category: Category.bills,
      date: daysAgo(3, 21, 15),
      source: TransactionSource.sms,
    ),
    Transaction(
      id: 'sample-7',
      amountPaise: 50000,
      payee: 'Refund · Myntra',
      category: Category.shopping,
      date: daysAgo(3, 10, 0),
      direction: Direction.credit,
      source: TransactionSource.sms,
    ),
    Transaction(
      id: 'sample-8',
      amountPaise: 34000,
      payee: 'PVR Cinemas',
      category: Category.entertainment,
      date: daysAgo(5, 20, 0),
      source: TransactionSource.sms,
    ),
  ];
}
