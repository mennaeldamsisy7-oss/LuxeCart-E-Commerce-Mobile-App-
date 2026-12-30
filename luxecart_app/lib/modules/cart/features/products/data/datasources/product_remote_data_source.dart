import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../models/product_summary.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource(this._dio);

  final Dio _dio;

  static const _products = '/api/products';

  /// `GET /api/products` accepts a filter: searchTerm, category, minPrice,
  /// maxPrice, isInStock, sortBy, sortOrder, page, pageSize.
  Future<List<ProductSummary>> list({
    String? searchTerm,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = <String, dynamic>{'page': page, 'pageSize': pageSize};
      if (searchTerm != null && searchTerm.trim().isNotEmpty) {
        query['searchTerm'] = searchTerm.trim();
      }
      final response = await _dio.get<dynamic>(_products, queryParameters: query);
      final data = response.data;
      final raw = data is List
          ? data
          : (data is Map ? (data['items'] ?? data['data'] ?? const []) : const []);
      return (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ProductSummary.fromJson)
          .toList(growable: false);
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// `POST /api/products`.
  Future<String> create(CreateProductRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _products,
        data: request.toJson(),
      );
      return (response.data?['id'] ?? '').toString();
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// `DELETE /api/products/{Id}`.
  Future<void> delete(String productId) async {
    try {
      await _dio.delete<dynamic>('$_products/$productId');
    } catch (error) {
      throw ApiException.from(error);
    }
  }
}
