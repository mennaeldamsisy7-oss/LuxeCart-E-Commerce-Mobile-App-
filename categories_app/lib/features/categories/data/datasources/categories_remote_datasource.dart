import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/category_index.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// Contract for every remote call the Categories feature makes.
/// Swapping DummyJSON for the team's own API means implementing this once.
abstract class CategoriesRemoteDataSource {
  Future<List<CategoryModel>> fetchCategories();

  Future<List<ProductModel>> fetchProducts({String? categorySlug});

  Future<List<ProductModel>> searchProducts(String query);

  /// One call over the whole catalog that yields, per category slug, a cover
  /// thumbnail and the real number of products.
  Future<CategoryIndex> fetchCategoryIndex();
}

class CategoriesRemoteDataSourceImpl implements CategoriesRemoteDataSource {
  CategoriesRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    final payload = await _apiClient.getJson(ApiConstants.categoriesPath);
    if (payload is! List) throw ApiException.parse();

    final categories = <CategoryModel>[];
    for (final item in payload) {
      final category = CategoryModel.tryFromJsonValue(item);
      if (category != null) categories.add(category);
    }
    return List<CategoryModel>.unmodifiable(categories);
  }

  @override
  Future<List<ProductModel>> fetchProducts({String? categorySlug}) async {
    final path = (categorySlug == null || categorySlug.isEmpty)
        ? ApiConstants.productsPath
        : ApiConstants.productsByCategoryPath(categorySlug);

    final payload = await _apiClient.getJson(
      path,
      queryParameters: const {'limit': '${ApiConstants.allItemsLimit}'},
    );

    return _productsOf(payload)
        .map(ProductModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const <ProductModel>[];

    final payload = await _apiClient.getJson(
      ApiConstants.searchPath,
      queryParameters: {
        'q': trimmed,
        'limit': '${ApiConstants.allItemsLimit}',
      },
    );

    return _productsOf(payload)
        .map(ProductModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<CategoryIndex> fetchCategoryIndex() async {
    final payload = await _apiClient.getJson(
      ApiConstants.productsPath,
      queryParameters: const {
        'limit': '${ApiConstants.allItemsLimit}',
        'select': 'category,thumbnail',
      },
    );

    final covers = <String, String>{};
    final counts = <String, int>{};
    for (final item in _productsOf(payload)) {
      final category = item['category']?.toString().trim() ?? '';
      if (category.isEmpty) continue;

      counts[category] = (counts[category] ?? 0) + 1;

      final thumbnail = item['thumbnail']?.toString() ?? '';
      if (thumbnail.isNotEmpty) {
        covers.putIfAbsent(category, () => thumbnail);
      }
    }

    return CategoryIndex(
      covers: Map<String, String>.unmodifiable(covers),
      counts: Map<String, int>.unmodifiable(counts),
    );
  }

  /// DummyJSON wraps lists in `{"products": [...]}`; a bare list is accepted
  /// too so a different backend shape does not break the feature.
  List<Map<String, dynamic>> _productsOf(Object? payload) {
    if (payload is Map<String, dynamic>) {
      final products = payload['products'];
      if (products is List) {
        return products.whereType<Map<String, dynamic>>().toList();
      }
    }
    if (payload is List) {
      return payload.whereType<Map<String, dynamic>>().toList();
    }
    throw ApiException.parse();
  }
}
