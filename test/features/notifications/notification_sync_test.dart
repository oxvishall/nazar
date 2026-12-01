import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/models/transaction.dart';
import 'package:nazar/features/notifications/notification_parser.dart';

import '../../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  PaymentNotification paid(String title, {String key = 'k'}) =>
      PaymentNotification(
        packageName: 'com.phonepe.app',
        key: key,
        title: title,
        text: '',
        posted: testNow,
      );

  test('does nothing without Notification access', () async {
    final stores = await makeStores();
    final sync = stores.notifications;
    stores.notificationSource.pending.add(paid('Paid ₹40 to Raju Tea Stall'));
    await sync.start();
    expect(sync.hasAccess, isFalse);
    expect(stores.store.transactions, isEmpty);
    sync.dispose();
  });

  test('logs queued alerts at launch, then live ones', () async {
    final stores = await makeStores();
    final sync = stores.notifications;
    final source = stores.notificationSource..access = true;
    source.pending.add(paid('Paid ₹40 to Raju Tea Stall'));
    final live = <Transaction>[];
    sync.onNewPayments = live.addAll;

    await sync.start();
    expect(sync.hasAccess, isTrue);
    expect(stores.store.transactions.single.payee, 'Raju Tea Stall');
    expect(live, isEmpty); // queued ones are logged quietly

    source.post(paid('Paid ₹60 to Ramesh Auto', key: 'k2'));
    await pumpEventQueue();
    expect(live.single.payee, 'Ramesh Auto');
    expect(stores.store.transactions, hasLength(2));
    sync.dispose();
  });

  test('alerts that are not payments are dropped, never stored', () async {
    final stores = await makeStores();
    final source = stores.notificationSource..access = true;
    source.pending.add(paid('Ravi requested ₹200'));
    await stores.notifications.start();
    expect(stores.store.transactions, isEmpty);
    expect(source.pending, isEmpty);
    stores.notifications.dispose();
  });
}
