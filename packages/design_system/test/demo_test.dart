import 'package:design_system/demo.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/components.dart';

void main() {
  for (final theme in DsThemes.all) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('demo page, ${theme.id}, text at $scale: no overflow, '
          'no text below 14px', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(400, 8000);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          dsApp(
            const SingleChildScrollView(child: DsDemoSheet()),
            theme: theme,
            scale: scale,
          ),
        );
        expect(tester.takeException(), isNull);
        expectNoTextBelow14(tester);
        expect(find.byType(DsButton), findsWidgets);
      });
    }
  }

  testWidgets('DsDemoPage scrolls the sheet', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDsTheme(DsThemes.trial),
        home: const DsDemoPage(),
      ),
    );
    expect(find.byType(DsDemoSheet), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsWidgets);
  });
}
