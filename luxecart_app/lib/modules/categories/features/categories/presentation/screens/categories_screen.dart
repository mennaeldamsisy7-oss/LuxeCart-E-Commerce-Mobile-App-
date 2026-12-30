import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../cubit/categories_cubit.dart';
import '../../cubit/categories_state.dart';
import '../../cubit/category_search_cubit.dart';
import '../../cubit/category_search_state.dart';
import '../../data/models/category_index.dart';
import '../../data/models/category_model.dart';
import '../../data/models/department.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/category_style.dart';
import '../widgets/department_card.dart';
import '../widgets/explore_all_banner.dart';
import '../../../../../../main.dart';
import '../widgets/featured_houses.dart';
import '../widgets/luxe_search_field.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'category_products_screen.dart';

/// Member 3 entry screen: the LuxeCart catalog, browsed by department.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value, List<CategoryModel> categories) {
    _debounce?.cancel();
    final cubit = context.read<CategorySearchCubit>();
    if (value.trim().isEmpty) {
      cubit.clear();
      return;
    }
    // Debounced so typing does not fire one request per keystroke.
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      cubit.search(value, categories: categories);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<CategoriesCubit, CategoriesState>(
          builder: (context, state) {
            final loaded = state is CategoriesLoaded ? state : null;
            final categories = loaded?.categories ?? const <CategoryModel>[];
            final index = loaded?.index ?? const CategoryIndex();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(onSearchTap: _searchFocus.requestFocus),
                const _Title(),
                LuxeSearchField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  onChanged: (value) => _onQueryChanged(value, categories),
                  onClear: () => context.read<CategorySearchCubit>().clear(),
                ),
                Expanded(
                  child: BlocBuilder<CategorySearchCubit, CategorySearchState>(
                    builder: (context, search) {
                      if (search is! CategorySearchInitial) {
                        return _SearchResults(
                          state: search,
                          index: index,
                          onCategoryTap: (category) =>
                              _openCategory(context, category, categories, index),
                        );
                      }
                      return _BrowseBody(
                        state: state,
                        categories: categories,
                        index: index,
                        onOpenCategory: (category) => _openCategory(
                          context,
                          category,
                          categories,
                          index,
                        ),
                        onOpenDepartment: (department) => _openDepartment(
                          context,
                          department,
                          categories,
                          index,
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  void _openCategory(
    BuildContext context,
    CategoryModel? category,
    List<CategoryModel> categories,
    CategoryIndex index,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryProductsScreen(
          categorySlug: category?.slug,
          categoryName: category?.name ?? 'All products',
          categories: categories,
          index: index,
        ),
      ),
    );
  }

  void _openDepartment(
    BuildContext context,
    Department department,
    List<CategoryModel> categories,
    CategoryIndex index,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryProductsScreen(
          department: department,
          categoryName: department.title,
          categories: categories,
          index: index,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSearchTap});

  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.md,
        AppSpacing.sm,
        0,
      ),
      child: Row(
        children: [
          Text('LUXECART', style: AppTypography.wordmark),
          const SizedBox(width: 6),
          Container(
            height: 5,
            width: 5,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: const BoxDecoration(
              color: AppColors.gold,
              shape: BoxShape.circle,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onSearchTap,
            tooltip: 'Search',
            icon: const Icon(Icons.search_rounded, color: AppColors.primary),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(Routes.cart),
            tooltip: 'Cart',
            icon: const Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.sm,
        AppSpacing.pageMargin,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categories',
            style: textTheme.displayMedium?.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Browse the catalog by department',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Default browse view: banner, departments, featured houses, all categories.
class _BrowseBody extends StatelessWidget {
  const _BrowseBody({
    required this.state,
    required this.categories,
    required this.index,
    required this.onOpenCategory,
    required this.onOpenDepartment,
  });

  final CategoriesState state;
  final List<CategoryModel> categories;
  final CategoryIndex index;
  final ValueChanged<CategoryModel?> onOpenCategory;
  final ValueChanged<Department> onOpenDepartment;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case CategoriesInitial() || CategoriesLoading():
        return const AppLoader(label: 'Loading categories...');
      case CategoriesError(:final message):
        return ErrorView(
          message: message,
          onRetry: () => context.read<CategoriesCubit>().loadCategories(),
        );
      case CategoriesEmpty():
        return EmptyView(
          title: 'No categories yet',
          message: 'The store has no categories to show right now.',
          icon: Icons.category_outlined,
          actionLabel: 'Reload',
          onAction: () => context.read<CategoriesCubit>().loadCategories(),
        );
      case CategoriesLoaded():
        return _LoadedBody(
          categories: categories,
          index: index,
          onOpenCategory: onOpenCategory,
          onOpenDepartment: onOpenDepartment,
        );
    }
  }
}

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({
    required this.categories,
    required this.index,
    required this.onOpenCategory,
    required this.onOpenDepartment,
  });

  final List<CategoryModel> categories;
  final CategoryIndex index;
  final ValueChanged<CategoryModel?> onOpenCategory;
  final ValueChanged<Department> onOpenDepartment;

  /// Departments that actually have products, unless the index failed, in
  /// which case all five are shown without counts.
  List<Department> get _departments {
    if (index.isEmpty) return DepartmentCatalog.all;
    final available = DepartmentCatalog.all
        .where((department) => index.countForAll(department.categorySlugs) > 0)
        .toList(growable: false);
    return available;
  }

  @override
  Widget build(BuildContext context) {
    final departments = _departments;
    final showHouses = kFeaturedHouses
        .any((house) => index.countFor(house.targetCategorySlug) > 0);
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () => context.read<CategoriesCubit>().loadCategories(),
      color: AppColors.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: ExploreAllBanner(
              onTap: () => onOpenCategory(null),
            ),
          ),
          if (departments.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: SectionHeader(
                eyebrow: 'Browse',
                title: 'Departments',
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisExtent: 248,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemCount: departments.length,
                itemBuilder: (context, i) {
                  final department = departments[i];
                  return DepartmentCard(
                    department: department,
                    index: index,
                    onTap: () => onOpenDepartment(department),
                  );
                },
              ),
            ),
          ],
          if (showHouses) ...[
          const SliverToBoxAdapter(
            child: SectionHeader(
              eyebrow: 'Curated edit',
              title: 'Featured Houses',
            ),
          ),
          SliverToBoxAdapter(
            child: FeaturedHouses(
              index: index,
              onHouseTap: (house) => onOpenCategory(
                CategoryModel(
                  slug: house.targetCategorySlug,
                  name: house.targetCategoryName,
                ),
              ),
            ),
          ),
          ],
          SliverToBoxAdapter(
            child: SectionHeader(
              eyebrow: '${categories.length} categories',
              title: 'All Categories',
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final category in categories)
                    _CategoryPill(
                      category: category,
                      count: index.counts.containsKey(category.slug)
                          ? index.countFor(category.slug)
                          : null,
                      onTap: () => onOpenCategory(category),
                    ),
                ],
              ),
            ),
          ),
          if (showHouses)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.xl,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Text(
                'Featured Houses is editorial content from the LuxeCart design '
                'reference. Meridian Horology and Atelier Milano are fictional '
                'houses, not brands in the catalog.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.outline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final CategoryModel category;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CategoryStyle.iconFor(category.slug),
                size: 14,
                color: AppColors.umber,
              ),
              const SizedBox(width: 6),
              Text(
                category.name,
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.outline,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Results view shown while the search field has text.
class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.state,
    required this.index,
    required this.onCategoryTap,
  });

  final CategorySearchState state;
  final CategoryIndex index;
  final ValueChanged<CategoryModel> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (state is CategorySearchLoading) {
      return const AppLoader(label: 'Searching...');
    }

    if (state is CategorySearchError) {
      final error = state as CategorySearchError;
      return ErrorView(
        message: error.message,
        onRetry: () {
          final cubit = context.read<CategorySearchCubit>();
          cubit.search(error.query, categories: const <CategoryModel>[]);
        },
      );
    }

    final results = state as CategorySearchResults;
    if (results.isEmpty) {
      return EmptyView(
        title: 'No matches for "${results.query}"',
        message: 'Try a different word, or browse the departments instead.',
        icon: Icons.search_off_rounded,
      );
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            eyebrow: '${results.products.length} products',
            title: 'Results for "${results.query}"',
          ),
        ),
        if (results.categories.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                0,
                AppSpacing.pageMargin,
                AppSpacing.md,
              ),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final category in results.categories)
                    _CategoryPill(
                      category: category,
                      count: index.counts.containsKey(category.slug)
                          ? index.countFor(category.slug)
                          : null,
                      onTap: () => onCategoryTap(category),
                    ),
                ],
              ),
            ),
          ),
        if (results.products.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                'No products matched. The categories above are still a good start.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              0,
              AppSpacing.pageMargin,
              AppSpacing.xl,
            ),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 300,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
              ),
              itemCount: results.products.length,
              itemBuilder: (context, i) =>
                  ProductCard(product: results.products[i]),
            ),
          ),
      ],
    );
  }
}
