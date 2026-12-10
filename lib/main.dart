import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'app/app.dart';
import 'app/modules/app_module.dart';
import 'loaders/error_reporting.dart';

/// Each step of the startup is a loader in `lib/loaders/`: one that the app
/// can live without goes through `runOptionalStartupStep`.
void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      installErrorHandlers();

      runApp(ModularApp(module: appModule, child: const App()));
    },
    (error, stack) => reportUncaughtError(error, stack, source: 'zone'),
  );
}
