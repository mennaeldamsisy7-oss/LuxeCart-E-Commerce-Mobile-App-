import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/api_exception.dart';
import '../data/models/department.dart';
import '../data/models/product_model.dart';
import '../data/repositories/categories_repository.dart';
import 'category_products_state.dart';

/// Owns a product list: one category, a whole department, or the full catalog.
///
/// Switching quickly can leave two requests in flight; the [_requestId] guard
/// makes sure only the newest response is emitted.
class CategoryProductsCubit extends Cubit<CategoryProductsState> {
  CategoryProductsCubit(this._repository)
      : super(const CategoryProductsInitial());

  final CategoriesRepository _repository;

  int _requestId = 0;
  String? _lastSlug;
  String? _lastName;
  List<String> _lastSlugs = const <String>[];

  /// Products of one category (null slug = the full catalog).
  Future<void> loadProducts({String? categorySlug, String? categoryName}) =>
      _load(
        slug: categorySlug,
        name: categoryName,
        slugs: const <String>[],
      );

  /// Products of a department. With [categorySlug] it narrows to one category
  /// inside the department; without it, one request fetches the catalog and
  /// the list is filtered to the department's slugs, so a department never
  /// costs one request per category.
  Future<void> loadDepartment({
    required Department department,
    String? categorySlug,
    String? categoryName,
  }) =>
      _load(
        slug: categorySlug,
        name: categoryName ?? department.title,
        slugs: department.categorySlugs,
      );

  Future<void> _load({
    required String? slug,
    required String? name,
    required List<String> slugs,
  }) async {
    _lastSlug = slug;
    _lastName = name;
    _lastSlugs = slugs;

    final requestId = ++_requestId;
    emit(CategoryProductsLoading(
      categorySlug: slug,
      categoryName: name,
      slugs: slugs,
    ));

    try {
      final products = await _productsFor(slug: slug, slugs: slugs);
      if (isClosed || requestId != _requestId) return;

      if (products.isEmpty) {
        emit(CategoryProductsEmpty(
          categorySlug: slug,
          categoryName: name,
          slugs: slugs,
        ));
      } else {
        emit(CategoryProductsLoaded(
          products: products,
          categorySlug: slug,
          categoryName: name,
          slugs: slugs,
        ));
      }
    } on ApiException catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(CategoryProductsError(
        message: error.message,
        categorySlug: slug,
        categoryName: name,
        slugs: slugs,
      ));
    } catch (_) {
      if (isClosed || requestId != _requestId) return;
      emit(CategoryProductsError(
        message: ApiException.unknown().message,
        categorySlug: slug,
        categoryName: name,
        slugs: slugs,
      ));
    }
  }

  Future<List<ProductModel>> _productsFor({
    required String? slug,
    required List<String> slugs,
  }) async {
    if (slug != null && slug.isNotEmpty) {
      return _repository.getProducts(categorySlug: slug);
    }
    if (slugs.isEmpty) {
      return _repository.getProducts();
    }
    final all = await _repository.getProducts();
    return all
        .where((product) =>
            product.category != null && slugs.contains(product.category))
        .toList(growable: false);
  }

  /// Re-runs the last request, used by the error state's retry button.
  Future<void> retry() =>
      _load(slug: _lastSlug, name: _lastName, slugs: _lastSlugs);
}
