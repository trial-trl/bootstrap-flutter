import 'package:flutter/foundation.dart';
import 'package:stack_trace/stack_trace.dart';

/// Writes one report of an error, already formatted.
typedef ErrorLogger = void Function(String report);

void _debugLog(String report) => debugPrint(report);

/// The name the framework gives to the part of an error that points to the
/// widget that caused it ("The relevant error-causing widget was: Column
/// view.dart:114:16"): only the type of the widget and where it was created.
const _relevantWidget = 'The relevant error-causing widget';

/// The report of an error caught by the framework: where it happened, the
/// exception and the stack.
///
/// Errors of the layout (an overflow, for example) come without a stack:
/// the report says so and tells the widget that caused it instead. The rest
/// of the details the framework collects (the properties of the widgets and
/// of the render objects) is left out, so a text typed by the user never
/// reaches the log.
String describeFlutterError(FlutterErrorDetails details) {
  final where = [
    ?details.library,
    if (details.context case final context?) context.toDescription(),
  ].join(', ');
  final lines = [
    where.isEmpty ? 'Flutter error' : 'Flutter error ($where)',
    'Exception: ${details.exceptionAsString()}',
  ];

  if (details.stack case final stack?) {
    lines
      ..add('Stack:')
      ..add(_format(stack));
  } else {
    lines.add('Stack: none, the framework reported the error without one');

    final collector = details.informationCollector;
    if (collector != null) {
      // the widgets layer turns the creator of a render object into the
      // widget that caused the error
      var nodes = collector();
      for (final transform in FlutterErrorDetails.propertiesTransformers) {
        nodes = transform(nodes);
      }
      for (final node in nodes) {
        if (node.name?.startsWith(_relevantWidget) ?? false) {
          lines.add(node.toStringDeep().trimRight());
        }
      }
    }
  }

  return lines.join('\n');
}

/// The report of an error no one caught, from [source] (the platform
/// dispatcher or the zone of the app).
String describeUncaughtError(Object error, StackTrace stack, String source) => [
      'Uncaught error ($source)',
      'Exception: $error',
      'Stack:',
      _format(stack),
    ].join('\n');

String _format(StackTrace stack) => _demangle(stack).toString().trimRight();

StackTrace _demangle(StackTrace stack) {
  if (stack is Trace) return stack.vmTrace;
  if (stack is Chain) return stack.toTrace().vmTrace;

  return stack;
}

/// Logs an error caught by the framework with [describeFlutterError]; in
/// debug, the framework also prints its own report.
void reportFlutterError(
  FlutterErrorDetails details, {
  ErrorLogger log = _debugLog,
}) {
  log(describeFlutterError(details));

  if (kDebugMode) FlutterError.presentError(details);
}

/// Logs an error no one caught with [describeUncaughtError].
void reportUncaughtError(
  Object error,
  StackTrace stack, {
  required String source,
  ErrorLogger log = _debugLog,
}) =>
    log(describeUncaughtError(error, stack, source));

/// Logs every error of the app with its exception and its stack: the ones
/// the framework catches and the ones no one catches. The zone of the app
/// reports its own with [reportUncaughtError].
void installErrorHandlers({ErrorLogger log = _debugLog}) {
  FlutterError.onError = (details) => reportFlutterError(details, log: log);
  PlatformDispatcher.instance.onError = (error, stack) {
    reportUncaughtError(error, stack, source: 'platform dispatcher', log: log);

    return true;
  };
  FlutterError.demangleStackTrace = _demangle;
}
