import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/components.dart';

ShapeBorder _boxShape(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byType(DsFieldBox),
            matching: find.byType(Material),
          )
          .first,
    )
    .shape!;

Color _boxColor(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byType(DsFieldBox),
            matching: find.byType(Material),
          )
          .first,
    )
    .color!;

void main() {
  final c = DsThemes.trial.colors;

  group('DsFieldBox', () {
    testWidgets('label above in ink, 2px border-strong box of 56', (
      tester,
    ) async {
      await tester.pumpWidget(
        dsApp(
          const DsFieldBox(label: 'Observação', child: TextField()),
          width: 320,
        ),
      );
      final label = tester.widget<Text>(find.text('Observação'));
      expect(label.style!.color, c.ink);
      expect(label.style!.fontSize, 16);
      expect(
        tester.getTopLeft(find.text('Observação')).dy,
        lessThan(tester.getTopLeft(find.byType(TextField)).dy),
      );
      final shape = _boxShape(tester) as RoundedRectangleBorder;
      expect(shape.side.color, c.borderStrong);
      expect(shape.side.width, 2);
      expect(_boxColor(tester), c.surface);
      final box = find
          .descendant(
            of: find.byType(DsFieldBox),
            matching: find.byType(Material),
          )
          .first;
      expect(tester.getSize(box).height, greaterThanOrEqualTo(56));
      // the bare field draws no border of its own
      final field = tester.widget<InputDecorator>(find.byType(InputDecorator));
      expect(
        Theme.of(
          tester.element(find.byType(InputDecorator)),
        ).inputDecorationTheme.focusedBorder,
        InputBorder.none,
      );
      expect(field.decoration.filled, isNot(true));
    });

    testWidgets('accessible name is the label, the help is the hint', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        dsApp(
          const DsFieldBox(
            label: 'Nome completo',
            helper: 'Como aparece no seu perfil',
            prefix: DsFieldAffix('kg'),
            child: TextField(),
          ),
          width: 320,
        ),
      );
      final node = tester.getSemantics(find.byType(EditableText));
      final data = node.getSemanticsData();
      expect(data.label, contains('Nome completo'));
      expect(data.hint, contains('Como aparece no seu perfil'));
      expect(data.flagsCollection.isTextField, isTrue);
      expect(find.text('Como aparece no seu perfil'), findsOneWidget);
      expect(find.text('kg'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('error: danger border on danger-soft, icon and text', (
      tester,
    ) async {
      await tester.pumpWidget(
        dsApp(
          const DsFieldBox(
            label: 'Nome completo',
            helper: 'Como aparece no seu perfil',
            error: 'Informe 8 caracteres ou mais',
            child: TextField(),
          ),
          width: 320,
        ),
      );
      final shape = _boxShape(tester) as RoundedRectangleBorder;
      expect(shape.side.color, c.danger);
      expect(_boxColor(tester), c.dangerSoft);
      expect(find.text('Como aparece no seu perfil'), findsNothing);
      final error = tester.widget<Text>(
        find.text('Informe 8 caracteres ou mais'),
      );
      expect(error.style!.color, c.danger);
      expect(error.style!.fontSize, 14);
      final icon = tester.widget<DsIcon>(find.byType(DsIcon));
      expect(icon.icon, Symbols.warning_rounded);
      expect(icon.color, c.danger);
    });

    testWidgets('read-only and disabled states', (tester) async {
      await tester.pumpWidget(
        dsApp(
          const DsFieldBox(
            label: 'Código',
            readOnly: true,
            child: TextField(readOnly: true),
          ),
          width: 320,
        ),
      );
      expect(_boxColor(tester), c.surfaceAlt);
      expect(
        (_boxShape(tester) as RoundedRectangleBorder).side.color,
        c.borderStrong,
      );

      await tester.pumpWidget(
        dsApp(
          const DsFieldBox(
            label: 'Código',
            enabled: false,
            child: TextField(enabled: false),
          ),
          width: 320,
        ),
      );
      expect(_boxColor(tester), c.surfaceAlt);
      expect(
        (_boxShape(tester) as RoundedRectangleBorder).side.color,
        Colors.transparent,
      );
    });

    testWidgets('focus ring while the field has the focus (any input)', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        dsApp(
          const DsFieldBox(label: 'Observação', child: TextField()),
          width: 320,
        ),
      );
      final box = find.byType(TextField);
      expect(ringShowing(tester, box), isFalse);
      await tester.tap(box);
      await tester.pump();
      expect(ringShowing(tester, box), isTrue);
    });

    for (final theme in DsThemes.all) {
      testWidgets('text at 2.0: the box grows, no overflow, ${theme.id}', (
        tester,
      ) async {
        await tester.pumpWidget(
          dsApp(
            DsFieldBox(
              label: 'Nome completo',
              error: 'Informe 8 caracteres ou mais',
              prefix: const DsFieldAffix('kg'),
              child: TextField(
                controller: TextEditingController(text: '50,00'),
              ),
            ),
            theme: theme,
            scale: 2,
            width: 320,
          ),
        );
        expect(tester.takeException(), isNull);
        final box = find
            .descendant(
              of: find.byType(DsFieldBox),
              matching: find.byType(Material),
            )
            .first;
        expect(tester.getSize(box).height, greaterThan(56));
        expectNoTextBelow14(tester);
      });
    }
  });
}
