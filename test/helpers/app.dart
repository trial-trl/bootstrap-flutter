import 'package:app/app/app.dart';
import 'package:app/app/modules/app_module.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';

/// The whole app, from `/`, with the translations loaded.
///
/// The asset bundle keeps the future of each file it read, created in the
/// zone of the test that read it first; a later test that awaits it never
/// gets the translations, and the app stays blank. Clearing it first makes
/// each test read them again.
Future<void> pumpApp(WidgetTester tester) async {
  rootBundle.clear();
  await tester.pumpWidget(ModularApp(module: appModule, child: const App()));
  await tester.pumpAndSettle();
}
