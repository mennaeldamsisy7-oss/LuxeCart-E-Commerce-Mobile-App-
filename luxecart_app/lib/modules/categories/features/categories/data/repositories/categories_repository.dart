import '../models/category_index.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// The only data entry point the cubits know about.
abstract class CategoriesRepository {
  Future<List<CategoryModel>> getCategories();

  /// Covers and real product counts for every category, in one request.
  Future<CategoryIndex> getCategoryIndex();

  /// Passing a null or empty [categorySlug] returns every product, which is
  /// what the "Explore all products" banner on the categories screen uses.
  Future<List<ProductModel>> getProducts({String? categorySlug});

  /// Full-catalog product search, used by the search field.
  Future<List<ProductModel>> searchProducts(String query);
}
