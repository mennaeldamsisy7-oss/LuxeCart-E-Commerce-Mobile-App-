import 'dart:async';

import 'package:dio/dio.dart';

/// Thin Dio wrapper shared by the cart and product-management features.
///
/// Two things matter here and they are the reason this file exists:
///  1. every cart endpoint answers 401 without a Bearer token, so the token is
///     attached by an interceptor instead of being repeated in every call;
///  2. on a 401 the request is replayed once after the auth module refreshes
///     the token. Wire [onRefreshToken] to the team's auth cubit/repository.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    FutureOr<String?> Function()? readAccessToken,
    Future<String?> Function()? onRefreshToken,
    Dio? dio,
  })  : _readAccessToken = readAccessToken,
        _onRefreshToken = onRefreshToken,
        dio = dio ?? Dio() {
    this.dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 20)
      ..receiveTimeout = const Duration(seconds: 20)
      ..headers['Content-Type'] = 'application/json';

    this.dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final token = await _readAccessToken?.call();
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
              handler.next(options);
            },
            onError: (error, handler) async {
              final isUnauthorized = error.response?.statusCode == 401;
              final isRetry = error.requestOptions.extra['retried'] == true;
              if (isUnauthorized && !isRetry && _onRefreshToken != null) {
                final newToken = await _onRefreshToken();
                if (newToken != null && newToken.isNotEmpty) {
                  final options = error.requestOptions
                    ..headers['Authorization'] = 'Bearer $newToken'
                    ..extra['retried'] = true;
                  try {
                    final response = await this.dio.fetch<dynamic>(options);
                    return handler.resolve(response);
                  } on DioException catch (retryError) {
                    return handler.next(retryError);
                  }
                }
              }
              handler.next(error);
            },
          ),
        );
  }

  final String baseUrl;
  final Dio dio;
  final FutureOr<String?> Function()? _readAccessToken;
  final Future<String?> Function()? _onRefreshToken;
}
