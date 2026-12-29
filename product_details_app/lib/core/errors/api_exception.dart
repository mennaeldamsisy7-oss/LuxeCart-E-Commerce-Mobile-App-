/// Categories of failures emitted by the networking/data layer.
enum ApiErrorKind {
  network,
  timeout,
  notFound,
  server,
  parse,
  cancelled,
  unknown,
}

/// Safe, user-facing exception translated from Dio or JSON parsing errors.
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
  });

  final ApiErrorKind kind;
  final String message;
  final int? statusCode;

  factory ApiException.network() => const ApiException(
        kind: ApiErrorKind.network,
        message: 'No internet connection. Check your network and try again.',
      );

  factory ApiException.timeout() => const ApiException(
        kind: ApiErrorKind.timeout,
        message: 'The request took too long. Please try again.',
      );

  factory ApiException.notFound() => const ApiException(
        kind: ApiErrorKind.notFound,
        message: 'This product could not be found.',
        statusCode: 404,
      );

  factory ApiException.server(int statusCode) => ApiException(
        kind: ApiErrorKind.server,
        message: 'The server returned an error ($statusCode).',
        statusCode: statusCode,
      );

  factory ApiException.parse() => const ApiException(
        kind: ApiErrorKind.parse,
        message: 'We could not read the product details from the server.',
      );

  factory ApiException.cancelled() => const ApiException(
        kind: ApiErrorKind.cancelled,
        message: 'The request was cancelled.',
      );

  factory ApiException.unknown() => const ApiException(
        kind: ApiErrorKind.unknown,
        message: 'Something went wrong. Please try again.',
      );

  @override
  String toString() => 'ApiException(${kind.name}): $message';
}
