import 'package:flutter/cupertino.dart';

/// Settings tab. Budget, categories, iPhone Shortcut setup, export, privacy and backup.
class SettingsScreen extends StatelessWidget {
  /// Creates the Settings tab.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [CupertinoSliverNavigationBar(largeTitle: Text('Settings'))],
      ),
    );
  }
}
