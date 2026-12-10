import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' show Brightness;
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hard colors for the derivation.
const _hard = {
  'amarelo claro': Color(0xFFFFF176),
  'vermelho puro': Color(0xFFFF0000),
  'azul escuro': Color(0xFF0A1F44),
  'cinza': Color(0xFF808080),
  'branco': Color(0xFFFFFFFF),
  'preto': Color(0xFF000000),
  'verde da TRIAL': Color(0xFF1FAD39),
  'coral': Color(0xFFFF6640),
};

void _expectPassesOrExplains(DsDerivedTheme theme) {
  if (theme.canSave) {
    expect(theme.explanation, isNull);
  } else {
    expect(theme.explanation, isNotNull);
    expect(theme.explanation, contains('não pode ser salvo'));
    expect(theme.explanation, contains(':1'));
    // "Adjust by itself" then fixes it.
    const validator = DsContrastValidator();
    expect(
      validator.autoFix(theme.light).report.canSave,
      isTrue,
      reason: theme.explanation,
    );
    expect(
      validator.autoFix(theme.dark).report.canSave,
      isTrue,
      reason: theme.explanation,
    );
  }
}

void main() {
  for (final MapEntry(key: name, value: brand) in _hard.entries) {
    group('derive from $name (${dsColorToHex(brand)})', () {
      final theme = DsThemeDeriver.derive(brand: brand);

      test('passes or explains why not, and auto fix then passes', () {
        _expectPassesOrExplains(theme);
      });

      test('step 3: on-brand is white or #24180f and reads at 4.5:1', () {
        expect(
          theme.light.onBrand,
          anyOf(const Color(0xFFFFFFFF), const Color(0xFF24180F)),
        );
        expect(
          dsContrast(theme.light.onBrand, theme.light.brand),
          greaterThanOrEqualTo(4.5),
        );
        if (theme.brandAdjusted) {
          expect(theme.light.onBrand, const Color(0xFFFFFFFF));
          expect(dsLuminance(theme.light.brand), lessThan(dsLuminance(brand)));
          expect(theme.notes.first, startsWith('A cor principal '));
        }
      });

      test('step 4: brand-strong reads on surface, ground and brand-soft', () {
        for (final bg in [
          theme.light.surface,
          theme.light.ground,
          theme.light.brandSoft,
        ]) {
          expect(
            dsContrast(theme.light.brandStrong, bg),
            greaterThanOrEqualTo(4.5),
          );
        }
      });

      test('the rest of the light rules', () {
        final l = theme.light;
        expect(dsLuminance(l.surface), greaterThan(dsLuminance(l.ground)));
        expect(dsLuminance(l.surfaceAlt), lessThan(dsLuminance(l.ground)));
        expect(l.focus, l.ink);
        for (final bg in [l.ground, l.surfaceAlt]) {
          expect(dsContrast(l.inkMuted, bg), greaterThanOrEqualTo(4.5));
        }
        expect(dsContrast(l.borderStrong, l.ground), greaterThanOrEqualTo(3));
        // State colors are the base's.
        final base = DsThemes.trial.colors;
        expect(l.success, base.success);
        expect(l.warning, base.warning);
        expect(l.danger, base.danger);
        expect(l.infoSoft, base.infoSoft);
        expect(dsContrast(l.onAccent, l.accent), greaterThanOrEqualTo(4.5));
      });

      test('step 7: the dark mode', () {
        final d = theme.dark;
        expect(
          theme.darkReport.failures.map((c) => c.pair.key),
          isNot(contains(anyOf('ink/ground', 'ink-muted/surface-alt'))),
        );
        expect(d.ink, theme.light.ground);
        expect(dsLuminance(d.ground), lessThan(0.05));
        expect(
          dsLuminance(d.brandStrong),
          greaterThanOrEqualTo(dsLuminance(theme.light.brandStrong)),
        );
        expect(d.success, DsThemes.trialDark.colors.success);
        final dark = theme.darkTheme(id: 'acme', name: 'Acme');
        expect(dark.id, 'acme-dark');
        expect(dark.name, 'Acme · escuro');
        expect(dark.brightness, Brightness.dark);
      });

      test('is deterministic', () {
        final again = DsThemeDeriver.derive(brand: brand);
        expect(again.light, theme.light);
        expect(again.dark, theme.dark);
        expect(again.notes, theme.notes);
      });
    });
  }

  test('which brands are adjusted (on-brand fails both ways)', () {
    final adjusted = {
      for (final MapEntry(:key, :value) in _hard.entries)
        if (DsThemeDeriver.derive(brand: value).brandAdjusted)
          key: dsColorToHex(DsThemeDeriver.derive(brand: value).light.brand),
    };
    expect(adjusted, {'vermelho puro': '#ec0000', 'cinza': '#767676'});
  });

  test('light yellow: blocked with the explanation, auto fix darkens it', () {
    final theme = DsThemeDeriver.derive(brand: const Color(0xFFFFF176));
    expect(theme.brandAdjusted, isFalse);
    expect(theme.canSave, isFalse);
    expect(
      theme.explanation,
      contains(
        'A cor principal (brand) sobre o fundo dos painéis (surface) '
        'mede 1,13:1; controle, ícone e foco pedem pelo menos 3:1.',
      ),
    );
  });

  test('dark navy: the dark mode lightens brand and says so', () {
    final theme = DsThemeDeriver.derive(brand: const Color(0xFF0A1F44));
    expect(theme.canSave, isTrue, reason: theme.explanation);
    expect(theme.dark.brand, isNot(theme.light.brand));
    expect(theme.notes.single, startsWith('No modo escuro, a cor principal'));
  });

  test('a dark ground is lightened for the light mode', () {
    final theme = DsThemeDeriver.derive(
      brand: const Color(0xFF1F78B4),
      ground: const Color(0xFF203040),
    );
    expect(theme.groundAdjusted, isTrue);
    expect(
      DsOklch.fromColor(theme.light.ground).lightness,
      closeTo(DsThemeDeriver.minGroundLightness, 0.01),
    );
    expect(theme.notes.single, startsWith('O fundo #203040 era escuro'));
    expect(theme.canSave, isTrue, reason: theme.explanation);
  });

  test('an accent that reads with no text is darkened', () {
    final theme = DsThemeDeriver.derive(
      brand: const Color(0xFF1F78B4),
      accent: const Color(0xFFFF0000),
    );
    expect(theme.accentAdjusted, isTrue);
    expect(theme.light.onAccent, const Color(0xFFFFFFFF));
    expect(theme.notes.single, startsWith('A cor de destaque #ff0000'));
  });

  test('trial-dark of tokens.json is the dark mode derived from trial', () {
    final dark = DsThemeDeriver.deriveDark(DsThemes.trial.colors);
    expect(dark, DsThemes.trialDark.colors);
    final report = const DsContrastValidator().validate(dark);
    expect(report.canSave, isTrue, reason: report.explanation);
    expect(report.exempted.map((c) => c.pair.key), ['on-brand/brand']);
  });

  test('the alpha of the inputs is ignored', () {
    final a = DsThemeDeriver.derive(brand: const Color(0x801F78B4));
    final b = DsThemeDeriver.derive(brand: const Color(0xFF1F78B4));
    expect(a.light, b.light);
    expect(a.brandAdjusted, isFalse);
  });
}
