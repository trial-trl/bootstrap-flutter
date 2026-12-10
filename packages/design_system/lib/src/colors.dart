import 'package:flutter/painting.dart';
import 'package:flutter/foundation.dart';

/// The 25 semantic color tokens of a theme (`color.tokens` in tokens.json).
///
/// Screens only use these names; a theme changes values, never names.
@immutable
class DsColors {
  const DsColors({
    required this.ground,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceInverse,
    required this.onInverse,
    required this.ink,
    required this.inkMuted,
    required this.border,
    required this.borderStrong,
    required this.brand,
    required this.onBrand,
    required this.brandStrong,
    required this.brandSoft,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.onDanger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.focus,
  });

  /// `ground`: screen background, behind the panels.
  final Color ground;

  /// `surface`: panels, cards, fields and dialogs.
  final Color surface;

  /// `surface-alt`: bands and grouped areas inside a surface.
  final Color surfaceAlt;

  /// `surface-inverse`: inverted panel (neutral feedback, snackbar, tooltip).
  final Color surfaceInverse;

  /// `on-inverse`: text and icons on [surfaceInverse].
  final Color onInverse;

  /// `ink`: every main text, title and value.
  final Color ink;

  /// `ink-muted`: secondary text (descriptions, metadata, field labels).
  final Color inkMuted;

  /// `border`: decorative dividers only, never a control border.
  final Color border;

  /// `border-strong`: border of fields and controls (≥3:1).
  final Color borderStrong;

  /// `brand`: fill of the primary action and of selected options.
  final Color brand;

  /// `on-brand`: text and icons on [brand].
  final Color onBrand;

  /// `brand-strong`: the brand color as text (links, active tab).
  final Color brandStrong;

  /// `brand-soft`: soft selection background.
  final Color brandSoft;

  /// `accent`: second identity color (badges, charts); never text.
  final Color accent;

  /// `on-accent`: text and icons on [accent].
  final Color onAccent;

  /// `success`: text and icon of success.
  final Color success;

  /// `success-soft`: background of the success state.
  final Color successSoft;

  /// `warning`: text and icon of attention.
  final Color warning;

  /// `warning-soft`: background of the attention state.
  final Color warningSoft;

  /// `danger`: text and icon of error; fill of the danger button.
  final Color danger;

  /// `on-danger`: text on [danger] used as a fill.
  final Color onDanger;

  /// `danger-soft`: background of the error state.
  final Color dangerSoft;

  /// `info`: in-progress neutral states (waiting, syncing).
  final Color info;

  /// `info-soft`: background of the informative state.
  final Color infoSoft;

  /// `focus`: focus ring of every control.
  final Color focus;

  /// Every token by its design system name, in tokens.json order.
  Map<String, Color> toMap() => {
    'ground': ground,
    'surface': surface,
    'surface-alt': surfaceAlt,
    'surface-inverse': surfaceInverse,
    'on-inverse': onInverse,
    'ink': ink,
    'ink-muted': inkMuted,
    'border': border,
    'border-strong': borderStrong,
    'brand': brand,
    'on-brand': onBrand,
    'brand-strong': brandStrong,
    'brand-soft': brandSoft,
    'accent': accent,
    'on-accent': onAccent,
    'success': success,
    'success-soft': successSoft,
    'warning': warning,
    'warning-soft': warningSoft,
    'danger': danger,
    'on-danger': onDanger,
    'danger-soft': dangerSoft,
    'info': info,
    'info-soft': infoSoft,
    'focus': focus,
  };

  DsColors copyWith({
    Color? ground,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceInverse,
    Color? onInverse,
    Color? ink,
    Color? inkMuted,
    Color? border,
    Color? borderStrong,
    Color? brand,
    Color? onBrand,
    Color? brandStrong,
    Color? brandSoft,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? onDanger,
    Color? dangerSoft,
    Color? info,
    Color? infoSoft,
    Color? focus,
  }) {
    return DsColors(
      ground: ground ?? this.ground,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceInverse: surfaceInverse ?? this.surfaceInverse,
      onInverse: onInverse ?? this.onInverse,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      brandStrong: brandStrong ?? this.brandStrong,
      brandSoft: brandSoft ?? this.brandSoft,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      focus: focus ?? this.focus,
    );
  }

  /// Linear interpolation, used by theme animations.
  static DsColors lerp(DsColors a, DsColors b, double t) {
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return DsColors(
      ground: mix(a.ground, b.ground),
      surface: mix(a.surface, b.surface),
      surfaceAlt: mix(a.surfaceAlt, b.surfaceAlt),
      surfaceInverse: mix(a.surfaceInverse, b.surfaceInverse),
      onInverse: mix(a.onInverse, b.onInverse),
      ink: mix(a.ink, b.ink),
      inkMuted: mix(a.inkMuted, b.inkMuted),
      border: mix(a.border, b.border),
      borderStrong: mix(a.borderStrong, b.borderStrong),
      brand: mix(a.brand, b.brand),
      onBrand: mix(a.onBrand, b.onBrand),
      brandStrong: mix(a.brandStrong, b.brandStrong),
      brandSoft: mix(a.brandSoft, b.brandSoft),
      accent: mix(a.accent, b.accent),
      onAccent: mix(a.onAccent, b.onAccent),
      success: mix(a.success, b.success),
      successSoft: mix(a.successSoft, b.successSoft),
      warning: mix(a.warning, b.warning),
      warningSoft: mix(a.warningSoft, b.warningSoft),
      danger: mix(a.danger, b.danger),
      onDanger: mix(a.onDanger, b.onDanger),
      dangerSoft: mix(a.dangerSoft, b.dangerSoft),
      info: mix(a.info, b.info),
      infoSoft: mix(a.infoSoft, b.infoSoft),
      focus: mix(a.focus, b.focus),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DsColors && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => Object.hashAll(toMap().values);
}
