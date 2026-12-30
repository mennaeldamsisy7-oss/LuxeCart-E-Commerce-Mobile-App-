import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/modules/cart/core/network/api_exception.dart';
import 'package:luxecart/modules/cart/features/products/cubit/product_management_cubit.dart';
import 'package:luxecart/modules/cart/features/products/cubit/product_management_state.dart';
import 'package:luxecart/modules/cart/features/products/data/models/product_summary.dart';

import 'fakes/fake_product_repository.dart';

CreateProductRequest buildRequest({String name = 'Silk scarf'}) {
  return CreateProductRequest(
    sellerId: 'seller-1',
    name: name,
    description: 'Hand finished',
    nameArabic: 'وشاح',
    descriptionArabic: 'حرير',
    coverPictureUrl: 'https://example.com/cover.jpg',
    price: 250,
    stock: 4,
    weight: 120,
    color: 'gold',
    discountPercentage: 10,
    categoryIds: const ['category-1'],
    productPictureUrls: const [],
  );
}

void main() {
  group('ProductManagementCubit.loadProducts', () {
    test('lists the seller products', () async {
      final cubit = ProductManagementCubit(
        FakeProductRepository(products: [buildProduct()]),
      );

      await cubit.loadProducts();

      expect(cubit.state.status, ProductListStatus.success);
      expect(cubit.state.products, hasLength(1));
    });

    test('no products is an empty state, not a failure', () async {
      final cubit = ProductManagementCubit(FakeProductRepository());

      await cubit.loadProducts();

      expect(cubit.state.status, ProductListStatus.empty);
    });

    test('a failure keeps the message for the screen', () async {
      final repository = FakeProductRepository()
        ..failure = const ApiException('Not allowed');
      final cubit = ProductManagementCubit(repository);

      await cubit.loadProducts();

      expect(cubit.state.status, ProductListStatus.failure);
      expect(cubit.state.errorMessage, 'Not allowed');
    });
  });

  group('ProductManagementCubit.createProduct', () {
    test('creates the product, reloads the list and clears isSubmitting',
        () async {
      final repository = FakeProductRepository();
      final cubit = ProductManagementCubit(repository);

      final created = await cubit.createProduct(buildRequest());

      expect(created, isTrue);
      expect(repository.createCalls, 1);
      expect(cubit.state.products.single.name, 'Silk scarf');
      expect(cubit.state.isSubmitting, isFalse);
    });

    test('a rejected product returns false and keeps the message', () async {
      final repository = FakeProductRepository()
        ..failure = const ApiException('Missing category');
      final cubit = ProductManagementCubit(repository);

      final created = await cubit.createProduct(buildRequest());

      expect(created, isFalse);
      expect(cubit.state.errorMessage, 'Missing category');
      expect(cubit.state.isSubmitting, isFalse);
    });
  });

  group('ProductManagementCubit.deleteProduct', () {
    test('deletes the product and refreshes the list', () async {
      final repository = FakeProductRepository(
        products: [buildProduct(), buildProduct(id: 'product-2')],
      );
      final cubit = ProductManagementCubit(repository);
      await cubit.loadProducts();

      await cubit.deleteProduct('product-1');

      expect(repository.deleteCalls, 1);
      expect(cubit.state.products, hasLength(1));
      expect(cubit.state.deletingId, isNull);
    });
  });
}
