import 'package:ecommerce_categories/core/errors/api_exception.dart';
import 'package:ecommerce_categories/core/network/api_client.dart';
import 'package:ecommerce_categories/features/categories/data/datasources/categories_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final requested = <Uri>[];

  CategoriesRemoteDataSource buildDataSource(
    Future<http.Response> Function(http.Request request) handler,
  ) {
    return CategoriesRemoteDataSourceImpl(
      ApiClient(httpClient: MockClient(handler)),
    );
  }

  setUp(requested.clear);

  test('fetchCategories reads the categories endpoint', () async {
    final dataSource = buildDataSource((request) async {
      requested.add(request.url);
      return http.Response(
        '[{"slug":"beauty","name":"Beauty"},{"slug":"laptops","name":"Laptops"}]',
        200,
      );
    });

    final categories = await dataSource.fetchCategories();

    expect(requested.single.path, '/products/categories');
    expect(categories.map((c) => c.slug), <String>['beauty', 'laptops']);
  });

  test('fetchProducts uses the category slug path and asks for everything',
      () async {
    final dataSource = buildDataSource((request) async {
      requested.add(request.url);
      return http.Response(
        '{"products":[{"id":1,"title":"Mascara","price":9.99,"rating":2.5,"thumbnail":"https://cdn.example/1.webp"}],"total":1}',
        200,
      );
    });

    final products = await dataSource.fetchProducts(categorySlug: 'beauty');

    expect(requested.single.path, '/products/category/beauty');
    expect(requested.single.queryParameters['limit'], '0');
    expect(products.single.title, 'Mascara');
  });

  test('fetchProducts without a slug reads every product', () async {
    final dataSource = buildDataSource((request) async {
      requested.add(request.url);
      return http.Response('{"products":[],"total":0}', 200);
    });

    final products = await dataSource.fetchProducts();

    expect(requested.single.path, '/products');
    expect(products, isEmpty);
  });

  test('searchProducts calls the search endpoint with the query', () async {
    final dataSource = buildDataSource((request) async {
      requested.add(request.url);
      return http.Response(
        '{"products":[{"id":3,"title":"Watch","price":120,"category":"mens-watches"}],"total":1}',
        200,
      );
    });

    final products = await dataSource.searchProducts(' watch ');

    expect(requested.single.path, '/products/search');
    expect(requested.single.queryParameters['q'], 'watch');
    expect(requested.single.queryParameters['limit'], '0');
    expect(products.single.title, 'Watch');
  });

  test('searchProducts with a blank query makes no request', () async {
    final dataSource = buildDataSource((request) async {
      requested.add(request.url);
      return http.Response('{"products":[]}', 200);
    });

    final products = await dataSource.searchProducts('   ');

    expect(products, isEmpty);
    expect(requested, isEmpty);
  });

  test('fetchCategoryIndex counts products and keeps one cover per category',
      () async {
    final dataSource = buildDataSource((request) async {
      requested.add(request.url);
      return http.Response(
        '{"products":['
        '{"category":"beauty","thumbnail":"https://cdn.example/a.webp"},'
        '{"category":"beauty","thumbnail":"https://cdn.example/b.webp"},'
        '{"category":"laptops","thumbnail":"https://cdn.example/c.webp"},'
        '{"category":"laptops","thumbnail":""}'
        ']}',
        200,
      );
    });

    final index = await dataSource.fetchCategoryIndex();

    expect(index.countFor('beauty'), 2);
    expect(index.countFor('laptops'), 2);
    expect(index.countFor('unknown'), 0);
    expect(index.coverFor('beauty'), 'https://cdn.example/a.webp');
    expect(index.coverFor('laptops'), 'https://cdn.example/c.webp');
    expect(index.countForAll(<String>['beauty', 'laptops']), 4);
    expect(requested.single.queryParameters['select'], 'category,thumbnail');
  });

  test('a 5xx response becomes a server ApiException', () async {
    final dataSource = buildDataSource(
      (request) async => http.Response('oops', 503),
    );

    expect(
      dataSource.fetchCategories(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.server,
        ),
      ),
    );
  });

  test('broken JSON becomes a parse ApiException', () async {
    final dataSource = buildDataSource(
      (request) async => http.Response('not json', 200),
    );

    expect(
      dataSource.fetchCategories(),
      throwsA(
        isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.parse),
      ),
    );
  });

  test('a transport failure becomes a network ApiException', () async {
    final dataSource = buildDataSource(
      (request) async => throw http.ClientException('offline'),
    );

    expect(
      dataSource.fetchCategories(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.network,
        ),
      ),
    );
  });
}
