import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'color_math.dart';
import 'colors.dart';
import 'contrast.dart';
import 'themes.dart';

/// The light and dark tokens derived from the brand colors of a project.
@immutable
class DsDerivedTheme {
  const DsDerivedTheme({
    required this.light,
    required this.dark,
    required this.requestedBrand,
    required this.requestedAccent,
    required this.requestedGround,
    required this.notes,
    required this.lightReport,
    required this.darkReport,
  });

  /// The 25 tokens of the light mode.
  final DsColors light;

  /// The 25 tokens of the dark mode.
  final DsColors dark;

  /// The `brand` asked for.
  final Color requestedBrand;

  /// The `accent` asked for, if any.
  final Color? requestedAccent;

  /// The `ground` asked for, if any.
  final Color? requestedGround;

  /// What the derivation had to change, in pt-BR (empty when nothing).
  final List<String> notes;

  /// Contrast of [light].
  final DsContrastReport lightReport;

  /// Contrast of [dark].
  final DsContrastReport darkReport;

  /// Whether `brand` was darkened so `on-brand` reaches 4.5:1 (step 3).
  bool get brandAdjusted => light.brand != requestedBrand;

  /// Whether `accent` was darkened so `on-accent` reaches 4.5:1.
  bool get accentAdjusted =>
      requestedAccent != null && light.accent != requestedAccent;

  /// Whether `ground` was lightened to stay a light background.
  bool get groundAdjusted =>
      requestedGround != null && light.ground != requestedGround;

  /// Whether both modes pass the contrast validation.
  bool get canSave => lightReport.canSave && darkReport.canSave;

  /// Why it cannot be saved, in pt-BR, or `null` when it can.
  String? get explanation {
    final parts = [
      if (lightReport.explanation case final text?) 'Modo claro. $text',
      if (darkReport.explanation case final text?) 'Modo escuro. $text',
    ];
    return parts.isEmpty ? null : parts.join('\n\n');
  }

  /// The light [DsThemeData], with [id] and [name].
  DsThemeData lightTheme({required String id, required String name}) =>
      DsThemeData(
        id: id,
        name: name,
        brightness: Brightness.light,
        colors: light,
      );

  /// The dark [DsThemeData], as `<id>-dark` and `<name> · escuro`.
  DsThemeData darkTheme({required String id, required String name}) =>
      DsThemeData(
        id: '$id-dark',
        name: '$name · escuro',
        brightness: Brightness.dark,
        colors: dark,
      );
}

/// Derives the 25 tokens of a theme from `brand` and, optionally, `accent`
/// and `ground`. Pure and deterministic: every search moves the OKLCH
/// lightness one [dsLightnessStep] at a time.
///
/// The steps: (1) take the brand hue; (2) keep the requested colors opaque;
/// (3) pick `on-brand` (white or [dsDarkOnColor]) at 4.5:1, darkening `brand`
/// when neither reads; (4) `brand-strong` is `brand` darkened until it reads
/// as text; (5) the backgrounds are neutrals tinted by the brand hue; (6)
/// text and borders reach their minimum on every background; (7) the dark
/// mode ([deriveDark]) keeps the names and inverts the backgrounds.
///
/// What a project does not customize comes from the base: the state colors
/// (`success`, `warning`, `danger`, `info`, the `-soft` and `on-danger`) of
/// [DsThemes.trial] in the light mode and of [DsThemes.trialDark] in the
/// dark mode.
abstract final class DsThemeDeriver {
  /// The state colors of the light mode.
  static final DsColors lightBase = DsThemes.trial.colors;

  /// The state colors of the dark mode.
  static final DsColors darkBase = DsThemes.trialDark.colors;

  static const double _text = 4.5;
  static const double _ui = 3.0;

  /// Lightest `ground` lightness below which a light ground is lightened.
  static const double minGroundLightness = 0.93;

  /// Lowest `surface` lightness: the state colors of the base read on it.
  static const double minSurfaceLightness = 0.97;

  /// Derives both modes.
  static DsDerivedTheme derive({
    required Color brand,
    Color? accent,
    Color? ground,
    List<DsContrastExemption> exemptions = DsContrastExemptions.approved,
  }) {
    final notes = <String>[];
    final light = deriveLight(
      brand: brand,
      accent: accent,
      ground: ground,
      notes: notes,
    );
    final dark = deriveDark(light, notes: notes);
    final validator = DsContrastValidator(exemptions: exemptions);
    return DsDerivedTheme(
      light: light,
      dark: dark,
      requestedBrand: _opaque(brand),
      requestedAccent: accent == null ? null : _opaque(accent),
      requestedGround: ground == null ? null : _opaque(ground),
      notes: List.unmodifiable(notes),
      lightReport: validator.validate(light),
      darkReport: validator.validate(dark),
    );
  }

  /// The light tokens (steps 1 to 6). [notes] receives what had to
  /// change, in pt-BR.
  static DsColors deriveLight({
    required Color brand,
    Color? accent,
    Color? ground,
    List<String>? notes,
  }) {
    final requested = _opaque(brand);
    final hue = DsOklch.fromColor(requested).hue;

    // Step 3: on-brand is white or the dark of the base, whichever reaches
    // 4.5:1; if neither does, brand darkens until white does.
    final (fill, onFill) = _fillAndText(requested);
    if (fill != requested) {
      notes?.add(
        'A cor principal ${dsColorToHex(requested)} não dava '
        'contraste de 4,5:1 nem com texto branco nem com texto escuro; foi '
        'escurecida para ${dsColorToHex(fill)}, com texto branco.',
      );
    }

    // Step 5: the backgrounds, lightly tinted by the brand (or the ground the
    // project chose), surface one step lighter, surface-alt one darker.
    final Color groundColor;
    final DsOklch groundLch;
    if (ground != null) {
      final asked = DsOklch.fromColor(_opaque(ground));
      if (asked.lightness < minGroundLightness) {
        groundLch = asked.copyWith(lightness: minGroundLightness);
        groundColor = groundLch.toColor();
        notes?.add(
          'O fundo ${dsColorToHex(_opaque(ground))} era escuro '
          'demais para o modo claro; foi clareado para '
          '${dsColorToHex(groundColor)}.',
        );
      } else {
        groundLch = asked;
        groundColor = _opaque(ground);
      }
    } else {
      groundLch = DsOklch(0.958, 0.010, hue);
      groundColor = groundLch.toColor();
    }
    final surface = DsOklch(
      (groundLch.lightness + 0.033).clamp(minSurfaceLightness, 0.995),
      groundLch.chroma * 0.3,
      groundLch.hue,
    ).toColor();
    final surfaceAlt = DsOklch(
      groundLch.lightness - 0.046,
      groundLch.chroma * 1.4 + 0.002,
      groundLch.hue,
    ).toColor();

    // Text and borders: dark neutrals of the brand hue.
    final ink = _darkenUntil(DsOklch(0.335, 0.017, hue).toColor(), [
      groundColor,
      surface,
      surfaceAlt,
    ], _text + 2.5);
    final inkMuted = _darkenUntil(DsOklch(0.53, 0.022, hue).toColor(), [
      groundColor,
      surface,
      surfaceAlt,
    ], _text);
    final border = DsOklch(groundLch.lightness - 0.078, 0.017, hue).toColor();
    final borderStrong = _darkenUntil(DsOklch(0.66, 0.028, hue).toColor(), [
      groundColor,
      surface,
    ], _ui);

    // brand-soft: the soft selection background, with ink on it.
    final brandSoft = _darkenUntil(
      DsOklch(0.935, 0.03, hue).toColor(),
      [ink],
      _text + 2.5,
      move: _Move.lighter,
    );

    // Step 4: brand-strong is brand darkened to 4.5:1 on surface, ground and
    // brand-soft (brand itself when it already reads).
    final brandStrong = _darkenUntil(fill, [
      surface,
      groundColor,
      brandSoft,
    ], _text);

    // Accent: the requested one, or the brand hue turned half a circle.
    final Color accentAsked;
    if (accent != null) {
      accentAsked = _opaque(accent);
    } else {
      final lch = DsOklch.fromColor(fill);
      accentAsked = DsOklch(
        0.75,
        lch.chroma.clamp(0.0, 0.14),
        (hue + 180) % 360,
      ).toColor();
    }
    final (accentFill, onAccent) = _fillAndText(accentAsked);
    if (accent != null && accentFill != accentAsked) {
      notes?.add(
        'A cor de destaque ${dsColorToHex(accentAsked)} não dava '
        'contraste de 4,5:1 com texto; foi escurecida para '
        '${dsColorToHex(accentFill)}.',
      );
    }

    final base = lightBase;
    return DsColors(
      ground: groundColor,
      surface: surface,
      surfaceAlt: surfaceAlt,
      surfaceInverse: ink,
      onInverse: surface,
      ink: ink,
      inkMuted: inkMuted,
      border: border,
      borderStrong: borderStrong,
      brand: fill,
      onBrand: onFill,
      brandStrong: brandStrong,
      brandSoft: brandSoft,
      accent: accentFill,
      onAccent: onAccent,
      success: base.success,
      successSoft: base.successSoft,
      warning: base.warning,
      warningSoft: base.warningSoft,
      danger: base.danger,
      onDanger: base.onDanger,
      dangerSoft: base.dangerSoft,
      info: base.info,
      infoSoft: base.infoSoft,
      focus: ink,
    );
  }

  /// The dark tokens of [light] (step 7): same names; `brand`,
  /// `on-brand`, `accent` and `on-accent` stay, `brand-strong` lightens, the
  /// light `ground` becomes `ink` and the backgrounds become dark neutrals of
  /// the brand hue.
  static DsColors deriveDark(DsColors light, {List<String>? notes}) {
    final hue = DsOklch.fromColor(light.brand).hue;
    final ground = DsOklch(0.204, 0.008, hue).toColor();
    final surface = DsOklch(0.248, 0.010, hue).toColor();
    final surfaceAlt = DsOklch(0.295, 0.013, hue).toColor();
    final backgrounds = [ground, surface, surfaceAlt];

    final ink = _lightenUntil(light.ground, backgrounds, _text + 2.5);
    final inkMuted = _lightenUntil(
      DsOklch(0.78, 0.035, hue).toColor(),
      backgrounds,
      _text,
    );
    final border = DsOklch(0.34, 0.014, hue).toColor();
    final borderStrong = _lightenUntil(DsOklch(0.6, 0.032, hue).toColor(), [
      ground,
      surface,
    ], _ui);
    final brandSoft = DsOklch(0.312, 0.06, hue).toColor();
    final brandStrong = _lightenUntil(light.brand, [
      surface,
      ground,
      brandSoft,
    ], _text);

    // brand usually stays; a dark brand lightens until it stands out of the
    // surface (3:1) with a text color that still reads on it.
    var brand = light.brand;
    var onBrand = light.onBrand;
    if (dsContrast(brand, surface) < _ui) {
      final lighter = dsSearchLightness(
        brand,
        darker: false,
        accept: (c) =>
            dsContrast(c, surface) >= _ui &&
            dsContrast(dsPickOnColor(c, current: onBrand), c) >= _text,
      );
      if (lighter != null) {
        notes?.add(
          'No modo escuro, a cor principal '
          '${dsColorToHex(brand)} sumia no fundo; foi clareada para '
          '${dsColorToHex(lighter)}.',
        );
        onBrand = dsPickOnColor(lighter, current: onBrand);
        brand = lighter;
      }
    }

    final base = darkBase;
    return DsColors(
      ground: ground,
      surface: surface,
      surfaceAlt: surfaceAlt,
      surfaceInverse: ink,
      onInverse: light.ink,
      ink: ink,
      inkMuted: inkMuted,
      border: border,
      borderStrong: borderStrong,
      brand: brand,
      onBrand: onBrand,
      brandStrong: brandStrong,
      brandSoft: brandSoft,
      accent: light.accent,
      onAccent: light.onAccent,
      success: base.success,
      successSoft: base.successSoft,
      warning: base.warning,
      warningSoft: base.warningSoft,
      danger: base.danger,
      onDanger: base.onDanger,
      dangerSoft: base.dangerSoft,
      info: base.info,
      infoSoft: base.infoSoft,
      focus: ink,
    );
  }

  /// [fill] and its text color (step 3): white or
  /// [dsDarkOnColor], whichever reaches 4.5:1 with more margin; if neither
  /// does, [fill] darkens until white does.
  static (Color, Color) _fillAndText(Color fill) {
    final text = dsPickOnColor(fill);
    if (dsContrast(text, fill) >= _text) return (fill, text);
    final darker = dsSearchLightness(
      fill,
      darker: true,
      accept: (c) => dsContrast(dsLightOnColor, c) >= _text,
    )!;
    return (darker, dsLightOnColor);
  }

  static Color _darkenUntil(
    Color color,
    List<Color> backgrounds,
    double min, {
    _Move move = _Move.darker,
  }) {
    return dsSearchLightness(
          color,
          darker: move == _Move.darker,
          accept: (c) => backgrounds.every((bg) => dsContrast(c, bg) >= min),
        ) ??
        (move == _Move.darker
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF));
  }

  static Color _lightenUntil(
    Color color,
    List<Color> backgrounds,
    double min,
  ) => _darkenUntil(color, backgrounds, min, move: _Move.lighter);

  static Color _opaque(Color color) =>
      Color(0xFF000000 | (color.toARGB32() & 0xFFFFFF));
}

enum _Move { darker, lighter }
