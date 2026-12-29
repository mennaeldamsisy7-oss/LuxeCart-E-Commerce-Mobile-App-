import 'package:ecommerce_categories/core/errors/api_exception.dart';
import 'package:ecommerce_categories/features/categories/cubit/categories_cubit.dart';
import 'package:ecommerce_categories/features/categories/cubit/category_search_cubit.dart';
import 'package:ecommerce_categories/features/categories/data/models/category_index.dart';
import 'package:ecommerce_categories/features/categories/data/models/category_model.dart';
import 'package:ecommerce_categories/features/categories/data/models/product_model.dart';
import 'package:ecommerce_categories/features/categories/data/repositories/categories_repository.dart';
import 'package:ecommerce_categories/features/categories/presentation/screens/categories_screen.dart';
import 'package:ecommerce_categories/features/categories/presentation/screens/category_products_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

const _categories = <CategoryModel>[
  CategoryModel(slug: 'beauty', name: 'Beauty'),
  CategoryModel(slug: 'laptops', name: 'Laptops'),
];
const _products = <ProductModel>[
  ProductModel(id: 1, title: 'Mascara', price: 9.99, rating: 2.5),
];
const _index = CategoryIndex(
  covers: <String, String>{},
  counts: <String, int>{'beauty': 5, 'laptops': 6},
);

class _FakeRepository implements CategoriesRepository {
  _FakeRepository({
    this.categories = _categories,
    this.products = _products,
    this.categoriesError,
    this.productsError,
  });

  final List<CategoryModel> categories;
  final List<ProductModel> products;
  final ApiException? categoriesError;
  final ApiException? productsError;
  int productCalls = 0;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final error = categoriesError;
    if (error != null) throw error;
    return categories;
  }

  @override
  Future<CategoryIndex> getCategoryIndex() async => _index;

  @override
  Future<List<ProductModel>> getProducts({String? categorySlug}) async {
    productCalls++;
    final error = productsError;
    if (error != null) throw error;
    return products;
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async => products;
}

/// Tall viewport so the whole scrolling screen is built in one frame.
void _tallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Widget _categoriesApp(CategoriesCubit cubit, CategoriesRepository repository) {
  return RepositoryProvider<CategoriesRepository>.value(
    value: repository,
    child: MultiBlocProvider(
      providers: [
        BlocProvider<CategoriesCubit>.value(value: cubit),
        BlocProvider<CategorySearchCubit>(
          create: (_) => CategorySearchCubit(repository),
        ),
      ],
      child: const MaterialApp(home: CategoriesScreen()),
    ),
  );
}

Widget _productsApp(CategoriesRepository repository, {String? slug}) {
  return RepositoryProvider<CategoriesRepository>.value(
    value: repository,
    child: MaterialApp(
      home: CategoryProductsScreen(
        categorySlug: slug,
        categoryName: 'Beauty',
        categories: _categories,
        index: _index,
      ),
    ),
  );
}

void main() {
  group('CategoriesScreen', () {
    testWidgets('shows a loader while categories load', (tester) async {
      final repository = _FakeRepository();
      final cubit = CategoriesCubit(repository);

      await tester.pumpWidget(_categoriesApp(cubit, repository));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading categories...'), findsOneWidget);
    });

    testWidgets('renders the header, departments and the banner',
        (tester) async {
      _tallView(tester);
      final repository = _FakeRepository();
      final cubit = CategoriesCubit(repository);
      await cubit.loadCategories();

      await tester.pumpWidget(_categoriesApp(cubit, repository));
      await tester.pump();

      expect(find.text('Categories'), findsWidgets);
      expect(find.text('Browse the catalog by department'), findsOneWidget);
      expect(find.text('Explore all products'), findsOneWidget);
      expect(find.text('Departments'), findsOneWidget);
      expect(find.text('Beauty & Skincare'), findsOneWidget);
      expect(find.text('5 pieces'), findsOneWidget);
    });

    testWidgets('the all-categories list keeps every API category reachable',
        (tester) async {
      _tallView(tester);
      final repository = _FakeRepository();
      final cubit = CategoriesCubit(repository);
      await cubit.loadCategories();

      await tester.pumpWidget(_categoriesApp(cubit, repository));
      await tester.pump();

      expect(find.text('All Categories'), findsOneWidget);
      expect(find.text('Beauty'), findsOneWidget);
      expect(find.text('Laptops'), findsOneWidget);
    });

    testWidgets('typing in the search field shows results', (tester) async {
      _tallView(tester);
      final repository = _FakeRepository();
      final cubit = CategoriesCubit(repository);
      await cubit.loadCategories();

      await tester.pumpWidget(_categoriesApp(cubit, repository));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'bea');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(find.textContaining('Results for'), findsOneWidget);
      expect(find.text('Mascara'), findsOneWidget);
    });

    testWidgets('shows the error state with a retry button', (tester) async {
      final repository = _FakeRepository(categoriesError: ApiException.network());
      final cubit = CategoriesCubit(repository);
      await cubit.loadCategories();

      await tester.pumpWidget(_categoriesApp(cubit, repository));

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text(ApiException.network().message), findsOneWidget);
    });

    testWidgets('shows the empty state when the API returns nothing',
        (tester) async {
      final repository = _FakeRepository(categories: const <CategoryModel>[]);
      final cubit = CategoriesCubit(repository);
      await cubit.loadCategories();

      await tester.pumpWidget(_categoriesApp(cubit, repository));

      expect(find.text('No categories yet'), findsOneWidget);
      expect(find.text('Reload'), findsOneWidget);
    });
  });

  group('CategoryProductsScreen', () {
    testWidgets('renders the products of the selected category',
        (tester) async {
      await tester.pumpWidget(_productsApp(_FakeRepository(), slug: 'beauty'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Mascara'), findsOneWidget);
      expect(find.text('Beauty'), findsWidgets);
    });

    testWidgets('shows the empty state for a category without products',
        (tester) async {
      await tester.pumpWidget(
        _productsApp(
          _FakeRepository(products: const <ProductModel>[]),
          slug: 'motorcycle',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Nothing here yet'), findsOneWidget);
      expect(find.text('Back to categories'), findsOneWidget);
    });

    testWidgets('shows the error state and retry refetches', (tester) async {
      final repository = _FakeRepository(productsError: ApiException.server(500));
      await tester.pumpWidget(_productsApp(repository, slug: 'beauty'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Try again'), findsOneWidget);
      expect(repository.productCalls, 1);

      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(repository.productCalls, 2);
    });
  });
}
