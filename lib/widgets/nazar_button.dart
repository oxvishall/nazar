import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../core/theme/theme.dart';
import 'dots_loader.dart';

/// How prominent a [NazarButton] is.
enum NazarButtonStyle {
  /// Filled Deep Mint: the screen's main action.
  primary,

  /// Soft mint tint with Deep Mint text: secondary actions.
  tinted,
}

/// Nazar's pill button. Every state stays readable in light and dark mode:
///
/// - **enabled**: Deep Mint fill, contrasting text ([NazarColors.onAccent]);
/// - **disabled** ([onPressed] null): a solid grey fill with clearly legible
///   grey text, so the label always shows what the button would do;
/// - **loading**: keeps its fill and shows a [DotsLoader] instead of the
///   label (taps ignored).
///
/// Use it instead of `CupertinoButton.filled`, whose disabled and loading
/// states fade the text into the background.
class NazarButton extends StatefulWidget {
  /// Creates a button with [label].
  const NazarButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.style = NazarButtonStyle.primary,
    this.icon,
    this.compact = false,
    this.expand = true,
  });

  /// Text on the button.
  final String label;

  /// Called on tap; null disables the button.
  final VoidCallback? onPressed;

  /// Shows the dots loader and ignores taps.
  final bool loading;

  /// Filled or tinted.
  final NazarButtonStyle style;

  /// Optional leading icon.
  final IconData? icon;

  /// Smaller height for inline use.
  final bool compact;

  /// Fill the available width (default); false hugs the label.
  final bool expand;

  @override
  State<NazarButton> createState() => _NazarButtonState();
}

class _NazarButtonState extends State<NazarButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    Color r(Color c) => CupertinoDynamicColor.resolve(c, context);
    final enabled = widget.onPressed != null && !widget.loading;
    final primary = widget.style == NazarButtonStyle.primary;
    final disabled = widget.onPressed == null && !widget.loading;
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    final Color fill;
    final Color fg;
    if (disabled) {
      // Solid and readable: dark grey on light grey (or the reverse).
      fill = dark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA);
      fg = dark ? const Color(0xFFAEAEB2) : const Color(0xFF6C6C70);
    } else if (primary) {
      fill = r(NazarColors.deepMint);
      fg = r(NazarColors.onAccent);
    } else {
      fill = NazarColors.mint.withValues(alpha: dark ? 0.22 : 0.45);
      fg = r(NazarColors.deepMint);
    }

    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: fg),
          const SizedBox(width: NazarSpacing.xs),
        ],
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: widget.compact ? 15 : 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.loading ? '${widget.label}, working' : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: widget.compact ? 40 : 52,
            padding: const EdgeInsets.symmetric(horizontal: NazarSpacing.lg),
            alignment: widget.expand ? Alignment.center : null,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(NazarRadius.pill),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: widget.loading
                  ? DotsLoader(key: const ValueKey('dots'), color: fg)
                  : KeyedSubtree(key: const ValueKey('label'), child: label),
            ),
          ),
        ),
      ),
    );
  }
}
