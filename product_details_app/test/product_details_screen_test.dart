import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_details_app/core/errors/api_exception.dart';
import 'package:product_details_app/core/theme/app_theme.dart';
import 'package:product_details_app/features/product_details/cubit/product_details_cubit.dart';
import 'package:product_details_app/features/product_details/data/models/product_model.dart';
import 'package:product_details_app/features/product_details/data/models/product_review_model.dart';
import 'package:product_details_app/features/product_details/data/repositories/product_details_repository.dart';
import 'package:product_details_app/features/product_details/presentation/screens/product_details_screen.dart';

class _WidgetTestRepository implements ProductDetailsRepository {
  _WidgetTestRepository({this.product, this.error});

  final ProductModel? product;
  final ApiException? error;

  @override
  Future<List<ProductModel>> getProducts({int limit = 20, int skip = 0}) async {
    if (error != null) throw error!;
    return [if (product != null) product!];
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    if (error != null) throw error!;
    return product!;
  }
}

const _pocketSpeaker = ProductModel(
  id: 1,
  title: 'Pocket Speaker',
  description:
      'A portable wireless speaker small enough to take on a weekend away.',
  category: 'tech',
  price: 49.0,
  rating: 4.4,
  stock: 5,
  reviews: [
    ProductReviewModel(
      rating: 5.0,
      comment: 'Just as described. I would order it again.',
      reviewerName: 'Sam Roberts',
    ),
    ProductReviewModel(
      rating: 4.0,
      comment: 'Good quality and easy to use.',
      reviewerName: 'Jordan Lee',
    ),
  ],
);

Widget _buildTestWidget({
  required ProductDetailsRepository repository,
  ProductModel? initialProduct,
  AddToCartCallback? onAddToCart,
}) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: BlocProvider(
      create: (_) => ProductDetailsCubit(
        repository: repository,
        initialProduct: initialProduct,
      ),
      child: ProductDetailsScreen(onAddToCart: onAddToCart),
    ),
  );
}

void main() {
  testWidgets('renders product details, reviews, and handles cart interaction',
      (tester) async {
    tester.view.physicalSize = const Size(412, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    ProductModel? addedProduct;
    int? addedQuantity;

    await tester.pumpWidget(
      _buildTestWidget(
        repository: _WidgetTestRepository(product: _pocketSpeaker),
        initialProduct: _pocketSpeaker,
        onAddToCart: (product, quantity) {
          addedProduct = product;
          addedQuantity = quantity;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('E-COMO.'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Studio'), findsOneWidget);
    expect(find.text('TECH'), findsOneWidget);
    expect(find.text('Pocket Speaker'), findsOneWidget);
    expect(find.text('\$49.00'), findsOneWidget);
    expect(find.text('4.4'), findsOneWidget);
    expect(find.text('Add to cart'), findsOneWidget);
    expect(find.text('Customer reviews'), findsOneWidget);
    expect(find.text('Sam R.'), findsOneWidget);
    expect(find.text('Jordan L.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('qty_increment')));
    await tester.tap(find.byKey(const Key('qty_increment')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('add_to_cart_button')));
    await tester.tap(find.byKey(const Key('add_to_cart_button')));
    await tester.pump();

    expect(addedProduct, _pocketSpeaker);
    expect(addedQuantity, 2);
    expect(find.text('Added 2 × Pocket Speaker to cart'), findsOneWidget);
  });

  testWidgets('shows error view and retry button when API fails',
      (tester) async {
    final repository = _WidgetTestRepository(error: ApiException.network());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider(
          create: (_) => ProductDetailsCubit(repository: repository)..load(),
          child: const ProductDetailsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Unable to load product'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
