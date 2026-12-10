import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/components.dart';

void main() {
  final c = DsThemes.trial.colors;
  final tokens = DsTokens.of(DsThemes.trial);

  group('DsButton', () {
    for (final (variant, background, foreground, hover) in [
      (DsButtonVariant.primary, c.brand, c.onBrand, c.brandStrong),
      (DsButtonVariant.secondary, c.surface, c.ink, c.brandSoft),
      (DsButtonVariant.quiet, Colors.transparent, c.brandStrong, c.brandSoft),
      (DsButtonVariant.danger, c.danger, c.onDanger, c.danger),
    ]) {
      test('${variant.name}: colors and states from the tokens', () {
        final style = DsButton.styleOf(tokens, variant: variant);
        expect(style.backgroundColor!.resolve({}), background);
        expect(style.foregroundColor!.resolve({}), foreground);
        expect(style.backgroundColor!.resolve({WidgetState.hovered}), hover);
        expect(
          style.backgroundColor!.resolve({WidgetState.disabled}),
          c.surfaceAlt,
        );
        expect(
          style.foregroundColor!.resolve({WidgetState.disabled}),
          c.inkMuted,
        );
        expect(style.side!.resolve({})!.width, 2);
        expect(
          style.side!.resolve({})!.color,
          variant == DsButtonVariant.secondary
              ? c.borderStrong
              : Colors.transparent,
        );
        expect(style.overlayColor!.resolve({}), Colors.transparent);
      });
    }

    test('primary on hover: brand-strong with the surface text', () {
      final style = DsButton.styleOf(tokens);
      expect(style.foregroundColor!.resolve({WidgetState.hovered}), c.surface);
    });

    test('sizes: md 56 with subtitle, lg 64 with button-lg; minimums', () {
      final md = DsButton.styleOf(tokens);
      final lg = DsButton.styleOf(tokens, size: DsButtonSize.lg);
      expect(md.minimumSize!.resolve({})!.height, 56);
      expect(lg.minimumSize!.resolve({})!.height, 64);
      expect(md.fixedSize, isNull);
      expect(md.maximumSize, isNull);
      expect(md.textStyle!.resolve({}), tokens.text.subtitle);
      expect(lg.textStyle!.resolve({}), tokens.text.buttonLg);
    });

    test(
      'default size: lg for the primary only when on-brand is below 4.5:1',
      () {
        expect(DsButton.defaultSizeOf(tokens), DsButtonSize.lg);
        expect(
          DsButton.defaultSizeOf(tokens, DsButtonVariant.secondary),
          DsButtonSize.md,
        );
        expect(
          DsButton.defaultSizeOf(DsTokens.of(DsThemes.trialDark)),
          DsButtonSize.lg,
        );
        // a brand where white reads at 4.5:1 keeps the md primary
        final blue = DsThemeDeriver.derive(brand: const Color(0xFF1F78B4));
        expect(
          DsButton.defaultSizeOf(DsTokens(colors: blue.light)),
          DsButtonSize.md,
        );
      },
    );

    testWidgets('taps, with one accessible node', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        dsApp(DsButton(title: 'Salvar alterações', onTap: () => taps++)),
      );
      await tester.tap(find.text('Salvar alterações'));
      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(DsButton)),
        matchesSemantics(
          label: 'Salvar alterações',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      // trial: white on the green only fits the lg button (64)
      expect(tester.getSize(find.byType(TextButton)).height, 64);
      handle.dispose();
    });

    testWidgets('loading: spinner, label kept, no tap, announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        dsApp(
          DsButton(
            title: 'Enviar convite',
            loading: true,
            busyLabel: 'Em andamento',
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Enviar convite'), findsOneWidget);
      await tester.tap(find.byType(DsButton));
      await tester.tap(find.byType(DsButton));
      expect(taps, 0);
      expect(
        tester.getSemantics(find.byType(DsButton)),
        matchesSemantics(
          label: 'Enviar convite',
          value: 'Em andamento',
          isButton: true,
          hasEnabledState: true,
          isLiveRegion: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('loading label replaces the title while loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        dsApp(
          const DsButton(
            title: 'Enviar convite',
            loadingLabel: 'Enviando…',
            loading: true,
          ),
        ),
      );
      expect(find.text('Enviando…'), findsOneWidget);
    });

    testWidgets('disabled: no tap; also with a null onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        dsApp(
          Column(
            children: [
              DsButton(title: 'Confirmar', disabled: true, onTap: () => taps++),
              const DsButton(title: 'Continuar'),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Confirmar'));
      await tester.tap(find.text('Continuar'));
      expect(taps, 0);
      final buttons = tester.widgetList<TextButton>(find.byType(TextButton));
      expect(buttons.every((b) => b.onPressed == null), isTrue);
    });

    testWidgets('icon: a Rounded IconData goes through DsIcon, before', (
      tester,
    ) async {
      await tester.pumpWidget(
        dsApp(
          const DsButton(
            title: 'Imprimir',
            icon: Symbols.print_rounded,
            onTap: _noop,
          ),
        ),
      );
      expect(find.byType(DsIcon), findsOneWidget);
      expect(
        tester.getCenter(find.byType(DsIcon)).dx,
        lessThan(tester.getCenter(find.text('Imprimir')).dx),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(
        icon.color ?? IconTheme.of(tester.element(find.byType(Icon))).color,
        c.onBrand,
      );
    });

    testWidgets('icon: a widget or a builder', (tester) async {
      await tester.pumpWidget(
        dsApp(
          Column(
            children: [
              const DsButton(
                title: 'A',
                icon: SizedBox(key: Key('w'), width: 10, height: 10),
                onTap: _noop,
              ),
              DsButton(
                title: 'B',
                icon: (Color color, double size, bool disabled) =>
                    SizedBox(key: const Key('b'), width: size, height: size),
                onTap: _noop,
              ),
            ],
          ),
        ),
      );
      expect(find.byKey(const Key('w')), findsOneWidget);
      expect(tester.getSize(find.byKey(const Key('b'))), const Size(24, 24));
    });

    testWidgets('focus ring on keyboard focus', (tester) async {
      await tester.pumpWidget(
        dsApp(const DsButton(title: 'Salvar alterações', onTap: _noop)),
      );
      final button = find.byType(TextButton);
      expect(ringShowing(tester, button), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringShowing(tester, button), isTrue);
    });

    for (final theme in DsThemes.all) {
      testWidgets('text at 2.0 grows the button, no overflow, ${theme.id}', (
        tester,
      ) async {
        await tester.pumpWidget(
          dsApp(
            const DsButton(
              title: 'Enviar convite',
              icon: Symbols.skillet_rounded,
              onTap: _noop,
            ),
            theme: theme,
            scale: 2,
            width: 240,
          ),
        );
        expect(tester.takeException(), isNull);
        final height = tester.getSize(find.byType(TextButton)).height;
        expect(height, greaterThan(56));
        expectNoTextBelow14(tester);
      });
    }
  });

  group('DsTextButton and DsLink', () {
    testWidgets('48 target in brand-strong; the link opens by callback', (
      tester,
    ) async {
      Uri? opened;
      await tester.pumpWidget(
        dsApp(
          Column(
            children: [
              const DsTextButton(title: 'Ver detalhes', onTap: _noop),
              DsLink(
                link: 'https://trialent.com',
                onOpen: (uri) => opened = uri,
              ),
            ],
          ),
        ),
      );
      expect(find.text('trialent.com'), findsOneWidget);
      for (final b in tester.widgetList<TextButton>(find.byType(TextButton))) {
        expect(b.style!.foregroundColor!.resolve({}), c.brandStrong);
        expect(b.style!.minimumSize!.resolve({})!.height, 48);
      }
      await tester.tap(find.text('trialent.com'));
      expect(opened, Uri.parse('https://trialent.com'));
    });
  });
}

void _noop() {}
