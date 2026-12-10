import 'dart:ui' show PictureRecorder;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  theme: buildDsTheme(DsThemes.trial),
  home: Scaffold(body: Center(child: child)),
);

/// The painter of the ring around [finder], or null when it is not showing.
DsFocusRingPainter? _ring(WidgetTester tester, Finder finder) {
  final paint = tester.widget<CustomPaint>(
    find
        .descendant(
          of: find.ancestor(of: finder, matching: find.byType(DsFocusRing)),
          matching: find.byType(CustomPaint),
        )
        .first,
  );
  return paint.foregroundPainter as DsFocusRingPainter?;
}

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  test('painter: 3px ring, 2px away, around the rounded box', () {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    const painter = DsFocusRingPainter(
      color: Color(0xFF000000),
      width: 3,
      offset: 2,
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    painter.paint(canvas, const Size(48, 48));
    expect(recorder.endRecording(), isNotNull);
    expect(
      painter.shouldRepaint(
        const DsFocusRingPainter(
          color: Color(0xFF000000),
          width: 3,
          offset: 2,
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      isFalse,
    );
  });

  testWidgets('focus ring tokens: focus color, 3px wide, 2px offset', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const DsFocusRing(focused: true, child: SizedBox.square(dimension: 48)),
      ),
    );
    final painter = _ring(tester, find.byType(SizedBox).last)!;
    final c = DsThemes.trial.colors;
    expect(painter.color, c.focus);
    expect(painter.width, 3);
    expect(painter.offset, 2);
    expect(painter.borderRadius, BorderRadius.circular(12));
    // The ring takes no layout space.
    expect(tester.getSize(find.byType(DsFocusRing)), const Size(48, 48));
  });

  testWidgets('visible mode: only for keyboard focus', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      _app(
        DsFocusRing(
          child: TextButton(
            focusNode: node,
            onPressed: () {},
            child: const Text('Ver detalhes'),
          ),
        ),
      ),
    );
    final button = find.byType(TextButton);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    node.requestFocus();
    await tester.pump();
    expect(_ring(tester, button), isNull);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await tester.pump();
    expect(_ring(tester, button), isNotNull);

    node.unfocus();
    await tester.pump();
    expect(_ring(tester, button), isNull);
  });

  testWidgets('within mode: any focus inside, as a text field', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 240,
          child: DsFocusRing(mode: DsFocusRingMode.within, child: TextField()),
        ),
      ),
    );
    final field = find.byType(TextField);
    expect(_ring(tester, field), isNull);
    await tester.tap(field);
    await tester.pump();
    expect(_ring(tester, field), isNotNull);
  });

  testWidgets('icon button: the ring shows on tab focus', (tester) async {
    await tester.pumpWidget(
      _app(
        DsIconButton(
          icon: Symbols.print_rounded,
          label: 'Imprimir relatório',
          onPressed: () {},
        ),
      ),
    );
    final button = find.byType(IconButton);
    expect(_ring(tester, button), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_ring(tester, button), isNotNull);
  });
}
