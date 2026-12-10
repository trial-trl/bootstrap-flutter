import 'dart:async';

import 'package:dio/dio.dart';

/// Gives the access token of the current session, or null without one.
typedef AccessTokenProvider = FutureOr<String?> Function();

/// Sends the access token of the session as `Authorization: Bearer <token>`.
///
/// The token is read on every request, so a renewed token goes at once. A
/// request that already has an `Authorization` header keeps it.
class BearerTokenInterceptor extends Interceptor {
  BearerTokenInterceptor(this.accessToken);

  final AccessTokenProvider accessToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!options.headers.containsKey(_authorization)) {
      final token = await accessToken();
      if (token != null && token.isNotEmpty) {
        options.headers[_authorization] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  static const _authorization = 'Authorization';
}

/// The HTTP client of the app at [baseUrl], also given to the client
/// generated from the spec of the API (`api/README.md`). With
/// [accessToken], every request carries the token of the session.
Dio createHttpClient({
  required String baseUrl,
  AccessTokenProvider? accessToken,
  Duration timeout = const Duration(seconds: 30),
}) {
  return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: timeout,
        receiveTimeout: timeout,
      ),
    )
    ..interceptors.addAll([
      if (accessToken != null) BearerTokenInterceptor(accessToken),
    ]);
}
