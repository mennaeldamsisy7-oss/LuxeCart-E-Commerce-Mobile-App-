import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../cubit/category_products_cubit.dart';
import '../../cubit/category_products_state.dart';
import '../../data/models/category_index.dart';
import '../../data/models/category_model.dart';
import '../../data/models/department.dart';
import '../../data/repositories/categories_repository.dart';
import '../widgets/category_chips.dart';
import '../widgets/product_card.dart';

/// Products of one category, one department, or the whole catalog.
///
/// A null [categorySlug] with no [department] means "all products".
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({
    super.key,
    this.categorySlug,
    this.categoryName,
    this.categories = const <CategoryModel>[],
    this.index = const CategoryIndex(),
    this.department,
  });

  final String? categorySlug;
  final String? categoryName;
  final List<CategoryModel> categories;
  final CategoryIndex index;
  final Department? department;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CategoryProductsCubit>(
      create: (context) {
        final cubit = CategoryProductsCubit(
          context.read<CategoriesRepository>(),
        );
        final department = this.department;
        if (department != null) {
          cubit.loadDepartment(
            department: department,
            categorySlug: categorySlug,
            categoryName: categoryName,
          );
        } else {
          cubit.loadProducts(
            categorySlug: categorySlug,
            categoryName: categoryName,
          );
        }
        return cubit;
      },
      child: _ProductsScaffold(
        categories: _chipsFor(),
        index: index,
        initialName: categoryName ?? department?.title ?? 'All products',
      ),
    );
  }

  /// Inside a department only that department's categories are offered.
  List<CategoryModel> _chipsFor() {
    final department = this.department;
    if (department == null) return categories;
    return categories
        .where((category) => department.categorySlugs.contains(category.slug))
        .toList(growable: false);
  }
}

class _ProductsScaffold extends StatelessWidget {
  const _ProductsScaffold({
    required this.categories,
    required this.index,
    required this.initialName,
  });

  final List<CategoryModel> categories;
  final CategoryIndex index;
  final String initialName;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryProductsCubit, CategoryProductsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Back',
            ),
            title: Text(state.categoryName ?? initialName),
          ),
          body: Column(
            children: [
              if (categories.isNotEmpty)
                CategoryChips(
                  categories: categories,
                  selectedSlug: state.categorySlug,
                  index: index,
                  allLabel: 'All',
                  onSelected: (category) {
                    context.read<CategoryProductsCubit>().loadProducts(
                          categorySlug: category?.slug,
                          categoryName: category?.name ??
                              state.categoryName ??
                              initialName,
                        );
                  },
                ),
              const Divider(height: 1),
              Expanded(child: _ProductsBody(state: state)),
            ],
          ),
        );
      },
    );
  }
}

class _ProductsBody extends StatelessWidget {
  const _ProductsBody({required this.state});

  final CategoryProductsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoryProductsCubit>();

    return switch (state) {
      CategoryProductsInitial() || CategoryProductsLoading() =>
        const AppLoader(label: 'Loading products...'),
      CategoryProductsError(:final message) => ErrorView(
          message: message,
          onRetry: cubit.retry,
        ),
      CategoryProductsEmpty() => EmptyView(
          title: 'Nothing here yet',
          message: 'This selection has no products right now. Try another one.',
          icon: Icons.shopping_basket_outlined,
          actionLabel: 'Back to categories',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      CategoryProductsLoaded(:final products) => RefreshIndicator(
          onRefresh: cubit.retry,
          color: AppColors.primary,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.lg,
              AppSpacing.pageMargin,
              AppSpacing.xl,
            ),
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 300,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) =>
                ProductCard(product: products[index]),
          ),
        ),
    };
  }
}
