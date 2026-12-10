import 'package:sentry_flutter/sentry_flutter.dart';

import '../shared/env.dart';

/// Whether the build reports errors to Sentry: only with `SENTRY_DSN`.
bool get sentryEnabled => Env.sentryDsn.isNotEmpty;

/// Starts Sentry and then the app through [appRunner], so the errors of the
/// startup are reported too. The release is the version of the build
/// (`--build-name`, scripts/release/version.sh), read by Sentry itself.
Future<void> initializeSentry(AppRunner appRunner) {
  return SentryFlutter.init((options) {
    options
      ..dsn = Env.sentryDsn
      ..environment = Env.sentryEnvironment.isNotEmpty
          ? Env.sentryEnvironment
          : Env.name
      ..debug = Env.sentryDebug
      // the texts typed by the user and the screen never leave the device
      ..sendDefaultPii = false
      ..attachScreenshot = false;
  }, appRunner: appRunner);
}
