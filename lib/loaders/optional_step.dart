import 'dart:async';

import 'package:flutter/foundation.dart';

/// Reports a failed optional startup step.
typedef StartupFailureReporter = void Function(
  String step,
  Object error,
  StackTrace stack,
);

void _debugReport(String step, Object error, StackTrace stack) {
  debugPrint('Startup step "$step" failed, continuing without it: $error');
  debugPrintStack(stackTrace: stack);
}

/// Runs a startup step the app can live without (telemetry, remote config and
/// the like): a failure or a hang is reported and swallowed, so the app still
/// opens.
///
/// Returns whether the step finished successfully.
Future<bool> runOptionalStartupStep(
  String step,
  Future<void> Function() action, {
  Duration timeout = const Duration(seconds: 10),
  StartupFailureReporter report = _debugReport,
}) async {
  try {
    await action().timeout(timeout);
    return true;
  } catch (error, stack) {
    report(step, error, stack);
    return false;
  }
}
