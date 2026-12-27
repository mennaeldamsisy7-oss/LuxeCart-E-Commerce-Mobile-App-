import 'package:dio/dio.dart';

/// Turns any request error into a message the user can act on.
String apiErrorMessage(Object error) {
  if (error is! DioException) return 'Something went wrong. Please try again.';
  final response = error.response;
  if (response == null) {
    return 'Cannot reach the server. Check your internet connection and try again.';
  }
  final data = response.data;
  if (data is Map) {
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      return errors.values.expand((v) => v is List ? v : [v]).join('\n');
    }
    if (errors is List && errors.isNotEmpty) return errors.join('\n');
    for (final key in ['detail', 'message', 'title']) {
      final text = data[key];
      if (text is String && text.isNotEmpty) return text;
    }
  }
  if (data is String && data.isNotEmpty && data.length < 200) return data;
  return 'The request failed (code ${response.statusCode}). Check your details.';
}
