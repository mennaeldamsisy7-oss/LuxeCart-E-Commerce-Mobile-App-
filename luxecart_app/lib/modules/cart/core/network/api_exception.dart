import 'package:dio/dio.dart';

/// Turns a DioException into one short sentence that is safe to show the user.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status == 401) return const ApiException('Your session expired. Sign in again.');
      if (status == 404) return const ApiException('That item is no longer available.');
      if (status != null && status >= 500) {
        return const ApiException('The store is having a problem. Try again in a moment.');
      }
      final data = error.response?.data;
      if (data is Map && data['detail'] is String) {
        return ApiException(data['detail'] as String);
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return const ApiException('The connection is slow. Try again.');
      }
      return const ApiException('Something went wrong. Try again.');
    }
    return const ApiException('Something went wrong. Try again.');
  }

  @override
  String toString() => message;
}
