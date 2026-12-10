import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final theme in DsThemes.all) {
    final c = theme.colors;
    final data = buildDsTheme(theme);
    final scheme = data.colorScheme;

    group('ColorScheme of ${theme.id}', () {
      final table = <String, (Color, Color)>{
        'surface': (scheme.surface, c.surface),
        'surfaceContainerLowest': (scheme.surfaceContainerLowest, c.ground),
        'surfaceContainerLow': (scheme.surfaceContainerLow, c.ground),
        'surfaceContainer': (scheme.surfaceContainer, c.surfaceAlt),
        'surfaceContainerHigh': (scheme.surfaceContainerHigh, c.surfaceAlt),
        'surfaceContainerHighest': (
          scheme.surfaceContainerHighest,
          c.surfaceAlt,
        ),
        'onSurface': (scheme.onSurface, c.ink),
        'onSurfaceVariant': (scheme.onSurfaceVariant, c.inkMuted),
        'outline': (scheme.outline, c.borderStrong),
        'outlineVariant': (scheme.outlineVariant, c.border),
        'primary': (scheme.primary, c.brand),
        'onPrimary': (scheme.onPrimary, c.onBrand),
        'primaryContainer': (scheme.primaryContainer, c.brandSoft),
        'onPrimaryContainer': (scheme.onPrimaryContainer, c.ink),
        'inversePrimary': (scheme.inversePrimary, c.brandStrong),
        'secondary': (scheme.secondary, c.accent),
        'onSecondary': (scheme.onSecondary, c.onAccent),
        'tertiary': (scheme.tertiary, c.info),
        'onTertiary': (scheme.onTertiary, c.surface),
        'error': (scheme.error, c.danger),
        'onError': (scheme.onError, c.onDanger),
        'errorContainer': (scheme.errorContainer, c.dangerSoft),
        'onErrorContainer': (scheme.onErrorContainer, c.danger),
        'inverseSurface': (scheme.inverseSurface, c.surfaceInverse),
        'onInverseSurface': (scheme.onInverseSurface, c.onInverse),
      };
      for (final MapEntry(key: slot, value: (actual, expected))
          in table.entries) {
        test(slot, () => expect(actual, expected));
      }

      test('brightness, no shadow and no tint', () {
        expect(scheme.brightness, theme.brightness);
        expect(scheme.shadow, Colors.transparent);
        expect(scheme.surfaceTint, Colors.transparent);
      });
    });

    group('ThemeData of ${theme.id}', () {
      final tokens = data.extension<DsTokens>()!;

      test('Material 3 with the DsTokens of the theme', () {
        expect(data.useMaterial3, isTrue);
        expect(tokens.colors, c);
        expect(data.scaffoldBackgroundColor, c.ground);
      });

      test('elevation 0 and no shadow', () {
        expect(data.shadowColor, Colors.transparent);
        expect(data.appBarTheme.elevation, 0);
        expect(data.appBarTheme.scrolledUnderElevation, 0);
        expect(data.cardTheme.elevation, 0);
        expect(data.dialogTheme.elevation, 0);
        expect(data.bottomSheetTheme.elevation, 0);
        expect(data.bottomSheetTheme.modalElevation, 0);
        for (final style in [
          data.filledButtonTheme.style!,
          data.elevatedButtonTheme.style!,
          data.outlinedButtonTheme.style!,
          data.textButtonTheme.style!,
        ]) {
          expect(style.elevation!.resolve({}), 0);
          expect(style.shadowColor!.resolve({}), Colors.transparent);
        }
      });

      test('fields: 2px border-strong, focus ring, 56px minimum', () {
        final input = data.inputDecorationTheme;
        final enabled = input.enabledBorder! as OutlineInputBorder;
        expect(enabled.borderSide.color, c.borderStrong);
        expect(enabled.borderSide.width, 2);
        final focused = input.focusedBorder! as OutlineInputBorder;
        expect(focused.borderSide.color, c.focus);
        expect(focused.borderSide.width, 3);
        expect(input.constraints!.minHeight, 56);
        expect(input.constraints!.maxHeight, double.infinity);
      });

      test('buttons: touch-default minimum, no fixed height, focus ring', () {
        for (final style in [
          data.filledButtonTheme.style!,
          data.elevatedButtonTheme.style!,
          data.outlinedButtonTheme.style!,
          data.textButtonTheme.style!,
        ]) {
          expect(style.minimumSize!.resolve({})!.height, 56);
          expect(style.fixedSize, isNull);
          final side = style.side!.resolve({WidgetState.focused})!;
          expect(side.color, c.focus);
          expect(side.width, 3);
        }
        final primary = data.filledButtonTheme.style!;
        expect(primary.backgroundColor!.resolve({}), c.brand);
        expect(primary.foregroundColor!.resolve({}), c.onBrand);
        final secondary = data.outlinedButtonTheme.style!.side!.resolve({})!;
        expect(secondary.color, c.borderStrong);
        expect(secondary.width, 2);
        expect(
          data.iconButtonTheme.style!.minimumSize!.resolve({}),
          const Size(48, 48),
        );
      });

      test('text theme uses the roles, in ink, never below 14px', () {
        final t = data.textTheme;
        expect(t.displayLarge!.fontSize, dsText.hero.fontSize);
        expect(t.headlineSmall!.fontSize, dsText.heading.fontSize);
        expect(t.labelLarge!.fontSize, dsText.subtitle.fontSize);
        expect(t.bodyMedium!.fontSize, dsText.body.fontSize);
        expect(t.bodySmall!.fontSize, dsText.small.fontSize);
        for (final style in [
          t.displayLarge,
          t.displayMedium,
          t.displaySmall,
          t.headlineLarge,
          t.headlineMedium,
          t.headlineSmall,
          t.titleLarge,
          t.titleMedium,
          t.titleSmall,
          t.bodyLarge,
          t.bodyMedium,
          t.bodySmall,
          t.labelLarge,
          t.labelMedium,
          t.labelSmall,
        ]) {
          expect(style!.fontSize, greaterThanOrEqualTo(14));
          expect(style.color, c.ink);
          expect(style.fontFamily, 'packages/design_system/Lato');
        }
        final floating = data.inputDecorationTheme.floatingLabelStyle!;
        expect(
          floating.fontSize! * floatingLabelScale,
          closeTo(14, 1e-9),
          reason: 'the floating label shrinks to 75%',
        );
      });
    });
  }

  group('DsTokens', () {
    final a = DsTokens.of(DsThemes.trial);
    final b = DsTokens.of(DsThemes.trialDark);

    test('lerp goes from one theme to the other', () {
      expect(a.lerp(b, 0), a);
      expect(a.lerp(b, 1), b);
      expect(a.lerp(null, 0.5), a);
      final half = a.lerp(b, 0.5);
      expect(half.colors.ink, Color.lerp(a.colors.ink, b.colors.ink, 0.5));
      expect(half.space, a.space);
    });

    test('copyWith replaces only what is given', () {
      final copy = a.copyWith(colors: b.colors);
      expect(copy.colors, b.colors);
      expect(copy.space, a.space);
      expect(copy.text, a.text);
      expect(a.copyWith(), a);
      final colors = a.colors.copyWith(accent: const Color(0xFF000000));
      expect(colors.accent, const Color(0xFF000000));
      expect(colors.ink, a.colors.ink);
    });

    testWidgets('context.ds reads the extension', (tester) async {
      late DsTokens read;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildDsTheme(DsThemes.trial),
          home: Builder(
            builder: (context) {
              read = context.ds;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(read.colors.brandStrong, DsThemes.trial.colors.brandStrong);
      expect(read.space.s4, 16);
      expect(read.size.touchPrimary, 64);
    });
  });

  group('DsBreakpoint', () {
    test('forWidth uses the bp-* lower bounds', () {
      expect(DsBreakpoint.forWidth(0), DsBreakpoint.compact);
      expect(DsBreakpoint.forWidth(599), DsBreakpoint.compact);
      expect(DsBreakpoint.forWidth(600), DsBreakpoint.medium);
      expect(DsBreakpoint.forWidth(839), DsBreakpoint.medium);
      expect(DsBreakpoint.forWidth(840), DsBreakpoint.expanded);
      expect(DsBreakpoint.forWidth(1199), DsBreakpoint.expanded);
      expect(DsBreakpoint.forWidth(1200), DsBreakpoint.large);
      expect(DsBreakpoint.large >= DsBreakpoint.medium, isTrue);
      expect(DsBreakpoint.compact < DsBreakpoint.medium, isTrue);
    });

    testWidgets('of(context) reads the window width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.reset);
      late DsBreakpoint read;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildDsTheme(DsThemes.trial),
          home: Builder(
            builder: (context) {
              read = DsBreakpoint.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(read, DsBreakpoint.large);
    });
  });

  group('the containers of the Material scheme', () {
    for (final theme in DsThemes.all) {
      test('${theme.id}: the text reads on every container (4.5:1)', () {
        final scheme = buildDsTheme(theme).colorScheme;
        final pairs = {
          'primaryContainer': (
            scheme.onPrimaryContainer,
            scheme.primaryContainer,
          ),
          'secondaryContainer': (
            scheme.onSecondaryContainer,
            scheme.secondaryContainer,
          ),
          'tertiaryContainer': (
            scheme.onTertiaryContainer,
            scheme.tertiaryContainer,
          ),
          'errorContainer': (scheme.onErrorContainer, scheme.errorContainer),
          // a card or a chip on a container keeps the ink of the text
          'ink on secondaryContainer': (
            scheme.onSurface,
            scheme.secondaryContainer,
          ),
          'ink on tertiaryContainer': (
            scheme.onSurface,
            scheme.tertiaryContainer,
          ),
        };

        for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
          expect(
            dsContrastRatio(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason: name,
          );
        }
      });
    }
  });
}
