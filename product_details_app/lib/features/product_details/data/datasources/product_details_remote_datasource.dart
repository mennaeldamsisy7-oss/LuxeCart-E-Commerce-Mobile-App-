import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/product_model.dart';

/// Remote datasource communicating directly with `https://dummyjson.com`.
class ProductDetailsRemoteDatasource {
  ProductDetailsRemoteDatasource({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  /// Fetches a list of products from `GET /products`.
  Future<List<ProductModel>> fetchProducts({
    int limit = ApiConstants.defaultListLimit,
    int skip = 0,
  }) async {
    final data = await _apiClient.get(
      ApiConstants.productsPath,
      queryParameters: {
        'limit': limit,
        'skip': skip,
      },
    );

    if (data is! Map) {
      throw ApiException.parse();
    }

    final rawProducts = data['products'];
    if (rawProducts is! List) {
      throw ApiException.parse();
    }

    return rawProducts
        .whereType<Map<dynamic, dynamic>>()
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  /// Fetches full details for a single product from `GET /products/{id}`.
  Future<ProductModel> fetchProductById(int id) async {
    final data = await _apiClient.get(ApiConstants.productByIdPath(id));

    if (data is! Map) {
      throw ApiException.parse();
    }

    return ProductModel.fromJson(Map<String, dynamic>.from(data));
  }
}
