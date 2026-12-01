import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import 'notification_parser.dart';

/// Where payment app notifications come from. The app uses
/// [PlatformNotificationSource] (Android); tests pass a fake.
abstract interface class NotificationSource {
  /// True on Android. iPhone apps can't read other apps' notifications.
  bool get isSupported;

  /// Whether the user turned Nazar on in Notification access.
  Future<bool> hasAccess();

  /// Opens the system Notification access screen.
  Future<void> openAccessSettings();

  /// Notifications queued since the last call (oldest first); the queue is
  /// emptied.
  Future<List<PaymentNotification>> takePending();

  /// Fires when a new one is queued while the app is running.
  Stream<void> get changes;
}

/// Talks to `NotificationBridge.kt` over platform channels.
class PlatformNotificationSource implements NotificationSource {
  static const _methods = MethodChannel('app.nazar/notifications');
  static const _events = EventChannel('app.nazar/notification_events');

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<bool> hasAccess() async =>
      isSupported && (await _methods.invokeMethod<bool>('hasAccess') ?? false);

  @override
  Future<void> openAccessSettings() async {
    if (isSupported) await _methods.invokeMethod<bool>('openAccessSettings');
  }

  @override
  Future<List<PaymentNotification>> takePending() async {
    if (!isSupported) return const [];
    final raw = await _methods.invokeListMethod<Map<Object?, Object?>>(
      'takePending',
    );
    return [
      for (final m in raw ?? const <Map<Object?, Object?>>[])
        PaymentNotification(
          packageName: m['package']! as String,
          key: m['key']! as String,
          title: m['title']! as String,
          text: m['text']! as String,
          posted: DateTime.fromMillisecondsSinceEpoch(
            (m['posted']! as num).toInt(),
          ),
        ),
    ];
  }

  @override
  Stream<void> get changes =>
      isSupported ? _events.receiveBroadcastStream() : const Stream.empty();
}
