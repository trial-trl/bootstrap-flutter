import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Relative luminance, WCAG 2.2 (sRGB).
double luminance(Color color) {
  double channel(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

/// Contrast ratio, WCAG 2.2: (L1 + 0.05) / (L2 + 0.05).
double contrast(Color a, Color b) {
  final la = luminance(a);
  final lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Text on background: 4.5:1 (WCAG 1.4.3, AA).
const textMin = 4.5;

/// Control borders, icons and focus: 3:1 (WCAG 1.4.11).
const uiMin = 3.0;

/// Pairs named in the `usage` of tokens.json, as (foreground, background).
const textPairs = [
  // ink: "sobre ground, surface, surface-alt e brand-soft"
  ('ink', 'ground'),
  ('ink', 'surface'),
  ('ink', 'surface-alt'),
  ('ink', 'brand-soft'),
  // ink-muted: "sobre ground, surface e surface-alt"
  ('ink-muted', 'ground'),
  ('ink-muted', 'surface'),
  ('ink-muted', 'surface-alt'),
  // on-inverse: "texto e ícones sobre surface-inverse"
  ('on-inverse', 'surface-inverse'),
  // on-brand: "texto e ícones sobre brand"
  ('on-brand', 'brand'),
  // brand-strong: "sobre surface, ground e brand-soft"
  ('brand-strong', 'surface'),
  ('brand-strong', 'ground'),
  ('brand-strong', 'brand-soft'),
  // on-accent: "texto e ícones sobre accent"
  ('on-accent', 'accent'),
  // success, warning, danger: "sobre surface e <estado>-soft"
  ('success', 'surface'),
  ('success', 'success-soft'),
  ('warning', 'surface'),
  ('warning', 'warning-soft'),
  ('danger', 'surface'),
  ('danger', 'danger-soft'),
  // on-danger: "texto sobre danger usado como preenchimento"
  ('on-danger', 'danger'),
  // info-soft: "com texto em info"
  ('info', 'info-soft'),
];

const uiPairs = [
  // border-strong: "≥3:1 sobre surface e ground"
  ('border-strong', 'surface'),
  ('border-strong', 'ground'),
  // focus: "cai sobre surface ou ground"
  ('focus', 'surface'),
  ('focus', 'ground'),
  // brand is the fill of the primary button, a graphical object next to the
  // surface
  ('brand', 'surface'),
];

/// Approved exceptions: `theme/foreground/background` → reason.
const approved = {
  'trial/on-brand/brand':
      'Branco sobre o verde da TRIAL (2,96:1) por decisão da marca; só em '
      'rótulos de 19px bold ou maiores (button-lg).',
  'trial/brand/surface':
      'Verde #1fad39 sobre o branco (2,96:1): preenchimento de controle com '
      'rótulo; brand nunca é texto nem o único limite de um controle.',
  'trial-dark/on-brand/brand':
      'O mesmo branco sobre o mesmo verde no modo escuro (2,96:1).',
};

void main() {
  test('WCAG formula: black on white is 21:1, white on white 1:1', () {
    expect(
      contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 1e-9),
    );
    expect(
      contrast(const Color(0xFFFFFFFF), const Color(0xFFFFFFFF)),
      closeTo(1, 1e-9),
    );
  });

  for (final theme in DsThemes.all) {
    final colors = theme.colors.toMap();
    group('contrast in ${theme.id}', () {
      void check(List<(String, String)> pairs, double min) {
        for (final (fg, bg) in pairs) {
          final key = '${theme.id}/$fg/$bg';
          final ratio = contrast(colors[fg]!, colors[bg]!);
          final label = '$fg on $bg ${ratio.toStringAsFixed(2)}:1';
          if (approved.containsKey(key)) {
            test('$label (exception: ${approved[key]})', () {
              expect(
                ratio,
                lessThan(min),
                reason: 'exception no longer needed',
              );
            });
          } else {
            test('$label >= $min', () {
              expect(ratio, greaterThanOrEqualTo(min));
            });
          }
        }
      }

      check(textPairs, textMin);
      check(uiPairs, uiMin);
    });
  }

  test('approved exceptions keep the measured ratios', () {
    expect(
      contrast(DsThemes.trial.colors.onBrand, DsThemes.trial.colors.brand),
      closeTo(2.96, 0.005),
    );
    expect(
      contrast(DsThemes.trial.colors.brand, DsThemes.trial.colors.surface),
      closeTo(2.96, 0.005),
    );
  });

  test('on-brand in trial only fits button-lg (19px bold or more)', () {
    final style = dsText.buttonLg;
    expect(style.fontSize, greaterThanOrEqualTo(19));
    expect(style.fontWeight!.value, greaterThanOrEqualTo(700));
  });
}
