import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_details_app/core/errors/api_exception.dart';
import 'package:product_details_app/core/network/api_client.dart';
import 'package:product_details_app/features/product_details/data/datasources/product_details_remote_datasource.dart';
import 'package:product_details_app/features/product_details/data/repositories/product_details_repository.dart';

class _StubApiClient extends ApiClient {
  _StubApiClient({this.response, this.error});

  final dynamic response;
  final Object? error;
  String? lastPath;
  Map<String, dynamic>? lastQueryParameters;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    lastPath = path;
    lastQueryParameters = queryParameters;
    if (error != null) throw error!;
    return response;
  }
}

void main() {
  group('DummyJsonProductDetailsRepository', () {
    test('requests /products and parses product list', () async {
      final client = _StubApiClient(
        response: {
          'products': [
            {
              'id': 1,
              'title': 'Pocket Speaker',
              'price': 49,
              'category': 'tech',
              'rating': 4.4,
              'stock': 5,
            },
          ],
        },
      );
      final repository = DummyJsonProductDetailsRepository(
        remoteDatasource: ProductDetailsRemoteDatasource(apiClient: client),
      );

      final products = await repository.getProducts(limit: 10, skip: 0);

      expect(client.lastPath, '/products');
      expect(client.lastQueryParameters, {'limit': 10, 'skip': 0});
      expect(products.length, 1);
      expect(products.first.title, 'Pocket Speaker');
    });

    test('requests /products/{id} for single product details', () async {
      final client = _StubApiClient(
        response: {
          'id': 42,
          'title': 'Wireless Headphones',
          'price': 129.99,
          'category': 'audio',
          'rating': 4.8,
          'stock': 9,
        },
      );
      final repository = DummyJsonProductDetailsRepository(
        remoteDatasource: ProductDetailsRemoteDatasource(apiClient: client),
      );

      final product = await repository.getProductById(42);

      expect(client.lastPath, '/products/42');
      expect(product.id, 42);
      expect(product.title, 'Wireless Headphones');
    });

    test('throws ApiException.parse on malformed payload', () async {
      final client = _StubApiClient(response: {'unexpected': true});
      final repository = DummyJsonProductDetailsRepository(
        remoteDatasource: ProductDetailsRemoteDatasource(apiClient: client),
      );

      await expectLater(
        repository.getProducts(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.parse,
          ),
        ),
      );
    });

    test('throws ApiException.notFound when products list is empty', () async {
      final client = _StubApiClient(response: {'products': <dynamic>[]});
      final repository = DummyJsonProductDetailsRepository(
        remoteDatasource: ProductDetailsRemoteDatasource(apiClient: client),
      );

      await expectLater(
        repository.getProducts(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.notFound,
          ),
        ),
      );
    });
  });
}
