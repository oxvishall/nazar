import 'package:flutter/cupertino.dart';

import 'colors.dart';
import 'text_styles.dart';

export 'colors.dart';
export 'glass.dart';
export 'illustration_colors.dart';
export 'spacing.dart';
export 'text_styles.dart';

/// Font family for the "Nazar" text style (bundled Poppins).
const nazarFontFamily = 'Poppins';

/// Builds the app-wide [CupertinoThemeData].
///
/// Pass [brightness] to force light or dark; leave it null to follow the
/// phone's setting. Pass [fontFamily] to use a bundled font everywhere
/// (titles, lists, buttons, nav bars); null keeps the system font (SF Pro on
/// iPhone, Roboto on Android).
CupertinoThemeData buildNazarTheme({
  Brightness? brightness,
  String? fontFamily,
}) {
  const base = CupertinoTextThemeData(
    primaryColor: NazarColors.deepMint,
    textStyle: NazarText.body,
    navLargeTitleTextStyle: NazarText.largeTitle,
  );
  TextStyle f(TextStyle s) =>
      fontFamily == null ? s : s.copyWith(fontFamily: fontFamily);

  return CupertinoThemeData(
    brightness: brightness,
    primaryColor: NazarColors.deepMint,
    primaryContrastingColor: NazarColors.onAccent,
    scaffoldBackgroundColor: NazarColors.groupedBackground,
    barBackgroundColor: CupertinoColors.systemGroupedBackground,
    textTheme: fontFamily == null
        ? base
        : CupertinoTextThemeData(
            primaryColor: NazarColors.deepMint,
            textStyle: f(base.textStyle),
            actionTextStyle: f(base.actionTextStyle),
            actionSmallTextStyle: f(base.actionSmallTextStyle),
            tabLabelTextStyle: f(base.tabLabelTextStyle),
            navTitleTextStyle: f(base.navTitleTextStyle),
            navLargeTitleTextStyle: f(base.navLargeTitleTextStyle),
            navActionTextStyle: f(base.navActionTextStyle),
            pickerTextStyle: f(base.pickerTextStyle),
            dateTimePickerTextStyle: f(base.dateTimePickerTextStyle),
          ),
  );
}
