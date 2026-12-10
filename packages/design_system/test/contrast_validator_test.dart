import 'package:design_system/design_system.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = DsContrastValidator();

  test('the pairs of the usage: 21 text (4.5:1) and 5 control (3:1)', () {
    final text = dsContrastPairs.where((p) => p.kind == DsContrastKind.text);
    final ui = dsContrastPairs.where((p) => p.kind == DsContrastKind.ui);
    expect(text.length, 21);
    expect(ui.length, 5);
    expect(text.every((p) => p.min == 4.5), isTrue);
    expect(ui.every((p) => p.min == 3.0), isTrue);
    expect(ui.map((p) => p.foreground).toSet(), {
      'border-strong',
      'focus',
      'brand',
    });
    // Every token of DsColors has a pt-BR description.
    expect(
      dsTokenDescriptions.keys.toSet(),
      DsThemes.trial.colors.toMap().keys.toSet(),
    );
  });

  test('the themes of tokens.json pass with the approved exemptions', () {
    for (final theme in DsThemes.all) {
      final report = validator.validate(theme.colors);
      expect(report.canSave, isTrue, reason: theme.id);
      expect(report.checks, hasLength(dsContrastPairs.length));
    }
    expect(
      validator.validate(DsThemes.trial.colors).exempted.map((c) => c.pair.key),
      ['on-brand/brand', 'brand/surface'],
    );
  });

  test('an exemption only covers the exact colors it was granted to', () {
    // trial with a slightly different green: the exemption no longer holds.
    final colors = DsThemes.trial.colors.copyWith(
      brand: const Color(0xFF20AE3A),
    );
    final report = validator.validate(colors);
    expect(report.canSave, isFalse);
    expect(report.failures.map((c) => c.pair.key), [
      'on-brand/brand',
      'brand/surface',
    ]);
    // Without exemptions, trial itself fails.
    expect(
      const DsContrastValidator(
        exemptions: [],
      ).validate(DsThemes.trial.colors).canSave,
      isFalse,
    );
  });

  test('failure: pair, ratio and minimum, explained in pt-BR', () {
    final colors = DsThemes.trial.colors.copyWith(
      inkMuted: const Color(0xFF9A9384),
    );
    final report = validator.validate(colors);
    expect(report.canSave, isFalse);
    final failure = report.failures.first;
    expect(failure.pair.key, 'ink-muted/ground');
    expect(failure.min, 4.5);
    expect(failure.ratio, lessThan(4.5));
    expect(
      report.explanation,
      startsWith(
        'O tema não pode ser salvo: 3 pares de cores não têm '
        'contraste suficiente para ler.\n'
        '- O texto secundário (ink-muted) sobre o fundo da tela (ground) '
        'mede ',
      ),
    );
    expect(report.explanation, contains('texto pede pelo menos 4,5:1.'));
    expect(
      report.explanation,
      endsWith(
        'o ajuste automático para corrigir com o menor passo, ou '
        'escolha outra cor.',
      ),
    );
  });

  test('control pairs ask for 3:1 in the explanation', () {
    final colors = DsThemes.trial.colors.copyWith(
      borderStrong: const Color(0xFFC9BFA3),
    );
    final report = validator.validate(colors);
    expect(report.failures.map((c) => c.pair.key), [
      'border-strong/surface',
      'border-strong/ground',
    ]);
    expect(
      report.explanation,
      contains('controle, ícone e foco pedem pelo menos 3:1.'),
    );
  });

  test('state colors are not customized: no auto fix, explained', () {
    // A ground close to the warning color: the base states fail.
    final colors = DsThemes.trial.colors.copyWith(
      surface: const Color(0xFFB08040),
    );
    final result = validator.autoFix(colors);
    final stuck = result.report.failures.map((c) => c.pair.key);
    expect(stuck, contains('warning/surface'));
    expect(
      result.report.explanation,
      endsWith(
        'As cores de estado não se personalizam: escolha outro '
        'fundo.',
      ),
    );
  });

  group('auto fix', () {
    test('nothing to fix: same colors, no adjustment', () {
      final result = validator.autoFix(DsThemes.trial.colors);
      expect(result.adjustments, isEmpty);
      expect(result.colors, DsThemes.trial.colors);
    });

    test('moves the failing token by the smallest step', () {
      // fails only on surface-alt
      final colors = DsThemes.trial.colors.copyWith(
        inkMuted: const Color(0xFF6B6B6B),
      );
      expect(validator.validate(colors).failures.map((c) => c.pair.key), [
        'ink-muted/surface-alt',
      ]);
      final result = validator.autoFix(colors);
      expect(result.report.canSave, isTrue);
      expect(result.adjustments.map((a) => a.token).toSet(), {'ink-muted'});
      final fixed = result.colors.inkMuted;
      // The first passing step of the lightness search from the original.
      final first = dsSearchLightness(
        colors.inkMuted,
        darker: true,
        accept: (c) => dsContrast(c, colors.surfaceAlt) >= 4.5,
      );
      expect(fixed, first);
      expect(fixed, isNot(colors.inkMuted));
      expect(
        result.adjustments.first.description,
        startsWith('O texto secundário (ink-muted) passou de #6b6b6b para '),
      );
    });

    test('on-brand: brand darkens and the text switches to white', () {
      // A mid red where neither white nor the dark text reaches 4.5:1.
      final colors = DsThemes.trial.colors.copyWith(
        brand: const Color(0xFFFF0000),
        onBrand: const Color(0xFF24180F),
      );
      expect(validator.validate(colors).canSave, isFalse);
      final result = validator.autoFix(colors);
      expect(result.report.canSave, isTrue, reason: result.report.explanation);
      expect(result.colors.onBrand, const Color(0xFFFFFFFF));
      expect(
        dsContrast(result.colors.onBrand, result.colors.brand),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        result.adjustments.map((a) => a.token),
        containsAll(['brand', 'on-brand']),
      );
    });

    test('is deterministic', () {
      final colors = DsThemes.trial.colors.copyWith(
        brand: const Color(0xFFFFF176),
        onBrand: const Color(0xFF24180F),
        surface: const Color(0xFFFFFFFE),
      );
      final a = validator.autoFix(colors);
      final b = validator.autoFix(colors);
      expect(a.colors, b.colors);
      expect(a.adjustments.toString(), b.adjustments.toString());
      expect(a.report.canSave, isTrue);
    });
  });
}
