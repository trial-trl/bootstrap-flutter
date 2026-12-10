import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/components.dart';

/// A screen with a button that opens the confirmation and keeps the result.
class _Opener extends StatefulWidget {
  const _Opener({this.destructive = true});

  final bool destructive;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  bool? result;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () async {
            final value = await showDsConfirmDialog(
              context: context,
              title: 'Excluir o projeto Alfa?',
              content: 'Os arquivos do projeto também serão excluídos.',
              confirmLabel: 'Excluir projeto',
              cancelLabel: 'Manter projeto',
              destructive: widget.destructive,
            );
            setState(() => result = value);
          },
          child: const Text('Abrir'),
        ),
        Text('resultado: $result'),
      ],
    );
  }
}

Future<void> _open(
  WidgetTester tester,
  Size size, {
  bool destructive = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(dsApp(_Opener(destructive: destructive)));
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  final c = DsThemes.trial.colors;

  group('DsConfirmDialog', () {
    testWidgets('confirm completes with true; cancel with false', (
      tester,
    ) async {
      await _open(tester, const Size(1280, 800));
      await tester.tap(find.text('Excluir projeto'));
      await tester.pumpAndSettle();
      expect(find.text('resultado: true'), findsOneWidget);

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manter projeto'));
      await tester.pumpAndSettle();
      expect(find.text('resultado: false'), findsOneWidget);
    });

    testWidgets('Esc and a tap outside close without confirming', (
      tester,
    ) async {
      await _open(tester, const Size(1280, 800));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(DsConfirmDialog), findsNothing);
      expect(find.text('resultado: false'), findsOneWidget);

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 790));
      await tester.pumpAndSettle();
      expect(find.byType(DsConfirmDialog), findsNothing);
      expect(find.text('resultado: false'), findsOneWidget);
    });

    testWidgets('initial focus on the button that keeps things', (
      tester,
    ) async {
      await _open(tester, const Size(1280, 800));
      final focused = FocusManager.instance.primaryFocus!;
      final keep = find.ancestor(
        of: find.text('Manter projeto'),
        matching: find.byType(TextButton),
      );
      expect(Focus.of(tester.element(find.text('Manter projeto'))), focused);
      expect(tester.widget<TextButton>(keep).autofocus, isTrue);
    });

    testWidgets('semantics: names the route; reading and focus order', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester, const Size(1280, 800));
      final route = tester.getSemantics(
        find.descendant(
          of: find.byType(DsConfirmDialog),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.namesRoute == true,
          ),
        ),
      );
      expect(route.label, 'Excluir o projeto Alfa?');
      final data = route.getSemanticsData();
      expect(data.flagsCollection.scopesRoute, isTrue);
      expect(data.flagsCollection.namesRoute, isTrue);

      // reading order: title, consequence, keep, confirm
      final labels = <String>[];
      void visit(SemanticsNode node) {
        if (node.label.isNotEmpty) labels.add(node.label);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(route);
      expect(
        labels,
        containsAllInOrder([
          'Excluir o projeto Alfa?',
          'Os arquivos do projeto também serão excluídos.',
          'Manter projeto',
          'Excluir projeto',
        ]),
      );

      // keyboard order: keep, then confirm
      final keep = find.ancestor(
        of: find.text('Manter projeto'),
        matching: find.byType(TextButton),
      );
      final confirm = find.ancestor(
        of: find.text('Excluir projeto'),
        matching: find.byType(TextButton),
      );
      expect(
        Focus.of(tester.element(find.text('Manter projeto'))).hasFocus,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringShowing(tester, confirm), isTrue);
      expect(ringShowing(tester, keep), isFalse);
      handle.dispose();
    });

    testWidgets('destructive confirms in danger; else in primary', (
      tester,
    ) async {
      await _open(tester, const Size(1280, 800));
      final confirm = tester.widget<DsButton>(
        find.ancestor(
          of: find.text('Excluir projeto'),
          matching: find.byType(DsButton),
        ),
      );
      expect(confirm.variant, DsButtonVariant.danger);
      final keep = tester.widget<DsButton>(
        find.ancestor(
          of: find.text('Manter projeto'),
          matching: find.byType(DsButton),
        ),
      );
      expect(keep.variant, DsButtonVariant.secondary);

      await tester.tap(find.text('Manter projeto'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(dsApp(const _Opener(destructive: false)));
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DsButton>(
              find.ancestor(
                of: find.text('Excluir projeto'),
                matching: find.byType(DsButton),
              ),
            )
            .variant,
        DsButtonVariant.primary,
      );
    });

    testWidgets('bp-compact: a bottom sheet with the full width', (
      tester,
    ) async {
      await _open(tester, const Size(360, 800));
      expect(find.byType(BottomSheet), findsOneWidget);
      final dialog = tester.widget<DsConfirmDialog>(
        find.byType(DsConfirmDialog),
      );
      expect(dialog.sheet, isTrue);
      expect(tester.getSize(find.byType(DsConfirmDialog)).width, 360);
      expect(tester.getBottomLeft(find.byType(DsConfirmDialog)).dy, 800);
    });

    testWidgets('other width classes: centered, at most 480px', (tester) async {
      for (final size in [
        const Size(700, 900),
        const Size(1000, 800),
        const Size(1920, 1080),
      ]) {
        await _open(tester, size);
        expect(find.byType(BottomSheet), findsNothing);
        final rect = tester.getRect(find.byType(DsConfirmDialog));
        expect(rect.width, lessThanOrEqualTo(480));
        expect(rect.center.dx, closeTo(size.width / 2, 1));
        await tester.tap(find.text('Manter projeto'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('the panel: surface, radius-xl, hairline border', (
      tester,
    ) async {
      await tester.pumpWidget(
        dsApp(
          const DsConfirmDialog(
            title: 'Sair da conta?',
            confirmLabel: 'Sair',
            cancelLabel: 'Voltar',
          ),
        ),
      );
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(DsConfirmDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, c.surface);
      expect(material.elevation, 0);
      final shape = material.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(24));
      expect(shape.side.color, c.border);
    });

    test('the veil: the dark of each theme at 55%', () {
      for (final theme in DsThemes.all) {
        final scrim = dsScrimColor(DsTokens.of(theme));
        expect(scrim.a, closeTo(0.55, 0.01));
        expect(scrim.computeLuminance(), lessThan(0.1));
      }
    });
  });

  group('DsDialog', () {
    testWidgets('title in heading, close button with its name', (tester) async {
      final handle = tester.ensureSemantics();
      var closed = 0;
      await tester.pumpWidget(
        dsApp(
          DsDialog(
            title: 'Filtros',
            closeLabel: 'Fechar',
            onTapCloseButton: () => closed++,
            child: const Text('Conteúdo'),
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('Filtros')).style!.fontSize, 22);
      await tester.tap(find.bySemanticsLabel('Fechar'));
      expect(closed, 1);
      handle.dispose();
    });

    testWidgets('no close button without onTapCloseButton', (tester) async {
      await tester.pumpWidget(
        dsApp(const DsDialog(title: 'Filtros', child: Text('Conteúdo'))),
      );
      expect(find.byType(DsIconButton), findsNothing);
    });
  });

  group('DsDialog footer and sheet', () {
    Widget dialog({bool sheet = false}) => DsDialog(
      title: 'Nova categoria',
      sheet: sheet,
      actions: [
        OutlinedButton(onPressed: () {}, child: const Text('Cancelar')),
        FilledButton(onPressed: () {}, child: const Text('Salvar')),
      ],
      child: const Text('Conteúdo'),
    );

    testWidgets('the actions go in the footer, the primary last', (
      tester,
    ) async {
      await tester.pumpWidget(dsApp(dialog()));
      final cancel = tester.getCenter(find.text('Cancelar'));
      final save = tester.getCenter(find.text('Salvar'));
      expect(save.dx, greaterThan(cancel.dx));
      expect(save.dy, greaterThan(tester.getCenter(find.text('Conteúdo')).dy));
    });

    testWidgets('the actions stack at text 200% in a narrow window', (
      tester,
    ) async {
      await tester.pumpWidget(dsApp(dialog(), scale: 2, width: 280));
      expect(tester.takeException(), isNull);
      // stacked, the primary on top
      expect(
        tester.getCenter(find.text('Salvar')).dy,
        lessThan(tester.getCenter(find.text('Cancelar')).dy),
      );
    });

    testWidgets('as a sheet, the top corners only', (tester) async {
      await tester.pumpWidget(dsApp(dialog(sheet: true)));
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(DsDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      final shape = material.shape! as RoundedRectangleBorder;
      final radius = shape.borderRadius as BorderRadius;
      expect(radius.bottomLeft, Radius.zero);
      expect(radius.topLeft, isNot(Radius.zero));
    });
  });

  group('showDsDialog', () {
    Future<void> open(WidgetTester tester, Size size) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        dsApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showDsDialog<void>(
                context: context,
                builder: (context, sheet) => DsDialog(
                  title: sheet ? 'Folha' : 'Painel',
                  sheet: sheet,
                  child: const Text('Conteúdo'),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('a bottom sheet in bp-compact', (tester) async {
      await open(tester, const Size(360, 800));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Folha'), findsOneWidget);
    });

    testWidgets('a centered dialog from bp-medium on', (tester) async {
      await open(tester, const Size(768, 1024));
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Painel'), findsOneWidget);
    });
  });
}
