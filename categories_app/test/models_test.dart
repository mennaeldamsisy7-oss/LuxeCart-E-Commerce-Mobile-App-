import 'package:ecommerce_categories/features/categories/data/models/category_model.dart';
import 'package:ecommerce_categories/features/categories/data/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryModel', () {
    test('parses the object shape returned today', () {
      final category = CategoryModel.tryFromJsonValue(<String, dynamic>{
        'slug': 'home-decoration',
        'name': 'Home Decoration',
        'url': 'https://dummyjson.com/products/category/home-decoration',
      });

      expect(category, isNotNull);
      expect(category!.slug, 'home-decoration');
      expect(category.name, 'Home Decoration');
    });

    test('parses the bare slug shape older deployments returned', () {
      final category = CategoryModel.tryFromJsonValue('kitchen-accessories');

      expect(category!.slug, 'kitchen-accessories');
      expect(category.name, 'Kitchen Accessories');
    });

    test('builds a readable name when the API omits it', () {
      final category = CategoryModel.tryFromJsonValue(<String, dynamic>{
        'slug': 'womens-bags',
      });

      expect(category!.name, 'Womens Bags');
    });

    test('rejects payloads it cannot understand', () {
      expect(CategoryModel.tryFromJsonValue(42), isNull);
      expect(CategoryModel.tryFromJsonValue(<String, dynamic>{}), isNull);
      expect(CategoryModel.tryFromJsonValue(''), isNull);
    });
  });

  group('ProductModel', () {
    test('parses a full payload', () {
      final product = ProductModel.fromJson(<String, dynamic>{
        'id': 1,
        'title': 'Essence Mascara Lash Princess',
        'price': 9.99,
        'discountPercentage': 10.48,
        'rating': 2.56,
        'stock': 99,
        'brand': 'Essence',
        'category': 'beauty',
        'thumbnail': 'https://cdn.example/thumb.webp',
        'availabilityStatus': 'In Stock',
      });

      expect(product.id, 1);
      expect(product.title, 'Essence Mascara Lash Princess');
      expect(product.price, 9.99);
      expect(product.brand, 'Essence');
      expect(product.rating, 2.56);
      expect(product.stock, 99);
      expect(product.hasDiscount, isTrue);
      expect(product.isOutOfStock, isFalse);
    });

    test('falls back to the first image when thumbnail is missing', () {
      final product = ProductModel.fromJson(<String, dynamic>{
        'id': 7,
        'title': 'Laptop',
        'price': 100,
        'images': <String>['https://cdn.example/1.webp'],
      });

      expect(product.thumbnail, 'https://cdn.example/1.webp');
    });

    test('survives missing and mistyped fields', () {
      final product = ProductModel.fromJson(<String, dynamic>{
        'id': '12',
        'price': '19.99',
        'stock': null,
      });

      expect(product.id, 12);
      expect(product.price, 19.99);
      expect(product.stock, 0);
      expect(product.title, 'Untitled product');
      expect(product.brand, isNull);
      expect(product.thumbnail, isNull);
      expect(product.hasDiscount, isFalse);
      expect(product.isOutOfStock, isTrue);
    });

    test('computes the price after the API discount', () {
      const product = ProductModel(
        id: 1,
        title: 'Item',
        price: 20,
        discountPercentage: 25,
      );

      expect(product.discountedPrice, 15);
      expect(product.price, 20);
    });
  });
}
