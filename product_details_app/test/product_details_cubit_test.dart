import 'package:flutter_test/flutter_test.dart';
import 'package:product_details_app/core/errors/api_exception.dart';
import 'package:product_details_app/features/product_details/cubit/product_details_cubit.dart';
import 'package:product_details_app/features/product_details/cubit/product_details_state.dart';
import 'package:product_details_app/features/product_details/data/models/product_model.dart';
import 'package:product_details_app/features/product_details/data/models/product_review_model.dart';
import 'package:product_details_app/features/product_details/data/repositories/product_details_repository.dart';

class _FakeRepository implements ProductDetailsRepository {
  _FakeRepository({this.products = const [], this.error});

  final List<ProductModel> products;
  final ApiException? error;

  @override
  Future<List<ProductModel>> getProducts({int limit = 20, int skip = 0}) async {
    if (error != null) throw error!;
    return products;
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    if (error != null) throw error!;
    return products.firstWhere((item) => item.id == id);
  }
}

const _sampleProduct = ProductModel(
  id: 1,
  title: 'Pocket Speaker',
  description:
      'A portable wireless speaker small enough to take on a weekend away.',
  category: 'tech',
  price: 49,
  rating: 4.4,
  stock: 3,
  images: [
    'https://cdn.dummyjson.com/speaker-1.png',
    'https://cdn.dummyjson.com/speaker-2.png',
    'https://cdn.dummyjson.com/speaker-3.png',
  ],
  reviews: [
    ProductReviewModel(
      rating: 5,
      comment: 'Just as described. I would order it again.',
      reviewerName: 'Sam Roberts',
    ),
  ],
);

void main() {
  group('ProductDetailsCubit', () {
    test('loads first product and catalog successfully', () async {
      final cubit = ProductDetailsCubit(
        repository: _FakeRepository(products: const [_sampleProduct]),
      );

      await cubit.load();

      expect(cubit.state.status, ProductDetailsStatus.loaded);
      expect(cubit.state.product, _sampleProduct);
      expect(cubit.state.catalog.length, 1);
      expect(cubit.state.quantity, 1);
      expect(cubit.state.selectedImageIndex, 0);

      await cubit.close();
    });

    test('emits failure state with user-friendly message on API error', () async {
      final cubit = ProductDetailsCubit(
        repository: _FakeRepository(error: ApiException.network()),
      );

      await cubit.load();

      expect(cubit.state.status, ProductDetailsStatus.failure);
      expect(
        cubit.state.errorMessage,
        'No internet connection. Check your network and try again.',
      );

      await cubit.close();
    });

    test('clamps quantity between 1 and available stock', () async {
      final cubit = ProductDetailsCubit(
        repository: _FakeRepository(products: const [_sampleProduct]),
        initialProduct: _sampleProduct,
      );

      cubit.decrementQuantity();
      expect(cubit.state.quantity, 1);

      cubit.incrementQuantity();
      cubit.incrementQuantity();
      cubit.incrementQuantity();
      expect(cubit.state.quantity, 3);

      cubit.decrementQuantity();
      expect(cubit.state.quantity, 2);

      final added = cubit.addToCart();
      expect(added, 2);
      expect(cubit.state.cartCount, 2);

      await cubit.close();
    });

    test('selectImage clamps index inside product displayImages bounds', () async {
      final cubit = ProductDetailsCubit(
        repository: _FakeRepository(products: const [_sampleProduct]),
        initialProduct: _sampleProduct,
      );

      cubit.selectImage(2);
      expect(cubit.state.selectedImageIndex, 2);

      cubit.selectImage(99);
      expect(cubit.state.selectedImageIndex, 2);

      cubit.selectImage(-5);
      expect(cubit.state.selectedImageIndex, 0);

      await cubit.close();
    });
  });
}
