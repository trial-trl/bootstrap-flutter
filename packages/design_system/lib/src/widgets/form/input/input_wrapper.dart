import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ds_tokens.dart';
import '../../../focus_ring.dart';
import '../../../icons.dart';
import '../../../cursor.dart';

/// The visible label of a field: `label` (16/22 semibold) in `ink`, always
/// above the box (a placeholder never replaces it).
class DsFieldLabel extends StatelessWidget {
  const DsFieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    return Text(label, style: ds.text.label.copyWith(color: ds.colors.ink));
  }
}

/// The box of the design system `TextField`, around any editable [child]:
/// the [label] above, a box of at least `touch-default` (56) with a 2px
/// `border-strong` border and `radius-md`, the focus ring around the box
/// while something inside has the focus, and under it the [helper] or the
/// [error], with an icon and the text (never only the color).
///
/// States: [error] (`danger` border on `danger-soft`), [readOnly]
/// (`surface-alt`) and disabled (`surface-alt`, no border). The [child] is
/// bare: [bareFieldTheme] strips the borders and the fill of a Material
/// field inside and sets the value to 18/24 semibold.
///
/// A pure visual composer: the app brings the texts, the error (from its
/// validation) and the field.
class DsFieldBox extends StatelessWidget {
  const DsFieldBox({
    super.key,
    required this.child,
    this.label,
    this.helper,
    this.error,
    this.enabled = true,
    this.readOnly = false,
    this.prefix,
    this.suffix,
    this.onTap,
    this.onHover,
    this.clipBehavior = Clip.antiAlias,
  });

  /// The editable part (a bare `TextField`, a dropdown, a date field...).
  final Widget child;
  final String? label;

  /// Help under the box, replaced by the [error].
  final String? helper;

  /// The error message, with the solution ("Informe 8 caracteres ou mais").
  final String? error;
  final bool enabled;

  /// Shows the value on `surface-alt`; it can still be focused and copied.
  final bool readOnly;

  /// Before the value: an icon or a [DsFieldAffix].
  final Widget? prefix;

  /// After the value: an icon or a [DsFieldAffix].
  final Widget? suffix;

  /// A tap on the box outside the [child] (to focus it).
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHover;
  final Clip clipBehavior;

  /// The theme of a bare Material field inside the box.
  static ThemeData bareFieldTheme(
    ThemeData theme,
    DsTokens ds, {
    bool enabled = true,
  }) {
    const none = InputBorder.none;
    final value = ds.text.subtitle.copyWith(
      color: enabled ? ds.colors.ink : ds.colors.inkMuted,
    );
    return theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        filled: false,
        border: none,
        enabledBorder: none,
        disabledBorder: none,
        focusedBorder: none,
        errorBorder: none,
        focusedErrorBorder: none,
        constraints: const BoxConstraints(),
        contentPadding: EdgeInsets.symmetric(
          horizontal: ds.space.s4,
          vertical: ds.space.s3,
        ),
        hintStyle: ds.text.subtitle.copyWith(
          color: ds.colors.inkMuted,
          fontWeight: FontWeight.w400,
        ),
      ),
      textTheme: theme.textTheme.copyWith(bodyLarge: value, titleMedium: value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final c = ds.colors;
    final error = this.error;

    final Color background;
    final Color border;
    if (!enabled) {
      background = c.surfaceAlt;
      border = Colors.transparent;
    } else if (error != null) {
      background = c.dangerSoft;
      border = c.danger;
    } else if (readOnly) {
      background = c.surfaceAlt;
      border = c.borderStrong;
    } else {
      background = c.surface;
      border = c.borderStrong;
    }
    final radius = BorderRadius.circular(ds.radius.md);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          // The field itself carries the label as its accessible name.
          ExcludeSemantics(child: DsFieldLabel(label!)),
          SizedBox(height: ds.space.s1),
        ],
        DsFocusRing(
          mode: DsFocusRingMode.within,
          borderRadius: radius,
          child: Material(
            color: background,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: border, width: ds.stroke.control),
            ),
            clipBehavior: clipBehavior,
            child: Semantics(
              label: label,
              hint: error ?? helper,
              child: InkWell(
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                canRequestFocus: false,
                onHover: onHover,
                onTap: onTap,
                mouseCursor: dsCursorOf(enabled: onTap != null),
                child: ConstrainedBox(
                  // the border is painted over the box, inside this height
                  constraints: BoxConstraints(minHeight: ds.size.touchDefault),
                  child: Row(
                    children: [
                      ?prefix,
                      Expanded(
                        child: Theme(
                          data: bareFieldTheme(
                            Theme.of(context),
                            ds,
                            enabled: enabled,
                          ),
                          child: child,
                        ),
                      ),
                      ?suffix,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (error != null)
          _Message(text: error, error: true)
        else if (helper != null)
          _Message(text: helper!, error: false),
      ],
    );
  }
}

/// The help or the error under a field: `small` (14/20); the error in
/// `danger` with the warning icon.
class _Message extends StatelessWidget {
  const _Message({required this.text, required this.error});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final color = error ? ds.colors.danger : ds.colors.inkMuted;

    return Padding(
      padding: EdgeInsets.only(top: ds.space.s1),
      // the field already reads it as its hint
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (error) ...[
              DsIcon(Symbols.warning_rounded, color: color, size: 20),
              SizedBox(width: ds.space.s1),
            ],
            Expanded(
              child: Text(text, style: ds.text.small.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
