import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/components.dart';

/// [child] with the design system theme and the motion of the system on
/// ([animations]) or reduced.
Widget _app(Widget child, {required bool animations}) => MaterialApp(
  theme: buildDsTheme(DsThemes.trial),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: !animations),
    child: child!,
  ),
  home: Scaffold(body: Center(child: child)),
);

final _halo = find.byKey(const Key('ds.liveDot.halo'));

/// The colors of the painted circles of the dot.
Iterable<Color?> _dotColors(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(DsLiveDot),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => (box.decoration as BoxDecoration).color);

void main() {
  final c = DsThemes.trial.colors;

  group('DsLiveDot', () {
    testWidgets('live: a green dot whose ring grows and fades in a loop', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const DsLiveDot(live: true, label: 'Ao vivo'), animations: true),
      );

      expect(_halo, findsOneWidget);
      expect(_dotColors(tester).toSet(), {c.success});
      expect(tester.getSize(find.byType(DsLiveDot)), const Size(40, 40));

      double scale() => tester.widget<ScaleTransition>(_halo).scale.value;
      double opacity() => tester
          .widget<FadeTransition>(
            find.descendant(of: _halo, matching: find.byType(FadeTransition)),
          )
          .opacity
          .value;

      final first = (scale(), opacity());
      await tester.pump(const Duration(milliseconds: 750));
      final middle = (scale(), opacity());
      expect(middle.$1, greaterThan(first.$1));
      expect(middle.$2, lessThan(first.$2));
      expect(middle.$1, closeTo(1.75, 0.01));
      expect(middle.$2, closeTo(0.3, 0.01));

      // it starts over after one cycle
      await tester.pump(const Duration(milliseconds: 800));
      expect(scale(), lessThan(middle.$1));

      // an endless animation: it is removed before the test ends
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('with reduced motion the dot stands still, with no ring', (
      tester,
    ) async {
      await tester.pumpWidget(
        dsApp(const DsLiveDot(live: true, label: 'Ao vivo')),
      );

      expect(_halo, findsNothing);
      expect(_dotColors(tester).toSet(), {c.success});
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpAndSettle();
    });

    testWidgets('with the tickers off it stops', (tester) async {
      await tester.pumpWidget(
        _app(
          const TickerMode(
            enabled: false,
            child: DsLiveDot(live: true, label: 'Ao vivo'),
          ),
          animations: true,
        ),
      );

      expect(_halo, findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('not live: a still grey dot', (tester) async {
      await tester.pumpWidget(
        _app(
          const DsLiveDot(live: false, label: 'Sem conexão'),
          animations: true,
        ),
      );

      expect(_halo, findsNothing);
      expect(_dotColors(tester).toSet(), {c.inkMuted});
      await tester.pumpAndSettle();
    });

    testWidgets('its words read and in the tooltip', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        dsApp(
          const DsLiveDot(
            live: false,
            label: 'Sem conexão',
            tooltip: 'Sem conexão: atualizando a cada poucos segundos',
          ),
        ),
      );

      expect(find.bySemanticsLabel('Sem conexão'), findsOneWidget);
      expect(
        find.byTooltip('Sem conexão: atualizando a cada poucos segundos'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        dsApp(const DsLiveDot(live: true, label: 'Ao vivo')),
      );
      expect(find.bySemanticsLabel('Ao vivo'), findsOneWidget);
      expect(find.byTooltip('Ao vivo'), findsOneWidget);
      semantics.dispose();
    });
  });
}
