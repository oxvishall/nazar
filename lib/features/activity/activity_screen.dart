import 'package:flutter/cupertino.dart';

/// Activity tab. All payments grouped by day, with search and category filter.
class ActivityScreen extends StatelessWidget {
  /// Creates the Activity tab.
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [CupertinoSliverNavigationBar(largeTitle: Text('Activity'))],
      ),
    );
  }
}
