import 'package:flutter/material.dart';

import '../../ds_tokens.dart';
import '../../focus_ring.dart';
import '../../icons.dart';
import '../../on_brand.dart';
import '../../cursor.dart';

/// Look of a [DsButton] (`ButtonProps.variant` of the design system).
enum DsButtonVariant {
  /// The action that ends the step: one per visible area, `brand` fill.
  primary,

  /// Alternatives of the same step: `surface` with a `border-strong` border.
  secondary,

  /// Low emphasis actions inside lines and cards: `brand-strong` text.
  quiet,

  /// Cancel, reverse, remove: `danger` fill, always behind a confirmation.
  danger,
}

/// Height of a [DsButton] (`ButtonProps.size`); a minimum, never fixed.
enum DsButtonSize {
  /// `touch-default` (56).
  md,

  /// `touch-primary` (64): the main action of a flow, label in `button-lg`.
  lg,
}

/// The action button of the design system (`Button`): a verb in the label
/// ("Salvar alterações"), at least 56px tall (64px for [DsButtonSize.lg]),
/// growing with the system text size.
///
/// [loading] shows a spinner next to the label (or [loadingLabel]), ignores
/// taps (no double submit from a double tap) and tells the screen reader the
/// action is in progress: the node is a live region and reads [busyLabel]
/// as its value ("Em andamento"), given by the app. [icon] goes before the label (a `Symbols.*_rounded`
/// [IconData], or a widget). A pure visual composer: the app brings the
/// texts, the state ([loading], [disabled]) and the action. The focus is the [DsFocusRing].
///
/// [size] defaults to the recommendation of the design system: [DsButtonSize.lg]
/// for a primary when `on-brand` on `brand` is below 4.5:1 (the `trial`
/// theme, whose white label only fits 19px bold or larger), else
/// [DsButtonSize.md].
class DsButton extends StatelessWidget {
  const DsButton({
    super.key,
    this.width,
    this.maxWidth,
    this.title,
    this.variant = DsButtonVariant.primary,
    this.size,
    this.onTap,
    this.icon,
    this.iconPosition = 'left',
    this.padding,
    this.disabled = false,
    this.loading = false,
    this.loadingLabel,
    this.busyLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Preferred width; `double.infinity` stretches to the container.
  final double? width;
  final double? maxWidth;

  /// The label: a verb and an object, never only an icon.
  final String? title;
  final DsButtonVariant variant;

  /// Null takes [defaultSizeOf].
  final DsButtonSize? size;
  final void Function()? onTap;

  /// A `Symbols.*_rounded` [IconData] (or another [IconData]), a widget, or
  /// a builder `(Color color, double size, bool disabled) => Widget`.
  final dynamic icon;

  /// `left` (the design system) or `right`.
  final String iconPosition;
  final EdgeInsetsGeometry? padding;
  final bool disabled;
  final bool loading;

  /// Label while [loading] ("Enviando…"); the [title] stays when null.
  final String? loadingLabel;

  /// What the screen reader says of a [loading] button ("Em andamento").
  final String? busyLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  bool get _enabled => !disabled && !loading && onTap != null;

  /// [DsButtonSize.lg] for a primary whose `on-brand` label is below 4.5:1 on
  /// `brand`, else [DsButtonSize.md].
  static DsButtonSize defaultSizeOf(
    DsTokens tokens, [
    DsButtonVariant variant = DsButtonVariant.primary,
  ]) {
    if (variant != DsButtonVariant.primary) return DsButtonSize.md;
    return DsOnBrand.needsLargeText(tokens) ? DsButtonSize.lg : DsButtonSize.md;
  }

  /// The [ButtonStyle] of [variant] and [size] with the [tokens], as the
  /// `.tp-btn` rules of the design system.
  static ButtonStyle styleOf(
    DsTokens tokens, {
    DsButtonVariant variant = DsButtonVariant.primary,
    DsButtonSize size = DsButtonSize.md,
    EdgeInsetsGeometry? padding,
  }) {
    final c = tokens.colors;
    final space = tokens.space;
    final lg = size == DsButtonSize.lg;

    bool active(Set<WidgetState> states) =>
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);

    final (Color background, Color foreground) = switch (variant) {
      DsButtonVariant.primary => (c.brand, c.onBrand),
      DsButtonVariant.secondary => (c.surface, c.ink),
      DsButtonVariant.quiet => (Colors.transparent, c.brandStrong),
      DsButtonVariant.danger => (c.danger, c.onDanger),
    };

    return ButtonStyle(
      mouseCursor: dsClickCursor,
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      // States paint their own token: no translucent Material overlay.
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      minimumSize: WidgetStatePropertyAll(
        Size(
          tokens.size.touchMin,
          lg ? tokens.size.touchPrimary : tokens.size.touchDefault,
        ),
      ),
      padding: WidgetStatePropertyAll(
        padding ??
            EdgeInsets.symmetric(
              horizontal: lg ? space.s6 : space.s5,
              vertical: space.s2,
            ),
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      iconSize: WidgetStatePropertyAll(tokens.size.iconMd),
      textStyle: WidgetStatePropertyAll(
        lg ? tokens.text.buttonLg : tokens.text.subtitle,
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius.md),
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return c.surfaceAlt;
        if (active(states)) {
          return switch (variant) {
            DsButtonVariant.primary => c.brandStrong,
            DsButtonVariant.secondary || DsButtonVariant.quiet => c.brandSoft,
            DsButtonVariant.danger => background,
          };
        }
        return background;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return c.inkMuted;
        if (variant == DsButtonVariant.primary && active(states)) {
          return c.surface;
        }
        return foreground;
      }),
      // Every variant keeps the 2px border (transparent but the secondary),
      // so all of them have the same size.
      side: WidgetStateProperty.resolveWith((states) {
        final secondary =
            variant == DsButtonVariant.secondary &&
            !states.contains(WidgetState.disabled);
        return BorderSide(
          color: !secondary
              ? Colors.transparent
              : active(states)
              ? c.brandStrong
              : c.borderStrong,
          width: tokens.stroke.control,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = dsTokensOf(context);
    final size = this.size ?? defaultSizeOf(tokens, variant);
    final label = loading && loadingLabel != null ? loadingLabel! : title ?? '';
    final style = styleOf(
      tokens,
      variant: variant,
      size: size,
      padding: padding,
    );
    final enabled = _enabled;

    Widget button = DsFocusRing(
      child: TextButton(
        onPressed: enabled ? onTap : null,
        focusNode: focusNode,
        autofocus: autofocus,
        style: style,
        child: Builder(builder: (context) => _content(context, label)),
      ),
    );

    if (width != null) button = SizedBox(width: width, child: button);
    if (maxWidth != null) {
      button = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: button,
      );
    }

    // One node: the label, the state and the tap, as `aria-busy` on the web.
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      enabled: enabled,
      label: label,
      value: loading ? busyLabel : null,
      liveRegion: loading,
      onTap: enabled ? onTap : null,
      child: button,
    );
  }

  Widget _content(BuildContext context, String label) {
    final tokens = dsTokensOf(context);
    final iconTheme = IconTheme.of(context);
    final leading = loading ? _Spinner(color: iconTheme.color) : _icon(context);
    final text = Text(label, textAlign: TextAlign.center);
    final before = iconPosition != 'right' || loading;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null && before) ...[
          leading,
          SizedBox(width: tokens.space.s2),
        ],
        Flexible(child: text),
        if (leading != null && !before) ...[
          SizedBox(width: tokens.space.s2),
          leading,
        ],
      ],
    );
  }

  Widget? _icon(BuildContext context) {
    final value = icon;
    if (value == null) return null;
    final theme = IconTheme.of(context);
    final color = theme.color!;
    final size = theme.size!;

    if (value is IconData) {
      return DsIconStyle.accepts(value)
          ? DsIcon(value)
          : Icon(value, size: size, color: color);
    }
    if (value is Widget) return value;
    if (value is Widget Function(Color, double, bool)) {
      return value(color, size, !_enabled);
    }
    return null;
  }
}

/// The spinner of a loading [DsButton]: 22px, 3px stroke, in the label
/// color; still when the system asks for less motion.
class _Spinner extends StatelessWidget {
  const _Spinner({required this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(
        value: still ? 0.75 : null,
        strokeWidth: 3,
        color: color,
      ),
    );
  }
}
