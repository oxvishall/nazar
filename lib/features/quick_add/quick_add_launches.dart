import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../../data/models/category.dart';

/// Opens Quick add when Nazar is launched from its Android home screen
/// widget (`QuickAddWidget.kt`, over the `app.nazar/launch` channel). Each
/// widget button names a category; "" means no category.
abstract final class QuickAddLaunches {
  static const _channel = MethodChannel('app.nazar/launch');

  /// Calls [open] for a widget tap that launched the app, and for every
  /// later one while it runs. Does nothing off Android.
  static Future<void> listen(void Function(Category? category) open) async {
    if (!Platform.isAndroid) return;
    Category? category(Object? id) =>
        id is String && id.isNotEmpty ? Category.byId(id) : null;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'quickAdd') open(category(call.arguments));
    });
    final pending = await _channel.invokeMethod<String>('takeQuickAdd');
    if (pending != null) open(category(pending));
  }
}
