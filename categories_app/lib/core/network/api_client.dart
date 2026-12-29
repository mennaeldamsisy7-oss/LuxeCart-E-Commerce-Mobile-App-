import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../errors/api_exception.dart';

/// Thin wrapper around `http` that owns base URL, headers, timeout and
/// error translation. Injected everywhere so tests can pass a MockClient.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    this.baseUrl = ApiConstants.baseUrl,
    this.timeout = ApiConstants.requestTimeout,
  }) : httpClient = httpClient ?? http.Client();

  final http.Client httpClient;
  final String baseUrl;
  final Duration timeout;

  Future<Object?> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final base = Uri.parse('$baseUrl$path');
    final uri = (queryParameters == null || queryParameters.isEmpty)
        ? base
        : base.replace(queryParameters: queryParameters);

    try {
      final response = await httpClient
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode > 299) {
        throw ApiException.server(response.statusCode);
      }

      return jsonDecode(response.body);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException.timeout();
    } on FormatException {
      throw ApiException.parse();
    } on http.ClientException {
      throw ApiException.network();
    } catch (_) {
      throw ApiException.unknown();
    }
  }

  void dispose() => httpClient.close();
}
