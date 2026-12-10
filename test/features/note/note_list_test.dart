import 'package:app/app/app.dart';
import 'package:app/app/modules/app_module.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('adds and removes a note from the home', (tester) async {
    await tester.pumpWidget(ModularApp(module: appModule, child: const App()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.sticky_note_2_outlined));
    await tester.pumpAndSettle();
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'milk');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('milk'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('milk'), findsNothing);
  });

  testWidgets('tells a blank note apart', (tester) async {
    await tester.pumpWidget(ModularApp(module: appModule, child: const App()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.sticky_note_2_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Write something'), findsOneWidget);
  });
}
