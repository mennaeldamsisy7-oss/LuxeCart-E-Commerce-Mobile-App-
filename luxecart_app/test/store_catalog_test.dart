import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/core/store_catalog.dart';
import 'package:luxecart/features/home/repository/home_repository.dart';
import 'package:luxecart/modules/categories/features/categories/data/repositories/store_categories_repository.dart';
import 'package:luxecart/modules/details/features/product_details/data/repositories/store_product_details_repository.dart';

/// Answers with the response shape captured by the cart module's test.
class FakeApi implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final page = options.queryParameters['page'] as int;
    return ResponseBody.fromString(
      jsonEncode({
        'items': [
          {
            'id': 'id-$page',
            'name': 'Shirt $page',
            'description': 'Cotton',
            'coverPictureUrl': 'https://example.com/a.jpg',
            'productPictures': null,
            'price': 100,
            'stock': 3,
            'rating': 0,
            'discountPercentage': 10,
            'categories': ['shirts'],
          }
        ],
        'hasNextPage': page < 2,
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final catalog = StoreCatalog(dio: Dio()..httpClientAdapter = FakeApi());

  test('home, categories and details share ids, prices and pages', () async {
    final home = await HomeRepository(catalog: catalog).getProducts();
    final categories = StoreCategoriesRepository(catalog);
    final details = StoreProductDetailsRepository(catalog);

    expect(home.map((p) => p.id), ['id-1', 'id-2']);
    expect(home.first.price, 90);
    expect((await categories.getCategories()).single.slug, 'shirts');
    expect((await categories.getCategoryIndex()).countFor('shirts'), 2);
    expect((await categories.searchProducts('shirt 2')).single.id, 'id-2');
    final product = await details.getProductById('id-2');
    expect(product.title, 'Shirt 2');
    expect(product.price, 90);
    expect(product.displayImages, ['https://example.com/a.jpg']);
  });
}
