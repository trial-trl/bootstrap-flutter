import 'package:flutter/material.dart';

import 'ds_tokens.dart';
import 'focus_ring.dart';
import 'scales.dart';
import 'text.dart';

/// The scale of the screens read from afar (wall panels, TVs): on windows
/// of 1920px or more, the size, space and text tokens grow by 1.25.
///
/// It wraps [child] in a [Theme] whose [DsTokens] are scaled by the factor,
/// so every component inside (buttons, badges, cards) grows the same way; the system text size still applies on top of it. [factor] null
/// takes [factorForWidth] of the window width. Radius and strokes stay.
class DsDistanceScale extends StatelessWidget {
  const DsDistanceScale({super.key, this.factor, required this.child});

  /// The width from which the screen is read from afar.
  static const double wideWidth = 1920;

  /// The factor of the wide screens.
  static const double wideFactor = 1.25;

  /// Null: [factorForWidth] of the window width.
  final double? factor;
  final Widget child;

  /// [wideFactor] from [wideWidth] up, else 1.
  static double factorForWidth(double width) =>
      width >= wideWidth ? wideFactor : 1;

  /// The factor of the nearest [DsDistanceScale], or null without one.
  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DsDistanceScope>()?.factor;

  /// The factor of the nearest [DsDistanceScale], or 1 without one.
  static double of(BuildContext context) => maybeOf(context) ?? 1;

  @override
  Widget build(BuildContext context) {
    final value = factor ?? factorForWidth(MediaQuery.sizeOf(context).width);
    final theme = Theme.of(context);
    final tokens = dsTokensOf(context);
    // the factor is absolute: a scope inside another one does not multiply
    final base = DsTokens(
      colors: tokens.colors,
      radius: tokens.radius,
      stroke: tokens.stroke,
      breakpoints: tokens.breakpoints,
    );
    final scaled = scaleDsTokens(base, value);

    return _DsDistanceScope(
      factor: value,
      child: Theme(
        data: theme.copyWith(
          extensions: [
            for (final extension in theme.extensions.values)
              if (extension is! DsTokens) extension,
            scaled,
          ],
        ),
        child: child,
      ),
    );
  }
}

class _DsDistanceScope extends InheritedWidget {
  const _DsDistanceScope({required this.factor, required super.child});

  final double factor;

  @override
  bool updateShouldNotify(_DsDistanceScope oldWidget) =>
      oldWidget.factor != factor;
}

/// [tokens] with the space, size and text scaled by [factor]; colors,
/// radius, strokes and breakpoints stay.
DsTokens scaleDsTokens(DsTokens tokens, double factor) {
  if (factor == 1) return tokens;
  final s = tokens.space;
  final z = tokens.size;
  final t = tokens.text;
  TextStyle text(TextStyle style) =>
      style.copyWith(fontSize: style.fontSize! * factor);

  return tokens.copyWith(
    space: DsSpace(
      s1: s.s1 * factor,
      s2: s.s2 * factor,
      s3: s.s3 * factor,
      s4: s.s4 * factor,
      s5: s.s5 * factor,
      s6: s.s6 * factor,
      s7: s.s7 * factor,
    ),
    size: DsSize(
      touchMin: z.touchMin * factor,
      touchDefault: z.touchDefault * factor,
      touchPrimary: z.touchPrimary * factor,
      iconMd: z.iconMd * factor,
      iconLg: z.iconLg * factor,
    ),
    text: DsText(
      hero: text(t.hero),
      title: text(t.title),
      heading: text(t.heading),
      subtitle: text(t.subtitle),
      label: text(t.label),
      buttonLg: text(t.buttonLg),
      body: text(t.body),
      small: text(t.small),
      brandName: text(t.brandName),
    ),
  );
}
