/// The kinds of failure the API layer can produce.
enum ApiErrorKind { network, timeout, server, parse, unknown }

/// A failure that is safe to show to the user.
///
/// The data layer converts every low level error (socket, timeout, bad JSON,
/// non-2xx status) into one of these, so the cubits never see `http` or
/// `dart:async` types.
class ApiException implements Exception {
  const ApiException({required this.kind, required this.message, this.statusCode});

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

  factory ApiException.parse() => const ApiException(
        kind: ApiErrorKind.parse,
        message: 'We could not read the server response.',
      );

  factory ApiException.server(int statusCode) => ApiException(
        kind: ApiErrorKind.server,
        message: 'The server returned an error ($statusCode).',
        statusCode: statusCode,
      );

  factory ApiException.unknown() => const ApiException(
        kind: ApiErrorKind.unknown,
        message: 'Something went wrong. Please try again.',
      );

  @override
  String toString() => 'ApiException(${kind.name}): $message';
}
