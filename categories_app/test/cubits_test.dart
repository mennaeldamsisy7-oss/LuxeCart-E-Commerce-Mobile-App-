import 'dart:async';

import 'package:ecommerce_categories/core/errors/api_exception.dart';
import 'package:ecommerce_categories/features/categories/cubit/categories_cubit.dart';
import 'package:ecommerce_categories/features/categories/cubit/categories_state.dart';
import 'package:ecommerce_categories/features/categories/cubit/category_products_cubit.dart';
import 'package:ecommerce_categories/features/categories/cubit/category_products_state.dart';
import 'package:ecommerce_categories/features/categories/cubit/category_search_cubit.dart';
import 'package:ecommerce_categories/features/categories/cubit/category_search_state.dart';
import 'package:ecommerce_categories/features/categories/data/models/category_index.dart';
import 'package:ecommerce_categories/features/categories/data/models/category_model.dart';
import 'package:ecommerce_categories/features/categories/data/models/department.dart';
import 'package:ecommerce_categories/features/categories/data/models/product_model.dart';
import 'package:ecommerce_categories/features/categories/data/repositories/categories_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _beauty = CategoryModel(slug: 'beauty', name: 'Beauty');
const _laptops = CategoryModel(slug: 'laptops', name: 'Laptops');
const _product = ProductModel(id: 1, title: 'Mascara', price: 9.99);

const _index = CategoryIndex(
  covers: <String, String>{'beauty': 'https://cdn/a.webp'},
  counts: <String, int>{'beauty': 5, 'laptops': 2},
);

class FakeCategoriesRepository implements CategoriesRepository {
  FakeCategoriesRepository({
    this.categories = const <CategoryModel>[_beauty, _laptops],
    this.products = const <ProductModel>[_product],
    this.searchResults = const <ProductModel>[_product],
    this.index = _index,
    this.categoriesError,
    this.productsError,
    this.indexError,
    this.searchError,
  });

  final List<CategoryModel> categories;
  final List<ProductModel> products;
  final List<ProductModel> searchResults;
  final CategoryIndex index;
  final ApiException? categoriesError;
  final ApiException? productsError;
  final ApiException? indexError;
  final ApiException? searchError;

  final List<String?> requestedSlugs = <String?>[];
  final List<String> searchQueries = <String>[];
  int categoriesCalls = 0;

  @override
  Future<List<CategoryModel>> getCategories() async {
    categoriesCalls++;
    final error = categoriesError;
    if (error != null) throw error;
    return categories;
  }

  @override
  Future<CategoryIndex> getCategoryIndex() async {
    final error = indexError;
    if (error != null) throw error;
    return index;
  }

  @override
  Future<List<ProductModel>> getProducts({String? categorySlug}) async {
    requestedSlugs.add(categorySlug);
    final error = productsError;
    if (error != null) throw error;
    return products;
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    searchQueries.add(query);
    final error = searchError;
    if (error != null) throw error;
    return searchResults;
  }
}

void main() {
  group('CategoriesCubit', () {
    test('emits loading then loaded with the catalog index', () async {
      final repository = FakeCategoriesRepository();
      final cubit = CategoriesCubit(repository);
      final states = <CategoriesState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadCategories();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.first, isA<CategoriesLoading>());
      expect(states.last, isA<CategoriesLoaded>());
      final loaded = states.last as CategoriesLoaded;
      expect(loaded.categories.length, 2);
      expect(loaded.index.covers['beauty'], 'https://cdn/a.webp');
      expect(loaded.index.countFor('laptops'), 2);
    });

    test('emits empty when the API returns no categories', () async {
      final cubit = CategoriesCubit(
        FakeCategoriesRepository(categories: const <CategoryModel>[]),
      );
      final states = <CategoriesState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadCategories();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, isA<CategoriesEmpty>());
    });

    test('emits error with the API message on failure', () async {
      final cubit = CategoriesCubit(
        FakeCategoriesRepository(categoriesError: ApiException.network()),
      );
      final states = <CategoriesState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadCategories();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, isA<CategoriesError>());
      expect(
        (states.last as CategoriesError).message,
        ApiException.network().message,
      );
    });

    test('still shows categories when only the index request fails', () async {
      final cubit = CategoriesCubit(
        FakeCategoriesRepository(indexError: ApiException.timeout()),
      );
      final states = <CategoriesState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadCategories();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, isA<CategoriesLoaded>());
      expect((states.last as CategoriesLoaded).index.isEmpty, isTrue);
    });

    test('retry after an error loads the categories again', () async {
      final repository = _FlakyRepository();
      final cubit = CategoriesCubit(repository);
      final states = <CategoriesState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadCategories();
      await Future<void>.delayed(Duration.zero);
      expect(states.last, isA<CategoriesError>());

      await cubit.loadCategories();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, isA<CategoriesLoaded>());
      expect(repository.categoriesCalls, 2);
    });
  });

  group('CategoryProductsCubit', () {
    test('emits loading then loaded for the selected category', () async {
      final repository = FakeCategoriesRepository();
      final cubit = CategoryProductsCubit(repository);
      final states = <CategoryProductsState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadProducts(
        categorySlug: 'beauty',
        categoryName: 'Beauty',
      );
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.first, isA<CategoryProductsLoading>());
      expect(states.last, isA<CategoryProductsLoaded>());
      final loaded = states.last as CategoryProductsLoaded;
      expect(loaded.products.single.title, 'Mascara');
      expect(loaded.categoryName, 'Beauty');
      expect(repository.requestedSlugs, <String?>['beauty']);
    });

    test('emits empty when the category has no products', () async {
      final cubit = CategoryProductsCubit(
        FakeCategoriesRepository(products: const <ProductModel>[]),
      );
      final states = <CategoryProductsState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadProducts(categorySlug: 'motorcycle');
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, isA<CategoryProductsEmpty>());
    });

    test('emits error then retry reloads the same category', () async {
      final repository = _FlakyProductsRepository();
      final cubit = CategoryProductsCubit(repository);
      final states = <CategoryProductsState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadProducts(
        categorySlug: 'beauty',
        categoryName: 'Beauty',
      );
      await Future<void>.delayed(Duration.zero);
      expect(states.last, isA<CategoryProductsError>());

      await cubit.retry();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, isA<CategoryProductsLoaded>());
      expect(repository.requestedSlugs, <String?>['beauty', 'beauty']);
    });

    test('a department is loaded with one request and filtered by its slugs',
        () async {
      final repository = FakeCategoriesRepository(
        products: const <ProductModel>[
          ProductModel(id: 1, title: 'Mascara', price: 9.99, category: 'beauty'),
          ProductModel(id: 2, title: 'MacBook', price: 1999, category: 'laptops'),
        ],
      );
      final cubit = CategoryProductsCubit(repository);
      final states = <CategoryProductsState>[];
      final subscription = cubit.stream.listen(states.add);

      final beauty = DepartmentCatalog.all
          .firstWhere((department) => department.id == 'beauty');

      await cubit.loadDepartment(department: beauty);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      final loaded = states.last as CategoryProductsLoaded;
      expect(loaded.products.single.title, 'Mascara');
      expect(loaded.categoryName, beauty.title);
      // One catalog request, not one per category in the department.
      expect(repository.requestedSlugs, <String?>[null]);
    });

    test('a slow response for an old category never overwrites the new one',
        () async {
      final repository = _SlowRepository();
      final cubit = CategoryProductsCubit(repository);

      final first = cubit.loadProducts(
        categorySlug: 'beauty',
        categoryName: 'Beauty',
      );
      final second = cubit.loadProducts(
        categorySlug: 'laptops',
        categoryName: 'Laptops',
      );

      repository.beautyCompleter.complete(const <ProductModel>[
        ProductModel(id: 1, title: 'Mascara', price: 9.99),
      ]);
      repository.laptopsCompleter.complete(const <ProductModel>[
        ProductModel(id: 2, title: 'MacBook', price: 1999),
      ]);
      await Future.wait(<Future<void>>[first, second]);

      final state = cubit.state;
      expect(state, isA<CategoryProductsLoaded>());
      expect((state as CategoryProductsLoaded).categoryName, 'Laptops');
      expect(state.products.single.title, 'MacBook');
    });
  });

  group('CategorySearchCubit', () {
    test('matches category names locally and products from the API', () async {
      final repository = FakeCategoriesRepository();
      final cubit = CategorySearchCubit(repository);
      final states = <CategorySearchState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.search('bea', categories: const <CategoryModel>[_beauty, _laptops]);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.first, isA<CategorySearchLoading>());
      final results = states.last as CategorySearchResults;
      expect(results.query, 'bea');
      expect(results.categories.single.slug, 'beauty');
      expect(results.products.single.title, 'Mascara');
      expect(repository.searchQueries, <String>['bea']);
    });

    test('an empty query goes back to the idle state', () async {
      final cubit = CategorySearchCubit(FakeCategoriesRepository());
      final states = <CategorySearchState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.search('watch', categories: const <CategoryModel>[_beauty]);
      await cubit.search('   ', categories: const <CategoryModel>[_beauty]);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, isA<CategorySearchInitial>());
    });

    test('a failed search surfaces the API message', () async {
      final cubit = CategorySearchCubit(
        FakeCategoriesRepository(searchError: ApiException.network()),
      );
      final states = <CategorySearchState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.search('watch', categories: const <CategoryModel>[_beauty]);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      final error = states.last as CategorySearchError;
      expect(error.message, ApiException.network().message);
    });

    test('only the newest query publishes a result', () async {
      final repository = _SlowSearchRepository();
      final cubit = CategorySearchCubit(repository);

      final first = cubit.search('wa', categories: const <CategoryModel>[]);
      final second = cubit.search('watch', categories: const <CategoryModel>[]);

      repository.firstCompleter.complete(const <ProductModel>[
        ProductModel(id: 1, title: 'Old', price: 1),
      ]);
      repository.secondCompleter.complete(const <ProductModel>[
        ProductModel(id: 2, title: 'New', price: 2),
      ]);
      await Future.wait(<Future<void>>[first, second]);

      final state = cubit.state as CategorySearchResults;
      expect(state.query, 'watch');
      expect(state.products.single.title, 'New');
    });
  });
}

class _FlakyRepository extends FakeCategoriesRepository {
  @override
  Future<List<CategoryModel>> getCategories() async {
    categoriesCalls++;
    if (categoriesCalls == 1) throw ApiException.network();
    return const <CategoryModel>[_beauty];
  }
}

class _FlakyProductsRepository extends FakeCategoriesRepository {
  @override
  Future<List<ProductModel>> getProducts({String? categorySlug}) async {
    requestedSlugs.add(categorySlug);
    if (requestedSlugs.length == 1) throw ApiException.server(500);
    return const <ProductModel>[_product];
  }
}

class _SlowRepository extends FakeCategoriesRepository {
  final beautyCompleter = Completer<List<ProductModel>>();
  final laptopsCompleter = Completer<List<ProductModel>>();

  @override
  Future<List<ProductModel>> getProducts({String? categorySlug}) {
    requestedSlugs.add(categorySlug);
    return categorySlug == 'beauty'
        ? beautyCompleter.future
        : laptopsCompleter.future;
  }
}

class _SlowSearchRepository extends FakeCategoriesRepository {
  final firstCompleter = Completer<List<ProductModel>>();
  final secondCompleter = Completer<List<ProductModel>>();

  @override
  Future<List<ProductModel>> searchProducts(String query) {
    searchQueries.add(query);
    return searchQueries.length == 1
        ? firstCompleter.future
        : secondCompleter.future;
  }
}
