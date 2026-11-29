import 'package:flutter/cupertino.dart';

import '../features/activity/activity_screen.dart';
import '../features/home/home_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/settings/settings_screen.dart';

/// The 4-tab layout: Home, Activity, Insights, Settings.
///
/// Each tab gets its own [CupertinoTabView], so it keeps its own navigation
/// stack (pushing a detail screen in Activity does not affect Home).
class AppShell extends StatelessWidget {
  /// Creates the tab shell.
  const AppShell({super.key});

  static const _tabs = [
    (icon: CupertinoIcons.house_fill, label: 'Home'),
    (icon: CupertinoIcons.list_bullet, label: 'Activity'),
    (icon: CupertinoIcons.chart_bar_fill, label: 'Insights'),
    (icon: CupertinoIcons.gear_solid, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: [
          for (final tab in _tabs)
            BottomNavigationBarItem(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
      tabBuilder: (context, index) => CupertinoTabView(
        builder: (context) => switch (index) {
          0 => const HomeScreen(),
          1 => const ActivityScreen(),
          2 => const InsightsScreen(),
          _ => const SettingsScreen(),
        },
      ),
    );
  }
}
