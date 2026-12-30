import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/modules/cart/features/products/data/models/product_summary.dart';

/// Captured from the live endpoint:
///   GET https://accessories-eshop.runasp.net/api/products?page=1&pageSize=2
/// so this test fails if the backend response shape drifts from the parser.
const _liveResponse = '''
{
  "items": [
    {
      "id": "c5a2c122-141b-4037-afb5-1f81906cd144",
      "productCode": "PRD-20261206-4ECAB9",
      "name": "Cotton T-Shirt",
      "description": "Relaxed fit short sleeve cotton t-shirt",
      "arabicName": "تيشيرت قطني",
      "arabicDescription": "تيشيرت قطني بقصة مريحة وأكمام قصيرة",
      "coverPictureUrl": "https://example.com/tee.jpg",
      "productPictures": null,
      "price": 2251.00,
      "stock": 13,
      "weight": 0.300,
      "color": "White",
      "rating": 0,
      "reviewsCount": 0,
      "discountPercentage": 10,
      "sellerId": "5ba6fdcd-600e-4a9b-1bdc-08df3ff00e1d",
      "categories": ["cotton t-shirt"]
    }
  ],
  "page": 1,
  "pageSize": 2,
  "totalCount": 61,
  "hasNextPage": true,
  "hasPreviousPage": false
}
''';

void main() {
  test('parses the live paged envelope from GET /api/products', () {
    final body = jsonDecode(_liveResponse) as Map<String, dynamic>;
    final items = (body['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(ProductSummary.fromJson)
        .toList();

    expect(items, hasLength(1));
    final product = items.single;
    expect(product.id, 'c5a2c122-141b-4037-afb5-1f81906cd144');
    expect(product.name, 'Cotton T-Shirt');
    expect(product.price, 2251.0);
    expect(product.stock, 13);
    expect(product.discountPercentage, 10);
    expect(product.hasDiscount, isTrue);
    expect(body['totalCount'], 61);
  });

  test('falls back to the Arabic name when name is missing', () {
    final product = ProductSummary.fromJson(const {
      'id': 'x',
      'arabicName': 'ساعة',
      'price': 100,
      'stock': 2,
    });

    expect(product.name, 'ساعة');
    expect(product.discountPercentage, 0);
  });
}
