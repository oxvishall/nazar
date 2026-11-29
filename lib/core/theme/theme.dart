import 'package:flutter/cupertino.dart';

import 'colors.dart';
import 'text_styles.dart';

export 'colors.dart';
export 'glass.dart';
export 'spacing.dart';
export 'text_styles.dart';

/// Builds the app-wide [CupertinoThemeData].
///
/// Brightness is left unset so the app follows the system light/dark setting.
CupertinoThemeData buildNazarTheme() {
  return const CupertinoThemeData(
    primaryColor: NazarColors.deepMint,
    scaffoldBackgroundColor: NazarColors.groupedBackground,
    barBackgroundColor: CupertinoColors.systemGroupedBackground,
    textTheme: CupertinoTextThemeData(
      primaryColor: NazarColors.deepMint,
      textStyle: NazarText.body,
      navLargeTitleTextStyle: NazarText.largeTitle,
    ),
  );
}
