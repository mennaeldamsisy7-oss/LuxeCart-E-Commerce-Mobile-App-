import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/api_exception.dart';
import '../data/models/category_index.dart';
import '../data/repositories/categories_repository.dart';
import 'categories_state.dart';

/// Owns the categories list: load, retry, error and empty handling.
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(const CategoriesInitial());

  final CategoriesRepository _repository;

  Future<void> loadCategories() async {
    emit(const CategoriesLoading());

    try {
      final categories = await _repository.getCategories();
      if (isClosed) return;

      if (categories.isEmpty) {
        emit(const CategoriesEmpty());
        return;
      }

      var index = const CategoryIndex();
      try {
        index = await _repository.getCategoryIndex();
      } catch (_) {
        // Covers and counts are supporting data. A failure here must not hide
        // the categories themselves, so the screen falls back to no counts.
        index = const CategoryIndex();
      }
      if (isClosed) return;

      emit(CategoriesLoaded(categories: categories, index: index));
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(CategoriesError(error.message));
    } catch (_) {
      if (isClosed) return;
      emit(CategoriesError(ApiException.unknown().message));
    }
  }
}
