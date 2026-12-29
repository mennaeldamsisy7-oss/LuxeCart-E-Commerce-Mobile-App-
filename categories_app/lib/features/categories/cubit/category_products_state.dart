import 'package:flutter/foundation.dart';

import '../data/models/product_model.dart';

/// States for a product list: one category, one department, or everything.
@immutable
sealed class CategoryProductsState {
  const CategoryProductsState({
    this.categorySlug,
    this.categoryName,
    this.slugs = const <String>[],
  });

  /// Slug of the selected category (null = all products or a department).
  final String? categorySlug;

  /// Title shown in the app bar.
  final String? categoryName;

  /// When not empty, the list is filtered to these category slugs, which is
  /// how a department is loaded in a single request.
  final List<String> slugs;
}

class CategoryProductsInitial extends CategoryProductsState {
  const CategoryProductsInitial();
}

class CategoryProductsLoading extends CategoryProductsState {
  const CategoryProductsLoading({
    super.categorySlug,
    super.categoryName,
    super.slugs,
  });
}

class CategoryProductsLoaded extends CategoryProductsState {
  const CategoryProductsLoaded({
    required this.products,
    super.categorySlug,
    super.categoryName,
    super.slugs,
  });

  final List<ProductModel> products;
}

class CategoryProductsEmpty extends CategoryProductsState {
  const CategoryProductsEmpty({
    super.categorySlug,
    super.categoryName,
    super.slugs,
  });
}

class CategoryProductsError extends CategoryProductsState {
  const CategoryProductsError({
    required this.message,
    super.categorySlug,
    super.categoryName,
    super.slugs,
  });

  final String message;
}
