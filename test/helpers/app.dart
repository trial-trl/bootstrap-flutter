import 'package:app/app/app.dart';
import 'package:app/app/modules/app_module.dart';
import 'package:app/app/modules/core_module.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';

/// The whole app, from `/`, with the translations loaded and the database
/// in memory.
///
/// The asset bundle keeps the future of each file it read, created in the
/// zone of the test that read it first; a later test that awaits it never
/// gets the translations, and the app stays blank. Clearing it first makes
/// each test read them again.
Future<void> pumpApp(WidgetTester tester) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  rootBundle.clear();

  final module = createAppModule(
    core: createCoreModule(openDatabase: NativeDatabase.memory),
  );

  await tester.pumpWidget(ModularApp(module: module, child: const App()));
  await tester.pumpAndSettle();
}
