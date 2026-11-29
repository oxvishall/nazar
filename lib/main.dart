import 'package:flutter/cupertino.dart';

/// Entry point. Boots the Nazar app.
void main() {
  runApp(const NazarApp());
}

/// Root widget of the app.
class NazarApp extends StatelessWidget {
  /// Creates the root widget.
  const NazarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Nazar',
      home: CupertinoPageScaffold(
        child: Center(child: Text('nazar')),
      ),
    );
  }
}
