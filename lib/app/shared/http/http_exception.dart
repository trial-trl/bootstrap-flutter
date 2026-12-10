import 'package:dio/dio.dart';

/// An answer of the API out of 2xx: its status, its message and its body.
class HttpException implements Exception {
  const HttpException({
    required this.code,
    required this.message,
    this.cause,
  });

  final int code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'HttpException($code, $message)';
}

/// Runs [request] and turns an answer of error of the API into an
/// [HttpException]; a failure without an answer (network, timeout) goes on
/// as the `DioException` it is.
Future<T> catchDioException<T>(Future<T> request) async {
  try {
    return await request;
  } on DioException catch (exception) {
    final response = exception.response;

    if (response == null) rethrow;

    throw HttpException(
      code: response.statusCode ?? 0,
      message: response.statusMessage ?? '',
      cause: response.data,
    );
  }
}
