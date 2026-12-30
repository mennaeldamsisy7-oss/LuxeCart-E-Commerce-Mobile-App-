import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/api_exception.dart';
import '../data/models/category_model.dart';
import '../data/repositories/categories_repository.dart';
import 'category_search_state.dart';

/// Search over the catalog: matches category names locally (the list is
/// already loaded) and asks the API for matching products.
///
/// Only the newest query may publish a result, so typing fast never leaves
/// stale results on screen.
class CategorySearchCubit extends Cubit<CategorySearchState> {
  CategorySearchCubit(this._repository) : super(const CategorySearchInitial());

  final CategoriesRepository _repository;

  int _requestId = 0;
  String _query = '';

  String get query => _query;

  /// Clears the field and returns to the default screen.
  void clear() {
    _requestId++;
    _query = '';
    if (!isClosed) emit(const CategorySearchInitial());
  }

  Future<void> search(
    String query, {
    required List<CategoryModel> categories,
  }) async {
    final trimmed = query.trim();
    _query = trimmed;

    if (trimmed.isEmpty) {
      clear();
      return;
    }

    final requestId = ++_requestId;
    emit(CategorySearchLoading(trimmed));

    final needle = trimmed.toLowerCase();
    final matchedCategories = categories
        .where((category) => category.name.toLowerCase().contains(needle))
        .toList(growable: false);

    try {
      final products = await _repository.searchProducts(trimmed);
      if (isClosed || requestId != _requestId) return;

      emit(CategorySearchResults(
        trimmed,
        categories: matchedCategories,
        products: products,
      ));
    } on ApiException catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(CategorySearchError(trimmed, error.message));
    } catch (_) {
      if (isClosed || requestId != _requestId) return;
      emit(CategorySearchError(trimmed, ApiException.unknown().message));
    }
  }
}
