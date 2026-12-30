import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/data/auth_repository.dart';
import 'package:luxecart/features/home/cubit/home_cubit.dart';
import 'package:luxecart/features/home/models/product.dart';
import 'package:luxecart/features/home/repository/home_repository.dart';
import 'package:luxecart/main.dart';
import 'package:luxecart/modules/cart/features/cart/cubit/cart_cubit.dart';
import 'package:luxecart/modules/cart/features/cart/data/models/cart_item.dart';
import 'package:luxecart/modules/cart/features/products/data/models/product_summary.dart';
import 'package:luxecart/modules/cart/features/products/data/repositories/product_repository.dart';
import 'package:luxecart/modules/categories/features/categories/data/repositories/categories_repository.dart';
import 'package:luxecart/modules/details/features/product_details/data/models/product_model.dart'
    as detail;
import 'package:luxecart/modules/details/features/product_details/data/repositories/product_details_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_cart_repository.dart';
import '../fakes/fake_product_repository.dart';
import '../navigation_test.dart' show FakeAuth, FakeCategories;

final boundary = GlobalKey();
late String base;

/// Sample catalogue: name, picture, category, price.
const sample = [
  ('Leather Tote', 'bag', 'Bags', 1450.0),
  ('Classic Watch', 'watch', 'Watches', 2300.0),
  ('Navy T-Shirt', 'shirt', 'Fashion', 480.0),
  ('Sunglasses', 'glasses', 'Accessories', 750.0),
];

class SampleHome extends HomeRepository {
  @override
  Future<List<Product>> getProducts() async => [
        for (var i = 0; i < sample.length; i++)
          Product(
            id: '$i',
            name: sample[i].$1,
            category: sample[i].$3,
            price: sample[i].$4,
            rating: 4.5,
            imageUrl: '$base/${sample[i].$2}.png',
          ),
      ];
}

class SampleDetails implements ProductDetailsRepository {
  detail.ProductModel get _product => detail.ProductModel.fromJson({
        'id': '1',
        'title': 'Classic Watch',
        'description':
            'A timeless watch with a clean dial and a comfortable strap.',
        'category': 'Watches',
        'price': 2300,
        'rating': 4.5,
        'stock': 8,
        'thumbnail': '$base/watch.png',
        'images': ['$base/watch.png'],
      });
  @override
  Future<List<detail.ProductModel>> getProducts(
          {int limit = 20, int skip = 0}) async =>
      [_product];
  @override
  Future<detail.ProductModel> getProductById(String id) async => _product;
}

CartItem line(int i, int quantity) => CartItem(
      itemId: 'item-$i',
      productId: '$i',
      productName: sample[i].$1,
      productCoverUrl: '$base/${sample[i].$2}.png',
      productStock: 10,
      quantity: quantity,
      discountPercentage: 0,
      basePricePerUnit: sample[i].$4,
      finalPricePerUnit: sample[i].$4,
      totalPrice: sample[i].$4 * quantity,
    );

/// Loads fonts, which widget tests do not do on their own. With [arabicFont]
/// every family uses that file, because the other fonts have no Arabic letters.
Future<void> loadFonts({String? arabicFont}) async {
  final sdk = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> file(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  final families = <String, List<Future<ByteData>>>{
    for (final entry in manifest)
      entry['family'] as String: [
        for (final font in entry['fonts'] as List)
          rootBundle.load(font['asset'] as String),
      ],
  };
  families['Roboto'] = [
    for (final w in ['Regular', 'Medium', 'Bold']) file('$sdk/Roboto-$w.ttf'),
  ];
  for (final name in families.keys.toList()) {
    if (arabicFont != null && name != 'MaterialIcons') {
      families[name] = [file(arabicFont)];
    }
  }
  families['MaterialIcons'] = [file('$sdk/MaterialIcons-Regular.otf')];
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    entry.value.forEach(loader.addFont);
    await loader.load();
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

NavigatorState nav(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

Future<void> shot(WidgetTester tester, String name) async {
  await settle(tester);
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final out = File('build/shots/$name.png')..createSync(recursive: true);
    out.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// Starts the app on sample data and returns the cart cubit.
Future<CartCubit> startApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'onboarding_done': true});

  // Real HTTP to a local server, so sample product pictures load.
  HttpOverrides.global = null;
  await tester.runAsync(() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      request.response.headers.contentType = ContentType('image', 'png');
      request.response
          .add(File('test/shots${request.uri.path}').readAsBytesSync());
      request.response.close();
    });
    base = 'http://127.0.0.1:${server.port}';
  });

  final cart = CartCubit(FakeCartRepository(items: [line(0, 1), line(1, 2)]));
  await tester.pumpWidget(RepaintBoundary(
    key: boundary,
    child: MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => FakeAuth()),
        RepositoryProvider<CategoriesRepository>(
            create: (_) => FakeCategories()),
        RepositoryProvider<ProductDetailsRepository>(
            create: (_) => SampleDetails()),
        RepositoryProvider<ProductRepository>(
          create: (_) => FakeProductRepository(products: [
            for (var i = 0; i < sample.length; i++)
              ProductSummary(
                id: '$i',
                name: sample[i].$1,
                coverPictureUrl: '$base/${sample[i].$2}.png',
                price: sample[i].$4,
                stock: 10,
              ),
          ]),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cart),
          BlocProvider(create: (_) => HomeCubit(SampleHome())),
        ],
        child: const App(),
      ),
    ),
  ));
  await settle(tester);
  return cart;
}
