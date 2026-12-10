import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

double _lerp(double a, double b, double t) => lerpDouble(a, b, t)!;

/// Spacing scale (`spacing.tokens`): `space-1` … `space-7` → [s1] … [s7].
@immutable
class DsSpace {
  const DsSpace({
    required this.s1,
    required this.s2,
    required this.s3,
    required this.s4,
    required this.s5,
    required this.s6,
    required this.s7,
  });

  /// `space-1` (4): icon and label; lines of the same block.
  final double s1;

  /// `space-2` (8): minimum gap between two touch targets.
  final double s2;

  /// `space-3` (12): grid gap, buttons in a row.
  final double s3;

  /// `space-4` (16): card, field and list line padding; phone margin.
  final double s4;

  /// `space-5` (24): panel and dialog padding; tablet and monitor margin.
  final double s5;

  /// `space-6` (32): between sections.
  final double s6;

  /// `space-7` (48): empty states and entry screens.
  final double s7;

  List<double> get _values => [s1, s2, s3, s4, s5, s6, s7];

  DsSpace copyWith({
    double? s1,
    double? s2,
    double? s3,
    double? s4,
    double? s5,
    double? s6,
    double? s7,
  }) => DsSpace(
    s1: s1 ?? this.s1,
    s2: s2 ?? this.s2,
    s3: s3 ?? this.s3,
    s4: s4 ?? this.s4,
    s5: s5 ?? this.s5,
    s6: s6 ?? this.s6,
    s7: s7 ?? this.s7,
  );

  static DsSpace lerp(DsSpace a, DsSpace b, double t) => DsSpace(
    s1: _lerp(a.s1, b.s1, t),
    s2: _lerp(a.s2, b.s2, t),
    s3: _lerp(a.s3, b.s3, t),
    s4: _lerp(a.s4, b.s4, t),
    s5: _lerp(a.s5, b.s5, t),
    s6: _lerp(a.s6, b.s6, t),
    s7: _lerp(a.s7, b.s7, t),
  );

  @override
  bool operator ==(Object other) =>
      other is DsSpace && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}

/// Corner radii (`radius.tokens`): `radius-sm` … `radius-full`.
@immutable
class DsRadius {
  const DsRadius({
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.full,
  });

  /// `radius-sm` (8): chips and tooltips.
  final double sm;

  /// `radius-md` (12): buttons, fields, stepper, selectable options.
  final double md;

  /// `radius-lg` (16): cards and panels.
  final double lg;

  /// `radius-xl` (24): dialogs and bottom sheets.
  final double xl;

  /// `radius-full` (999): only status badges and counters.
  final double full;

  List<double> get _values => [sm, md, lg, xl, full];

  DsRadius copyWith({
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? full,
  }) => DsRadius(
    sm: sm ?? this.sm,
    md: md ?? this.md,
    lg: lg ?? this.lg,
    xl: xl ?? this.xl,
    full: full ?? this.full,
  );

  static DsRadius lerp(DsRadius a, DsRadius b, double t) => DsRadius(
    sm: _lerp(a.sm, b.sm, t),
    md: _lerp(a.md, b.md, t),
    lg: _lerp(a.lg, b.lg, t),
    xl: _lerp(a.xl, b.xl, t),
    full: _lerp(a.full, b.full, t),
  );

  @override
  bool operator ==(Object other) =>
      other is DsRadius && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}

/// Touch targets and fixed interface sizes (`size.tokens`), in logical px.
@immutable
class DsSize {
  const DsSize({
    required this.touchMin,
    required this.touchDefault,
    required this.touchPrimary,
    required this.iconMd,
    required this.iconLg,
  });

  /// `touch-min` (48): smallest touch target (icon button, stepper, tabs).
  final double touchMin;

  /// `touch-default` (56): medium button and fields.
  final double touchDefault;

  /// `touch-primary` (64): large button, the primary action.
  final double touchPrimary;

  /// `icon-md` (24): default icon.
  final double iconMd;

  /// `icon-lg` (32): small empty state.
  final double iconLg;

  List<double> get _values => [
    touchMin,
    touchDefault,
    touchPrimary,
    iconMd,
    iconLg,
  ];

  DsSize copyWith({
    double? touchMin,
    double? touchDefault,
    double? touchPrimary,
    double? iconMd,
    double? iconLg,
  }) => DsSize(
    touchMin: touchMin ?? this.touchMin,
    touchDefault: touchDefault ?? this.touchDefault,
    touchPrimary: touchPrimary ?? this.touchPrimary,
    iconMd: iconMd ?? this.iconMd,
    iconLg: iconLg ?? this.iconLg,
  );

  static DsSize lerp(DsSize a, DsSize b, double t) => DsSize(
    touchMin: _lerp(a.touchMin, b.touchMin, t),
    touchDefault: _lerp(a.touchDefault, b.touchDefault, t),
    touchPrimary: _lerp(a.touchPrimary, b.touchPrimary, t),
    iconMd: _lerp(a.iconMd, b.iconMd, t),
    iconLg: _lerp(a.iconLg, b.iconLg, t),
  );

  @override
  bool operator ==(Object other) =>
      other is DsSize && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}

/// Stroke widths (`stroke.tokens`).
@immutable
class DsStroke {
  const DsStroke({
    required this.hairline,
    required this.control,
    required this.focusRing,
    required this.focusOffset,
  });

  /// `border-hairline` (1): dividers in `border`.
  final double hairline;

  /// `border-control` (2): control borders in `border-strong`.
  final double control;

  /// `focus-ring` (3): focus ring width, in `focus`.
  final double focusRing;

  /// `focus-offset` (2): gap between the control and its focus ring.
  final double focusOffset;

  List<double> get _values => [hairline, control, focusRing, focusOffset];

  DsStroke copyWith({
    double? hairline,
    double? control,
    double? focusRing,
    double? focusOffset,
  }) => DsStroke(
    hairline: hairline ?? this.hairline,
    control: control ?? this.control,
    focusRing: focusRing ?? this.focusRing,
    focusOffset: focusOffset ?? this.focusOffset,
  );

  static DsStroke lerp(DsStroke a, DsStroke b, double t) => DsStroke(
    hairline: _lerp(a.hairline, b.hairline, t),
    control: _lerp(a.control, b.control, t),
    focusRing: _lerp(a.focusRing, b.focusRing, t),
    focusOffset: _lerp(a.focusOffset, b.focusOffset, t),
  );

  @override
  bool operator ==(Object other) =>
      other is DsStroke && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}

/// Lower bounds of the width classes (`breakpoint.tokens`), in logical px.
@immutable
class DsBreakpoints {
  const DsBreakpoints({
    required this.compact,
    required this.medium,
    required this.expanded,
    required this.large,
  });

  /// `bp-compact` (0): up to 599, phone in portrait.
  final double compact;

  /// `bp-medium` (600): 600 to 839, tablet in portrait.
  final double medium;

  /// `bp-expanded` (840): 840 to 1199, tablet in landscape.
  final double expanded;

  /// `bp-large` (1200): 1200 or more, desktop monitor.
  final double large;

  List<double> get _values => [compact, medium, expanded, large];

  DsBreakpoints copyWith({
    double? compact,
    double? medium,
    double? expanded,
    double? large,
  }) => DsBreakpoints(
    compact: compact ?? this.compact,
    medium: medium ?? this.medium,
    expanded: expanded ?? this.expanded,
    large: large ?? this.large,
  );

  static DsBreakpoints lerp(DsBreakpoints a, DsBreakpoints b, double t) =>
      DsBreakpoints(
        compact: _lerp(a.compact, b.compact, t),
        medium: _lerp(a.medium, b.medium, t),
        expanded: _lerp(a.expanded, b.expanded, t),
        large: _lerp(a.large, b.large, t),
      );

  @override
  bool operator ==(Object other) =>
      other is DsBreakpoints && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}
