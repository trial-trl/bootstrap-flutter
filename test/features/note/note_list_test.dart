import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app.dart';

Future<void> openNotes(WidgetTester tester) async {
  await pumpApp(tester);
  await tester.tap(find.text('Notas'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds and removes a note from the home', (tester) async {
    await openNotes(tester);
    expect(find.text('Nenhuma nota ainda'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'milk');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('milk'), findsOneWidget);
    expect(find.text('1 nota'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover'));
    await tester.pumpAndSettle();
    expect(find.text('milk'), findsNothing);
  });

  testWidgets('tells a blank note apart', (tester) async {
    await openNotes(tester);

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();

    expect(find.text('Escreva alguma coisa'), findsOneWidget);
  });
}
