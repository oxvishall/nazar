import 'package:flutter/cupertino.dart';

import 'colors.dart';
import 'text_styles.dart';

export 'colors.dart';
export 'glass.dart';
export 'spacing.dart';
export 'text_styles.dart';

/// Builds the app-wide [CupertinoThemeData].
///
/// Pass [brightness] to force light or dark; leave it null to follow the
/// phone's setting.
CupertinoThemeData buildNazarTheme({Brightness? brightness}) {
  return CupertinoThemeData(
    brightness: brightness,
    primaryColor: NazarColors.deepMint,
    primaryContrastingColor: NazarColors.onAccent,
    scaffoldBackgroundColor: NazarColors.groupedBackground,
    barBackgroundColor: CupertinoColors.systemGroupedBackground,
    textTheme: const CupertinoTextThemeData(
      primaryColor: NazarColors.deepMint,
      textStyle: NazarText.body,
      navLargeTitleTextStyle: NazarText.largeTitle,
    ),
  );
}
