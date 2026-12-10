import 'package:flutter/foundation.dart';

import 'colors.dart';
import 'tokens.g.dart';

/// A theme: the 25 semantic color tokens with its own values.
@immutable
class DsThemeData {
  const DsThemeData({
    required this.id,
    required this.name,
    required this.brightness,
    required this.colors,
  });

  /// Stable theme id (`trial`, `trial-dark`...).
  final String id;

  /// Display name of the theme.
  final String name;

  /// Light or dark, from the luminance of `ground`.
  final Brightness brightness;

  /// The semantic colors.
  final DsColors colors;

  @override
  bool operator ==(Object other) =>
      other is DsThemeData &&
      other.id == id &&
      other.name == name &&
      other.brightness == brightness &&
      other.colors == colors;

  @override
  int get hashCode => Object.hash(id, name, brightness, colors);

  @override
  String toString() => 'DsThemeData($id)';
}

/// The themes of tokens.json.
abstract final class DsThemes {
  /// `trial`: the neutral base with the TRIAL green, the default theme.
  static const DsThemeData trial = dsThemeTrial;

  /// `trial-dark`: the dark mode of [trial].
  static const DsThemeData trialDark = dsThemeTrialDark;

  /// The default theme.
  static const DsThemeData fallback = trial;

  /// Every theme, in tokens.json order.
  static const List<DsThemeData> all = [trial, trialDark];

  /// The theme with [id], or [fallback] when it is unknown.
  static DsThemeData byId(String? id) =>
      all.firstWhere((theme) => theme.id == id, orElse: () => fallback);
}
