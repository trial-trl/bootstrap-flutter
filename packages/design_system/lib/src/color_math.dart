import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Relative luminance of [color], WCAG 2.2 (sRGB, alpha ignored).
double dsLuminance(Color color) {
  return 0.2126 * _toLinear(color.r) +
      0.7152 * _toLinear(color.g) +
      0.0722 * _toLinear(color.b);
}

/// Contrast ratio between [a] and [b], WCAG 2.2: (L1 + 0.05) / (L2 + 0.05).
double dsContrast(Color a, Color b) {
  final la = dsLuminance(a);
  final lb = dsLuminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// `#rrggbb` (lowercase) of [color], alpha ignored.
String dsColorToHex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

/// The opaque color of `#rrggbb` (the `#` is optional).
///
/// Throws a [FormatException] on anything else.
Color dsColorFromHex(String hex) {
  final match = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(hex);
  if (match == null) {
    throw FormatException('Expected a #rrggbb color', hex);
  }
  return Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}

double _toLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _toGamma(double c) => c <= 0.0031308
    ? 12.92 * c
    : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;

double _cbrt(double x) =>
    x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();

/// A color in OKLCH (Björn Ottosson's Oklab in polar form).
///
/// The theme derivation moves colors along [lightness] keeping the hue, which
/// OKLCH does with far less hue drift than HSL. Every conversion back to sRGB
/// goes through [toColor], which maps out-of-gamut colors by reducing the
/// chroma and rounds to 8 bits per channel, so the result is deterministic.
@immutable
class DsOklch {
  const DsOklch(this.lightness, this.chroma, this.hue);

  /// The OKLCH of [color].
  factory DsOklch.fromColor(Color color) {
    final r = _toLinear(color.r);
    final g = _toLinear(color.g);
    final b = _toLinear(color.b);
    final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    final lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s;
    final a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    final bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    final chroma = math.sqrt(a * a + bb * bb);
    var hue = math.atan2(bb, a) * 180 / math.pi;
    if (hue < 0) hue += 360;
    return DsOklch(lightness, chroma, chroma < 1e-4 ? 0 : hue);
  }

  /// Perceptual lightness, 0 (black) to 1 (white).
  final double lightness;

  /// Chroma, 0 (gray) to about 0.37.
  final double chroma;

  /// Hue angle in degrees, 0 to 360.
  final double hue;

  DsOklch copyWith({double? lightness, double? chroma, double? hue}) => DsOklch(
    lightness ?? this.lightness,
    chroma ?? this.chroma,
    hue ?? this.hue,
  );

  /// Linear sRGB channels of this color, possibly outside 0..1.
  List<double> _linearRgb(double chroma) {
    final h = hue * math.pi / 180;
    final a = chroma * math.cos(h);
    final b = chroma * math.sin(h);
    final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
    final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
    final s = math.pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3);
    return [
      4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
      -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
      -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
    ];
  }

  static bool _inGamut(List<double> rgb) =>
      rgb.every((c) => c >= -1e-6 && c <= 1 + 1e-6);

  /// The opaque sRGB color, 8 bits per channel.
  ///
  /// [lightness] is clamped to 0..1; out of gamut, the chroma drops (binary
  /// search, 24 steps) until the color fits, keeping lightness and hue.
  Color toColor() {
    final clamped = copyWith(lightness: lightness.clamp(0.0, 1.0));
    var rgb = clamped._linearRgb(chroma);
    if (!_inGamut(rgb)) {
      var low = 0.0;
      var high = chroma;
      for (var i = 0; i < 24; i++) {
        final mid = (low + high) / 2;
        if (_inGamut(clamped._linearRgb(mid))) {
          low = mid;
        } else {
          high = mid;
        }
      }
      rgb = clamped._linearRgb(low);
    }
    int channel(double c) => (_toGamma(c.clamp(0.0, 1.0)) * 255).round();
    return Color.fromARGB(
      255,
      channel(rgb[0]),
      channel(rgb[1]),
      channel(rgb[2]),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DsOklch &&
      other.lightness == lightness &&
      other.chroma == chroma &&
      other.hue == hue;

  @override
  int get hashCode => Object.hash(lightness, chroma, hue);

  @override
  String toString() =>
      'DsOklch(${lightness.toStringAsFixed(3)}, '
      '${chroma.toStringAsFixed(3)}, ${hue.toStringAsFixed(1)})';
}

/// The size of one lightness step (OKLCH) of every search in this package.
const double dsLightnessStep = 0.005;

/// Moves [color] in OKLCH lightness, keeping hue and (where it fits) chroma,
/// one [dsLightnessStep] at a time, until [accept] holds or lightness reaches
/// 0 or 1. [darker] picks the direction.
///
/// Returns the first color (8 bits) that passes, or `null` when none does.
/// The first candidate is [color] itself.
Color? dsSearchLightness(
  Color color, {
  required bool darker,
  required bool Function(Color candidate) accept,
}) {
  if (accept(color)) return color;
  final start = DsOklch.fromColor(color);
  final steps =
      ((darker ? start.lightness : 1 - start.lightness) / dsLightnessStep)
          .ceil();
  for (var i = 1; i <= steps; i++) {
    final l = start.lightness + (darker ? -i : i) * dsLightnessStep;
    final candidate = start.copyWith(lightness: l).toColor();
    if (accept(candidate)) return candidate;
  }
  return null;
}

/// Formats a contrast ratio the pt-BR way (`4,51:1`), never rounding a
/// failing ratio up to [min] (4.497 against 4.5 shows `4,49:1`).
String dsFormatRatio(double ratio, {double? min}) {
  var shown = (ratio * 100).round() / 100;
  if (min != null && ratio < min && shown >= min) {
    shown = (ratio * 100).floor() / 100;
  }
  final text = shown.toStringAsFixed(2).replaceAll('.', ',');
  return '$text:1';
}
