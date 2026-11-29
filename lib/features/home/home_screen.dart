import 'package:flutter/cupertino.dart';

/// Home tab. Dashboard: this month's total, budget ring and latest payments.
class HomeScreen extends StatelessWidget {
  /// Creates the Home tab.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [CupertinoSliverNavigationBar(largeTitle: Text('Home'))],
      ),
    );
  }
}
