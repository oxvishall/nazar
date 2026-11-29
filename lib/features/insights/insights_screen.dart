import 'package:flutter/cupertino.dart';

/// Insights tab. Spending by category for the week, month or year.
class InsightsScreen extends StatelessWidget {
  /// Creates the Insights tab.
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [CupertinoSliverNavigationBar(largeTitle: Text('Insights'))],
      ),
    );
  }
}
