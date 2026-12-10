import 'dart:convert';
import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/generate_tokens.dart' as generator;

Color _hex(String hex) => Color(int.parse(generator.colorLiteral(hex)));

double _px(Object? value) => generator.parsePx(value).toDouble();

void main() {
  final source = File(generator.tokensJsonPath).readAsStringSync();
  final json = jsonDecode(source) as Map<String, dynamic>;

  group('tokens.g.dart', () {
    test('is up to date with tokens.json (run tool/generate_tokens.dart)', () {
      final generated = File(generator.tokensDartPath).readAsStringSync();
      expect(generated, generator.generateTokensSource(source));
    });

    test('keeps the primitives out of the generated code', () {
      final generated = File(generator.tokensDartPath).readAsStringSync();
      final colorTokens = (json['color']['tokens'] as List)
          .cast<Map<String, dynamic>>();
      final primitives = [
        for (final token in colorTokens)
          if (token['value'] is String) token['name'] as String,
      ];
      expect(primitives, ['trial-green', 'trial-green-dark', 'trial-graphite']);
      for (final name in primitives) {
        expect(generated, isNot(contains(name)));
        expect(generated, isNot(contains(generator.camelCase(name))));
      }
      expect(
        DsThemes.trial.colors.toMap().keys,
        isNot(contains(startsWith('trial'))),
      );
    });
  });

  group('themes match tokens.json', () {
    final themes = {for (final theme in DsThemes.all) theme.id: theme};
    final colorTokens = (json['color']['tokens'] as List)
        .cast<Map<String, dynamic>>();
    final primitives = {
      for (final token in colorTokens)
        if (token['value'] is String) token['name']: token['value'] as String,
    };

    test('trial and trial-dark, trial first and as the fallback', () {
      expect(themes.keys, ['trial', 'trial-dark']);
      expect(DsThemes.fallback, DsThemes.trial);
      expect(DsThemes.byId('trial-dark'), DsThemes.trialDark);
      expect(DsThemes.byId('unknown'), DsThemes.trial);
      expect(DsThemes.byId(null), DsThemes.trial);
      expect(DsThemes.trial.brightness, Brightness.light);
      expect(DsThemes.trialDark.brightness, Brightness.dark);
    });

    for (final token in colorTokens.where((t) => t['value'] is Map)) {
      final name = token['name'] as String;
      test('color $name, resolving aliases', () {
        for (final MapEntry(key: id, value: theme) in themes.entries) {
          var value = (token['value'] as Map)[id] as String;
          if (value.startsWith('{')) {
            value = primitives[value.substring(1, value.length - 1)]!;
          }
          expect(theme.colors.toMap()[name], _hex(value), reason: '$id/$name');
        }
      });
    }

    test('25 semantic colors in every theme', () {
      for (final theme in DsThemes.all) {
        expect(theme.colors.toMap(), hasLength(25));
        expect(theme.colors.toMap(), hasLength(generator.semanticColorCount));
      }
    });

    Map<String, double> scale(String group) => {
      for (final token
          in (json[group]['tokens'] as List).cast<Map<String, dynamic>>())
        token['name'] as String: _px(token['value']),
    };

    test('spacing', () {
      final s = dsSpace;
      expect([
        s.s1,
        s.s2,
        s.s3,
        s.s4,
        s.s5,
        s.s6,
        s.s7,
      ], scale('spacing').values);
    });

    test('radius', () {
      final r = dsRadius;
      expect([r.sm, r.md, r.lg, r.xl, r.full], scale('radius').values);
    });

    test('size', () {
      final z = dsSize;
      expect(scale('size'), {
        'touch-min': z.touchMin,
        'touch-default': z.touchDefault,
        'touch-primary': z.touchPrimary,
        'icon-md': z.iconMd,
        'icon-lg': z.iconLg,
      });
    });

    test('stroke', () {
      final k = dsStroke;
      expect(scale('stroke'), {
        'border-hairline': k.hairline,
        'border-control': k.control,
        'focus-ring': k.focusRing,
        'focus-offset': k.focusOffset,
      });
    });

    test('breakpoints', () {
      final b = dsBreakpoints;
      expect(scale('breakpoint'), {
        'bp-compact': b.compact,
        'bp-medium': b.medium,
        'bp-expanded': b.expanded,
        'bp-large': b.large,
      });
    });

    test('text roles: size, line height, weight, family and tabular', () {
      final roles = dsText.toMap();
      final families = {
        'hero': DsFontFamilies.hero,
        'display': DsFontFamilies.display,
        'ui': DsFontFamilies.ui,
        'body': DsFontFamilies.body,
        'brand': DsFontFamilies.brand,
      };
      var count = 0;
      for (final group
          in (json['type']['groups'] as List).cast<Map<String, dynamic>>()) {
        for (final spec
            in (group['styles'] as List).cast<Map<String, dynamic>>()) {
          final name = spec['name'] as String;
          final style = roles[name]!;
          final size = _px(spec['fontSize']);
          expect(style.fontSize, size, reason: name);
          expect(style.height! * size, closeTo(_px(spec['lineHeight']), 1e-9));
          expect(style.fontWeight!.value, spec['fontWeight'], reason: name);
          expect(
            style.fontFamily,
            'packages/design_system/${families[group['family']]}',
            reason: name,
          );
          final tabular = style.fontFeatures?.contains(
            const FontFeature.tabularFigures(),
          );
          expect(tabular ?? false, {'hero', 'label'}.contains(name));
          count++;
        }
      }
      expect(count, roles.length);
    });

    test('no text role below small (14px)', () {
      for (final MapEntry(key: name, value: style) in dsText.toMap().entries) {
        expect(style.fontSize, greaterThanOrEqualTo(14), reason: name);
      }
    });
  });
}
