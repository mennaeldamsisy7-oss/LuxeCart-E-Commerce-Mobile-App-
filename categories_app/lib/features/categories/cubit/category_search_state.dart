import 'package:flutter/foundation.dart';

import '../data/models/category_model.dart';
import '../data/models/product_model.dart';

/// States for the search field on the Categories screen.
@immutable
sealed class CategorySearchState {
  const CategorySearchState(this.query);

  /// The text the state was produced for.
  final String query;
}

class CategorySearchInitial extends CategorySearchState {
  const CategorySearchInitial() : super('');
}

class CategorySearchLoading extends CategorySearchState {
  const CategorySearchLoading(super.query);
}

class CategorySearchResults extends CategorySearchState {
  const CategorySearchResults(
    super.query, {
    required this.categories,
    required this.products,
  });

  /// Categories whose name matches the query, from the already-loaded list.
  final List<CategoryModel> categories;

  /// Products returned by `GET /products/search`.
  final List<ProductModel> products;

  bool get isEmpty => categories.isEmpty && products.isEmpty;
}

class CategorySearchError extends CategorySearchState {
  const CategorySearchError(super.query, this.message);

  final String message;
}
