import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app/app.dart';
import 'app/modules/app_module.dart';
import 'loaders/error_reporting.dart';
import 'loaders/sentry.dart';

/// Each step of the startup is a loader in `lib/loaders/`: one that the app
/// can live without goes through `runOptionalStartupStep`.
void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    installErrorHandlers();

    if (sentryEnabled) {
      await initializeSentry(() => runApp(_app(sentry: true)));
      return;
    }

    runApp(_app());
  }, (error, stack) => reportUncaughtError(error, stack, source: 'zone'));
}

Widget _app({bool sentry = false}) {
  return ModularApp(
    module: appModule,
    navigatorObservers: [if (sentry) SentryNavigatorObserver()],
    child: const App(),
  );
}
