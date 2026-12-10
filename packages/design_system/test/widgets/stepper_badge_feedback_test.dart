import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/components.dart';

DsQuantityStepper _stepper({
  required int value,
  ValueChanged<int>? onChanged,
  VoidCallback? onRemove,
  int min = 1,
  int? max,
}) => DsQuantityStepper(
  value: value,
  min: min,
  max: max,
  onChanged: onChanged,
  onRemove: onRemove,
  valueLabel: 'Quantidade',
  decreaseLabel: 'Diminuir ingressos',
  increaseLabel: 'Aumentar ingressos',
  removeLabel: 'Remover ingressos',
);

void main() {
  final c = DsThemes.trial.colors;

  group('DsQuantityStepper', () {
    testWidgets('minus and plus change the value', (tester) async {
      final values = <int>[];
      await tester.pumpWidget(dsApp(_stepper(value: 2, onChanged: values.add)));
      await tester.tap(find.bySemanticsLabel('Aumentar ingressos'));
      await tester.tap(find.bySemanticsLabel('Diminuir ingressos'));
      expect(values, [3, 1]);
    });

    testWidgets('48px buttons and the value in tabular figures', (
      tester,
    ) async {
      await tester.pumpWidget(dsApp(_stepper(value: 2, onChanged: (_) {})));
      for (final button in tester.widgetList(find.byType(IconButton))) {
        expect(tester.getSize(find.byWidget(button)), const Size(48, 48));
      }
      final value = tester.widget<Text>(find.text('2'));
      expect(
        value.style!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(value.style!.color, c.ink);
      expect(value.style!.fontSize, 18);
    });

    testWidgets('accessible names: "Quantidade, 2" and the buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(dsApp(_stepper(value: 2, onChanged: (_) {})));
      expect(
        tester.getSemantics(find.text('2')),
        matchesSemantics(label: 'Quantidade', value: '2', isLiveRegion: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Aumentar ingressos')),
        matchesSemantics(
          label: 'Aumentar ingressos',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('at the minimum: remove with onRemove, else disabled', (
      tester,
    ) async {
      var removed = 0;
      await tester.pumpWidget(
        dsApp(_stepper(value: 1, onChanged: (_) {}, onRemove: () => removed++)),
      );
      expect(find.byIcon(Symbols.delete_rounded), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Remover ingressos'));
      expect(removed, 1);

      final values = <int>[];
      await tester.pumpWidget(dsApp(_stepper(value: 1, onChanged: values.add)));
      expect(find.byIcon(Symbols.remove_rounded), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Diminuir ingressos'));
      expect(values, isEmpty);
    });

    testWidgets('at the maximum the plus is disabled', (tester) async {
      final values = <int>[];
      await tester.pumpWidget(
        dsApp(_stepper(value: 24, max: 24, onChanged: values.add)),
      );
      await tester.tap(find.bySemanticsLabel('Aumentar ingressos'));
      expect(values, isEmpty);
    });

    testWidgets('focus order: minus, plus; ring on each', (tester) async {
      await tester.pumpWidget(dsApp(_stepper(value: 2, onChanged: (_) {})));
      final buttons = find.byType(IconButton);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringShowing(tester, buttons.first), isTrue);
      expect(ringShowing(tester, buttons.last), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringShowing(tester, buttons.first), isFalse);
      expect(ringShowing(tester, buttons.last), isTrue);
    });
  });

  group('DsStatusBadge', () {
    testWidgets('word and icon on the -soft background, in the tone color', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        dsApp(
          const DsStatusBadge(
            tone: DsTone.success,
            icon: Symbols.check_rounded,
            label: 'Concluído',
          ),
        ),
      );
      expect(find.text('Concluído'), findsOneWidget);
      final icon = tester.widget<DsIcon>(find.byType(DsIcon));
      expect(icon.icon, Symbols.check_rounded);
      expect(icon.color, c.success);
      expect(
        tester.widget<Text>(find.text('Concluído')).style!.color,
        c.success,
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(DsStatusBadge),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((box.decoration as BoxDecoration).color, c.successSoft);
      expect(
        tester.getSemantics(find.byType(DsStatusBadge)),
        matchesSemantics(label: 'Concluído'),
      );
      expect(
        tester.getSize(find.byType(DsStatusBadge)).height,
        greaterThanOrEqualTo(32),
      );
      handle.dispose();
    });

    test('tones: every pair from the tokens', () {
      expect(DsTone.neutral.colorsOf(c), (c.surfaceAlt, c.ink));
      expect(DsTone.brand.colorsOf(c), (c.brandSoft, c.brandStrong));
      expect(DsTone.info.colorsOf(c), (c.infoSoft, c.info));
      expect(DsTone.warning.colorsOf(c), (c.warningSoft, c.warning));
      expect(DsTone.danger.colorsOf(c), (c.dangerSoft, c.danger));
    });
  });

  group('DsFeedback', () {
    for (final (tone, background, foreground) in [
      (DsFeedbackTone.success, c.successSoft, c.success),
      (DsFeedbackTone.warning, c.warningSoft, c.warning),
      (DsFeedbackTone.danger, c.dangerSoft, c.danger),
      (DsFeedbackTone.info, c.surfaceInverse, c.onInverse),
    ]) {
      testWidgets('${tone.name}: background, icon and title colors', (
        tester,
      ) async {
        await tester.pumpWidget(dsApp(DsFeedback(tone: tone, title: 'Aviso')));
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(DsFeedback),
            matching: find.byType(DecoratedBox),
          ),
        );
        expect((box.decoration as BoxDecoration).color, background);
        expect(tester.widget<DsIcon>(find.byType(DsIcon)).color, foreground);
        expect(
          tester.widget<Text>(find.text('Aviso')).style!.color,
          foreground,
        );
      });
    }

    testWidgets('live region with the title, the message and the action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var actions = 0;
      await tester.pumpWidget(
        dsApp(
          DsFeedback(
            tone: DsFeedbackTone.danger,
            title: 'O servidor não respondeu',
            message: 'Confira se está ligada.',
            actionLabel: 'Tentar de novo',
            onAction: () => actions++,
          ),
        ),
      );
      final node = tester
          .getSemantics(find.byType(DsFeedback))
          .getSemanticsData();
      expect(node.flagsCollection.isLiveRegion, isTrue);
      expect(find.text('Confira se está ligada.'), findsOneWidget);
      await tester.tap(find.text('Tentar de novo'));
      expect(actions, 1);
      expect(
        tester.getSize(find.byType(TextButton)).height,
        greaterThanOrEqualTo(48),
      );
      handle.dispose();
    });

    testWidgets('at most 560px wide', (tester) async {
      await tester.pumpWidget(
        dsApp(const DsFeedback(title: 'Aviso'), width: 900),
      );
      final panel = find.descendant(
        of: find.byType(DsFeedback),
        matching: find.byType(DecoratedBox),
      );
      expect(tester.getSize(panel).width, 560);
    });
  });
}
