import 'package:flutter/material.dart';

import 'ds_tokens.dart';
import 'focus_ring.dart';
import 'themes.dart';
import 'cursor.dart';

/// The variable-font axes of the one icon set of the design system:
/// Material Symbols Rounded, weight 400, grade 0, optical size 24.
abstract final class DsIconStyle {
  /// Font family of `Symbols.*_rounded` (package `material_symbols_icons`).
  static const family = 'MaterialSymbolsRounded';

  /// `wght` axis.
  static const double weight = 400;

  /// `GRAD` axis.
  static const double grade = 0;

  /// `opsz` axis.
  static const double opticalSize = 24;

  /// `FILL` axis: 1 only on the active item of a menu or tabs.
  static double fill({required bool filled}) => filled ? 1 : 0;

  /// Whether [icon] belongs to the design system set (`Symbols.*_rounded`).
  static bool accepts(IconData icon) => icon.fontFamily == family;
}

/// An icon of the design system: a `Symbols.*_rounded` icon, outlined by
/// default and [filled] on the active item of a menu or tabs.
///
/// The size defaults to `icon-md` (24) through the [IconTheme] and the color
/// is the [IconTheme] one, which buttons, list tiles and the theme set to the
/// color of the text next to the icon. Pass [color] only with a semantic
/// token (`context.ds.colors.danger`) when the icon carries a state.
///
/// Decorative by default; give a [semanticLabel] when the icon stands alone
/// and means something.
class DsIcon extends StatelessWidget {
  const DsIcon(
    this.icon, {
    super.key,
    this.filled = false,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// A `Symbols.*_rounded` icon.
  final IconData icon;

  /// The active item of a menu or tabs (`FILL 1`).
  final bool filled;

  /// Overrides the [IconTheme] size (`icon-md`, 24); use `context.ds.size`.
  final double? size;

  /// Overrides the [IconTheme] color; only with a token of `context.ds`.
  final Color? color;

  /// Accessible name, for an icon that stands alone and means something.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    assert(
      DsIconStyle.accepts(icon),
      'DsIcon takes a Material Symbols Rounded icon (Symbols.*_rounded), '
      'got the family ${icon.fontFamily}.',
    );
    return Icon(
      icon,
      size: size,
      color: color ?? IconTheme.of(context).color,
      fill: DsIconStyle.fill(filled: filled),
      weight: DsIconStyle.weight,
      grade: DsIconStyle.grade,
      opticalSize: DsIconStyle.opticalSize,
      semanticLabel: semanticLabel,
    );
  }
}

/// Look of a [DsIconButton] (`IconButtonProps.variant`).
enum DsIconButtonVariant {
  /// Bordered, on `surface`: the default.
  outline,

  /// No border, `brand-strong`: inside dense lists.
  quiet,

  /// Bordered, `danger`: only to remove or delete something.
  danger,
}

/// Size of a [DsIconButton] (`IconButtonProps.size`).
enum DsIconButtonSize {
  /// `touch-min` (48).
  md,

  /// `touch-default` (56).
  lg,
}

/// A square button with only an icon, for universal actions (remove, edit,
/// print, close).
///
/// The [label] is required, a verb and an object ("Remover arquivo"): it is
/// the accessible name and the tooltip. The target is at least `touch-min`
/// (48), never smaller. The focus is the [DsFocusRing]: 3px in `focus`, 2px
/// away. Under a theme without [DsTokens] (not built by `buildDsTheme`) it
/// takes the tokens of [DsThemes.fallback].
class DsIconButton extends StatelessWidget {
  const DsIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = DsIconButtonVariant.outline,
    this.size = DsIconButtonSize.md,
    this.filled = false,
  });

  /// A `Symbols.*_rounded` icon.
  final IconData icon;

  /// Accessible name and tooltip; never empty.
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  final DsIconButtonVariant variant;

  final DsIconButtonSize size;

  /// Filled icon, for a toggle that is on.
  final bool filled;

  /// The [ButtonStyle] of a [variant] and [size] with the [tokens].
  static ButtonStyle styleOf(
    DsTokens tokens, {
    DsIconButtonVariant variant = DsIconButtonVariant.outline,
    DsIconButtonSize size = DsIconButtonSize.md,
  }) {
    final c = tokens.colors;
    final side = switch (size) {
      DsIconButtonSize.md => tokens.size.touchMin,
      DsIconButtonSize.lg => tokens.size.touchDefault,
    };
    final foreground = switch (variant) {
      DsIconButtonVariant.outline => c.ink,
      DsIconButtonVariant.quiet => c.brandStrong,
      DsIconButtonVariant.danger => c.danger,
    };
    final bordered = variant != DsIconButtonVariant.quiet;

    return ButtonStyle(
      mouseCursor: dsClickCursor,
      minimumSize: WidgetStatePropertyAll(Size.square(side)),
      fixedSize: WidgetStatePropertyAll(Size.square(side)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      iconSize: WidgetStatePropertyAll(tokens.size.iconMd),
      tapTargetSize: MaterialTapTargetSize.padded,
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius.md),
        ),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? c.inkMuted : foreground,
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return c.surfaceAlt;
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return c.brandSoft;
        }
        return bordered ? c.surface : Colors.transparent;
      }),
      // Hover and press already paint brand-soft: no extra ink overlay.
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      // The focus is the DsFocusRing around the button, not a border.
      side: WidgetStateProperty.resolveWith((states) {
        if (!bordered || states.contains(WidgetState.disabled)) return null;
        return BorderSide(color: c.borderStrong, width: tokens.stroke.control);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(label.trim().isNotEmpty, 'DsIconButton needs a label.');
    // One node with the label as its name; the tooltip shows the same text.
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: DsFocusRing(
          child: IconButton(
            onPressed: onPressed,
            style: styleOf(dsTokensOf(context), variant: variant, size: size),
            icon: DsIcon(icon, filled: filled),
          ),
        ),
      ),
    );
  }
}
