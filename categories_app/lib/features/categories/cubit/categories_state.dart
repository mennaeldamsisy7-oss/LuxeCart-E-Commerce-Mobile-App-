import 'package:flutter/foundation.dart';

import '../data/models/category_index.dart';
import '../data/models/category_model.dart';

/// States for the categories list screen.
@immutable
sealed class CategoriesState {
  const CategoriesState();
}

class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded({
    required this.categories,
    this.index = const CategoryIndex(),
  });

  /// Every category the API returned.
  final List<CategoryModel> categories;

  /// Covers and real product counts. Empty when that request failed.
  final CategoryIndex index;

  /// Convenience accessor kept for the widgets that only need covers.
  Map<String, String> get covers => index.covers;
}

class CategoriesEmpty extends CategoriesState {
  const CategoriesEmpty();
}

class CategoriesError extends CategoriesState {
  const CategoriesError(this.message);

  final String message;
}
