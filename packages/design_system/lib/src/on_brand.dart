import 'package:flutter/painting.dart';

import 'ds_tokens.dart';

/// The WCAG contrast ratio between [a] and [b] (1 to 21).
double dsContrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

/// Text on `brand` (`on-brand`): the selected tab or option, the primary
/// button.
///
/// When `on-brand` is below 4.5:1 on `brand` (the `trial` theme, 2.96:1, a
/// decision of the brand), the design system allows it only in labels of
/// 19px bold or larger: [labelOf] then gives `button-lg` (20px bold).
abstract final class DsOnBrand {
  /// Whether `on-brand` on `brand` needs large text (below 4.5:1).
  static bool needsLargeText(DsTokens tokens) =>
      dsContrastRatio(tokens.colors.onBrand, tokens.colors.brand) < 4.5;

  /// [base], or `button-lg` (20px bold, keeping the figures of [base]) when
  /// [needsLargeText]. Use it on every item of a group (all the tabs, all
  /// the options), so the selection does not change the layout.
  static TextStyle labelOf(DsTokens tokens, TextStyle base) {
    if (!needsLargeText(tokens)) return base;
    return tokens.text.buttonLg.copyWith(fontFeatures: base.fontFeatures);
  }
}
