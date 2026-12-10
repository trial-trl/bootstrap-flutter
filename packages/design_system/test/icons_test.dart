import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {DsThemeData? theme}) => MaterialApp(
  theme: buildDsTheme(theme ?? DsThemes.trial),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('theme icons', () {
    for (final theme in DsThemes.all) {
      test('${theme.id}: Material Symbols Rounded axes, icon-md, ink', () {
        final data = buildDsTheme(theme);
        for (final icons in [data.iconTheme, data.primaryIconTheme]) {
          expect(icons.size, 24);
          expect(icons.color, theme.colors.ink);
          expect(icons.fill, 0);
          expect(icons.weight, 400);
          expect(icons.grade, 0);
          expect(icons.opticalSize, 24);
        }
        final button = data.iconButtonTheme.style!;
        expect(button.iconSize!.resolve({}), 24);
        expect(button.minimumSize!.resolve({}), const Size(48, 48));
        expect(button.foregroundColor!.resolve({}), theme.colors.ink);
        expect(
          button.foregroundColor!.resolve({WidgetState.disabled}),
          theme.colors.inkMuted,
        );
      });
    }
  });

  group('DsIcon', () {
    testWidgets('outlined, weight 400, grade 0, optical size 24, 24px', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const DsIcon(Symbols.search_rounded)));
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.fill, 0);
      expect(icon.weight, 400);
      expect(icon.grade, 0);
      expect(icon.opticalSize, 24);
      expect(tester.getSize(find.byType(Icon)), const Size(24, 24));
    });

    testWidgets('filled on the active item', (tester) async {
      await tester.pumpWidget(
        _app(const DsIcon(Symbols.home_rounded, filled: true)),
      );
      expect(tester.widget<Icon>(find.byType(Icon)).fill, 1);
    });

    testWidgets('takes the color and size of the IconTheme', (tester) async {
      const color = Color(0xff123456);
      await tester.pumpWidget(
        _app(
          const IconTheme(
            data: IconThemeData(color: color, size: 32),
            child: DsIcon(Symbols.check_rounded),
          ),
        ),
      );
      expect(tester.widget<Icon>(find.byType(Icon)).color, color);
      expect(tester.getSize(find.byType(Icon)), const Size(32, 32));
    });

    testWidgets('inside a button, the color of the label next to it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FilledButton.icon(
            onPressed: () {},
            icon: const DsIcon(Symbols.send_rounded),
            label: const Text('Enviar'),
          ),
        ),
      );
      final text = tester.renderObject<RenderParagraph>(find.text('Enviar'));
      final rich = tester.widget<RichText>(
        find.descendant(of: find.byType(Icon), matching: find.byType(RichText)),
      );
      expect(rich.text.style!.color, text.text.style!.color);
      expect(rich.text.style!.color, DsThemes.trial.colors.onBrand);
    });

    testWidgets('decorative without a label, named with semanticLabel', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DsIcon(Symbols.cloud_off_rounded, semanticLabel: 'Sem conexão'),
              DsIcon(Symbols.info_rounded),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Sem conexão'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('refuses an icon out of the Rounded set', (tester) async {
      await tester.pumpWidget(_app(const DsIcon(Symbols.search)));
      expect(tester.takeException(), isAssertionError);
    });
  });

  group('DsIconButton', () {
    testWidgets('label is the tooltip and the accessible name', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        _app(
          DsIconButton(
            icon: Symbols.print_rounded,
            label: 'Imprimir relatório',
            onPressed: () => taps++,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(DsIconButton)),
        matchesSemantics(
          label: 'Imprimir relatório',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.widget<Tooltip>(find.byType(Tooltip)).message,
        'Imprimir relatório',
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      await tester.tap(find.byType(DsIconButton));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('fails without a label', (tester) async {
      for (final label in ['', '  ']) {
        await tester.pumpWidget(
          _app(
            DsIconButton(
              icon: Symbols.close_rounded,
              label: label,
              onPressed: () {},
            ),
          ),
        );
        expect(tester.takeException(), isAssertionError, reason: '"$label"');
      }
    });

    for (final (size, side) in [
      (DsIconButtonSize.md, 48.0),
      (DsIconButtonSize.lg, 56.0),
    ]) {
      testWidgets('${size.name} is a ${side}px target', (tester) async {
        await tester.pumpWidget(
          _app(
            DsIconButton(
              icon: Symbols.search_rounded,
              label: 'Buscar arquivo',
              size: size,
              onPressed: () {},
            ),
          ),
        );
        expect(tester.getSize(find.byType(IconButton)), Size(side, side));
        expect(tester.getSize(find.byType(Icon)), const Size(24, 24));
      });
    }

    final c = DsThemes.trial.colors;
    final tokens = DsTokens.of(DsThemes.trial);
    for (final (variant, foreground, border) in [
      (DsIconButtonVariant.outline, c.ink, c.borderStrong),
      (DsIconButtonVariant.quiet, c.brandStrong, null),
      (DsIconButtonVariant.danger, c.danger, c.borderStrong),
    ]) {
      test('${variant.name}: foreground, border and states', () {
        final style = DsIconButton.styleOf(tokens, variant: variant);
        expect(style.foregroundColor!.resolve({}), foreground);
        expect(style.side!.resolve({})?.color, border);
        expect(
          style.backgroundColor!.resolve({WidgetState.hovered}),
          c.brandSoft,
        );
        expect(
          style.foregroundColor!.resolve({WidgetState.disabled}),
          c.inkMuted,
        );
        expect(
          style.backgroundColor!.resolve({WidgetState.disabled}),
          c.surfaceAlt,
        );
        // The focus is the DsFocusRing, not a border.
        expect(style.side!.resolve({WidgetState.focused})?.color, border);
      });
    }

    testWidgets('a theme without DsTokens takes the fallback tokens', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DsIconButton(
              icon: Symbols.close_rounded,
              label: 'Fechar',
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final style = tester.widget<IconButton>(find.byType(IconButton)).style!;
      expect(style.foregroundColor!.resolve({}), DsThemes.fallback.colors.ink);
      expect(tester.getSize(find.byType(IconButton)), const Size(48, 48));
    });

    testWidgets('null onPressed disables it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const DsIconButton(
            icon: Symbols.close_rounded,
            label: 'Fechar',
            onPressed: null,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(DsIconButton)),
        matchesSemantics(
          label: 'Fechar',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });
  });
}
