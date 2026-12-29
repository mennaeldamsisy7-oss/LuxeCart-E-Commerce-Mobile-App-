import 'package:flutter/material.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'features/categories/data/datasources/categories_remote_datasource.dart';
import 'features/categories/data/repositories/categories_repository.dart';

/// Composition root: builds the API client once and injects the repository.
void main() {
  final apiClient = ApiClient();
  final repository = CategoriesRepositoryImpl(
    CategoriesRemoteDataSourceImpl(apiClient),
  );

  runApp(LuxeCartCategoriesApp(repository: repository));
}
