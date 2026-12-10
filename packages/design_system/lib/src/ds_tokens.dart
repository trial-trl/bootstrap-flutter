import 'package:flutter/material.dart';

import 'colors.dart';
import 'scales.dart';
import 'text.dart';
import 'themes.dart';
import 'tokens.g.dart';

/// Every token of the design system that the Material [ColorScheme] and
/// [TextTheme] do not carry, as a [ThemeExtension].
///
/// Screens read it with `context.ds`: `context.ds.colors.brandStrong`,
/// `context.ds.space.s4`, `context.ds.text.hero`.
@immutable
class DsTokens extends ThemeExtension<DsTokens> {
  const DsTokens({
    required this.colors,
    this.space = dsSpace,
    this.radius = dsRadius,
    this.size = dsSize,
    this.stroke = dsStroke,
    this.breakpoints = dsBreakpoints,
    this.text = dsText,
  });

  /// The tokens of [theme].
  factory DsTokens.of(DsThemeData theme) => DsTokens(colors: theme.colors);

  /// The 25 semantic colors of the active theme.
  final DsColors colors;

  /// `space-*`.
  final DsSpace space;

  /// `radius-*`.
  final DsRadius radius;

  /// `touch-*`, `icon-*`.
  final DsSize size;

  /// `border-*`, `focus-ring`, `focus-offset`.
  final DsStroke stroke;

  /// `bp-*`.
  final DsBreakpoints breakpoints;

  /// The text roles.
  final DsText text;

  @override
  DsTokens copyWith({
    DsColors? colors,
    DsSpace? space,
    DsRadius? radius,
    DsSize? size,
    DsStroke? stroke,
    DsBreakpoints? breakpoints,
    DsText? text,
  }) {
    return DsTokens(
      colors: colors ?? this.colors,
      space: space ?? this.space,
      radius: radius ?? this.radius,
      size: size ?? this.size,
      stroke: stroke ?? this.stroke,
      breakpoints: breakpoints ?? this.breakpoints,
      text: text ?? this.text,
    );
  }

  @override
  DsTokens lerp(covariant ThemeExtension<DsTokens>? other, double t) {
    if (other is! DsTokens) return this;
    return DsTokens(
      colors: DsColors.lerp(colors, other.colors, t),
      space: DsSpace.lerp(space, other.space, t),
      radius: DsRadius.lerp(radius, other.radius, t),
      size: DsSize.lerp(size, other.size, t),
      stroke: DsStroke.lerp(stroke, other.stroke, t),
      breakpoints: DsBreakpoints.lerp(breakpoints, other.breakpoints, t),
      text: DsText.lerp(text, other.text, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DsTokens &&
      other.colors == colors &&
      other.space == space &&
      other.radius == radius &&
      other.size == size &&
      other.stroke == stroke &&
      other.breakpoints == breakpoints &&
      other.text == text;

  @override
  int get hashCode =>
      Object.hash(colors, space, radius, size, stroke, breakpoints, text);
}

/// `context.ds`: the [DsTokens] of the nearest [Theme].
extension DsTokensContext on BuildContext {
  /// The design system tokens. Throws when the theme was not built by
  /// `buildDsTheme` (or has no [DsTokens] extension).
  DsTokens get ds {
    final tokens = Theme.of(this).extension<DsTokens>();
    assert(tokens != null, 'The theme has no DsTokens; use buildDsTheme.');
    return tokens!;
  }
}

/// Width class of the available width (`bp-*`), never of the device type.
enum DsBreakpoint {
  /// Up to 599: phone in portrait.
  compact,

  /// 600 to 839: tablet in portrait.
  medium,

  /// 840 to 1199: tablet in landscape.
  expanded,

  /// 1200 or more: desktop monitor.
  large;

  /// The class of [width], with the limits of [breakpoints].
  static DsBreakpoint forWidth(
    double width, [
    DsBreakpoints breakpoints = dsBreakpoints,
  ]) {
    if (width >= breakpoints.large) return large;
    if (width >= breakpoints.expanded) return expanded;
    if (width >= breakpoints.medium) return medium;
    return compact;
  }

  /// The class of the window width. Inside a split panel, prefer
  /// [forWidth] with the constraints of a [LayoutBuilder].
  static DsBreakpoint of(BuildContext context) {
    final tokens = Theme.of(context).extension<DsTokens>();
    return forWidth(
      MediaQuery.sizeOf(context).width,
      tokens?.breakpoints ?? dsBreakpoints,
    );
  }

  /// Whether this class is at least [other] (`bp >= DsBreakpoint.medium`).
  bool operator >=(DsBreakpoint other) => index >= other.index;

  /// Whether this class is below [other].
  bool operator <(DsBreakpoint other) => index < other.index;
}
