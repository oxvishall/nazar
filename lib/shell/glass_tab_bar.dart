import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../core/theme/theme.dart';

/// One entry in the [GlassTabBar].
class GlassTabItem {
  /// Creates a tab item.
  const GlassTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  /// Icon when not selected.
  final IconData icon;

  /// Icon when selected.
  final IconData activeIcon;

  /// Text under the icon; also the VoiceOver/TalkBack label.
  final String label;
}

/// Floating, pill-shaped tab bar with a "liquid glass" look: the content
/// scrolling behind it is blurred and saturated, with a light tint, a bright
/// rim and a soft shadow. The selected tab sits on a mint glass pill that
/// slides between tabs.
///
/// Drawn entirely in Flutter, so it looks the same on Android and iPhone.
/// Place it in a [Stack] above the content; it does not position itself.
class GlassTabBar extends StatelessWidget {
  /// Creates the bar.
  const GlassTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  /// Height of the bar in points. The shell uses this to inset content.
  static const double height = 64;

  /// Tabs, left to right.
  final List<GlassTabItem> items;

  /// Index of the selected tab.
  final int currentIndex;

  /// Called with the tapped tab's index.
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.brightnessOf(context);
    const radius = BorderRadius.all(Radius.circular(NazarRadius.pill));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: NazarGlass.shadow(brightness),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: ImageFilter.blur(
              sigmaX: NazarGlass.blurSigma,
              sigmaY: NazarGlass.blurSigma,
            ),
            inner: ColorFilter.matrix(saturationMatrix(NazarGlass.saturation)),
          ),
          child: Container(
            height: height,
            padding: const EdgeInsets.all(NazarSpacing.xxs + 2),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: NazarGlass.rim(brightness), width: 1),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: NazarGlass.tint(brightness),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slot = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutBack,
                      left: slot * currentIndex,
                      top: 0,
                      bottom: 0,
                      width: slot,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          color: NazarGlass.selection(brightness),
                          border: Border.all(
                            color: NazarGlass.rim(brightness),
                            width: 0.5,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (final (i, item) in items.indexed)
                          Expanded(
                            child: _TabButton(
                              item: item,
                              selected: i == currentIndex,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                onTap(i);
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GlassTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = CupertinoDynamicColor.resolve(
      selected ? NazarColors.deepMint : NazarColors.inkSecondary,
      context,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey(selected),
              tween: Tween(begin: selected ? 0.7 : 1, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.elasticOut,
              builder: (context, s, child) =>
                  Transform.scale(scale: s, child: child),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: Icon(
                  selected ? item.activeIcon : item.icon,
                  key: ValueKey(selected),
                  size: 24,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(item.label, style: NazarText.tabLabel.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
