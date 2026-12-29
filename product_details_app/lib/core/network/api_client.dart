import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../errors/api_exception.dart';

/// Thin wrapper around [Dio] that configures the base URL, timeouts, headers,
/// and translates low-level errors into [ApiException].
class ApiClient {
  ApiClient({
    Dio? dio,
    String baseUrl = ApiConstants.baseUrl,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                headers: const {'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode > 299) {
        if (statusCode == 404) throw ApiException.notFound();
        throw ApiException.server(statusCode);
      }

      return response.data;
    } on ApiException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException {
      throw ApiException.parse();
    } catch (_) {
      throw ApiException.unknown();
    }
  }

  ApiException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException.timeout();
      case DioExceptionType.connectionError:
        return ApiException.network();
      case DioExceptionType.cancel:
        return ApiException.cancelled();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        if (statusCode == 404) return ApiException.notFound();
        return ApiException.server(statusCode);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException.unknown();
      default:
        return ApiException.unknown();
    }
  }

  void close() => _dio.close();
}
