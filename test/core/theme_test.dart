import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/core/theme/theme.dart';

void main() {
  test('Nazar font applies to every text style in the theme', () {
    final t = buildNazarTheme(fontFamily: nazarFontFamily).textTheme;
    for (final s in [
      t.textStyle,
      t.actionTextStyle,
      t.navTitleTextStyle,
      t.navLargeTitleTextStyle,
      t.tabLabelTextStyle,
    ]) {
      expect(s.fontFamily, 'Poppins');
    }
  });

  test('system font leaves the Cupertino default', () {
    final t = buildNazarTheme().textTheme;
    expect(t.textStyle.fontFamily, isNot('Poppins'));
  });
}
