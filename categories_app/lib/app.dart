import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/categories/cubit/categories_cubit.dart';
import 'features/categories/cubit/category_search_cubit.dart';
import 'features/categories/data/repositories/categories_repository.dart';
import 'features/categories/presentation/screens/categories_screen.dart';

/// App shell for the standalone Categories project.
///
/// In the team repository this widget is replaced by the shared `App` widget:
/// the feature only needs the repository provider, the two cubits, and
/// `CategoriesScreen` as a route. See README, "Integrate into the team app".
class LuxeCartCategoriesApp extends StatelessWidget {
  const LuxeCartCategoriesApp({super.key, required this.repository});

  final CategoriesRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<CategoriesRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<CategoriesCubit>(
            create: (_) => CategoriesCubit(repository)..loadCategories(),
          ),
          BlocProvider<CategorySearchCubit>(
            create: (_) => CategorySearchCubit(repository),
          ),
        ],
        child: MaterialApp(
          title: 'LuxeCart',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const CategoriesScreen(),
        ),
      ),
    );
  }
}
