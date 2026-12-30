import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/data/auth_repository.dart';
import 'package:luxecart/features/home/cubit/home_cubit.dart';
import 'package:luxecart/features/home/models/product.dart';
import 'package:luxecart/features/home/repository/home_repository.dart';
import 'package:luxecart/main.dart';
import 'package:luxecart/modules/cart/features/cart/cubit/cart_cubit.dart';
import 'package:luxecart/modules/categories/features/categories/data/models/category_index.dart';
import 'package:luxecart/modules/categories/features/categories/data/models/category_model.dart';
import 'package:luxecart/modules/categories/features/categories/data/models/product_model.dart'
    as category;
import 'package:luxecart/modules/categories/features/categories/data/repositories/categories_repository.dart';
import 'package:luxecart/modules/details/features/product_details/data/models/product_model.dart'
    as detail;
import 'package:luxecart/modules/details/features/product_details/data/repositories/product_details_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_cart_repository.dart';

class FakeAuth extends AuthRepository {
  @override
  Future<SessionStatus> restoreSession() async => SessionStatus.active;
  @override
  Future<void> logout() async {}
}

class FakeHome extends HomeRepository {
  @override
  Future<List<Product>> getProducts() async => const [
        Product(
            id: 'p1',
            name: 'Cotton T-Shirt',
            category: 'Fashion',
            price: 2251,
            rating: 4,
            imageUrl: 'https://example.com/a.jpg'),
      ];
}

class FakeCategories implements CategoriesRepository {
  static const _products = [
    category.ProductModel(id: '7', title: 'Preview Watch', price: 10, stock: 3),
  ];
  @override
  Future<List<CategoryModel>> getCategories() async =>
      const [CategoryModel(slug: 'beauty', name: 'Beauty')];
  @override
  Future<CategoryIndex> getCategoryIndex() async => const CategoryIndex();
  @override
  Future<List<category.ProductModel>> getProducts({String? categorySlug}) async =>
      _products;
  @override
  Future<List<category.ProductModel>> searchProducts(String query) async =>
      _products;
}

class FakeDetails implements ProductDetailsRepository {
  static const _product = detail.ProductModel(
    id: '7',
    title: 'Preview Watch',
    description: 'A watch.',
    category: 'watches',
    price: 10,
    rating: 4,
    stock: 3,
  );
  @override
  Future<List<detail.ProductModel>> getProducts(
          {int limit = 20, int skip = 0}) async =>
      const [_product];
  @override
  Future<detail.ProductModel> getProductById(String id) async => _product;
}

/// Lets futures and page transitions finish without waiting on spinners.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

NavigatorState nav(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

void main() {
  testWidgets('every screen is reachable and wired', (tester) async {
    tester.view.physicalSize = const Size(1200, 2700);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'onboarding_done': true});

    final cartRepository = FakeCartRepository();

    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => FakeAuth()),
        RepositoryProvider<CategoriesRepository>(
            create: (_) => FakeCategories()),
        RepositoryProvider<ProductDetailsRepository>(
            create: (_) => FakeDetails()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CartCubit(cartRepository)),
          BlocProvider(create: (_) => HomeCubit(FakeHome())),
        ],
        child: const App(),
      ),
    ));
    await settle(tester);
    expect(find.text('Featured Products'), findsOneWidget, reason: 'home');

    await tester.tap(find.text('See All').at(1));
    await settle(tester);
    expect(find.text('All Products'), findsOneWidget);
    nav(tester).pop();
    await settle(tester);

    await tester.enterText(find.byType(TextField).first, 'shirt');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.text('Search Results'), findsOneWidget);
    nav(tester).pop();
    await settle(tester);

    await tester.tap(find.text('Categories').last);
    await settle(tester);
    expect(find.text('Explore all products'), findsOneWidget);
    await tester.tap(find.text('Explore all products'));
    await settle(tester);
    await tester.tap(find.text('Preview Watch'));
    await settle(tester);
    expect(find.text('Customer reviews', skipOffstage: false), findsOneWidget,
        reason: 'details');
    await tester.ensureVisible(find.text('Add to cart'));
    await settle(tester);
    await tester.tap(find.text('Add to cart'));
    await settle(tester);
    expect(find.text('Preview Watch added to your bag'), findsOneWidget);
    nav(tester).popUntil(ModalRoute.withName(Routes.home));
    await settle(tester);

    await tester.tap(find.text('Cart').last);
    await settle(tester);
    expect(find.text('Cart'), findsWidgets);
    nav(tester).pop();
    await settle(tester);

    await tester.tap(find.text('Profile').last);
    await settle(tester);
    expect(find.text('الملف الشخصي'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings));
    await settle(tester);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
