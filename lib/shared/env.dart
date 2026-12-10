/// The variables of the build, from `--dart-define-from-file` (`.env.example`
/// lists them; `yarn start [variant]` and the build scripts pass the file).
abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const apiUrl = String.fromEnvironment('API_URL');

  static const sentryDsn = String.fromEnvironment('SENTRY_DSN');
  static const sentryEnvironment = String.fromEnvironment('SENTRY_ENVIRONMENT');
  static const sentryDebug = bool.fromEnvironment('SENTRY_DEBUG');

  static bool get isProduction => name == 'prod';
}
