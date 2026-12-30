import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/store_catalog.dart';
import 'data/auth_repository.dart';
import 'features/home/cubit/home_cubit.dart';
import 'features/home/repository/home_repository.dart';
import 'features/home/screens/home_screen.dart';
import 'modules/cart/core/network/api_client.dart' as store;
import 'modules/cart/core/theme/app_theme.dart' as cart_theme;
import 'modules/cart/features/cart/cubit/cart_cubit.dart';
import 'modules/cart/features/cart/data/datasources/cart_remote_data_source.dart';
import 'modules/cart/features/cart/data/repositories/cart_repository.dart';
import 'modules/cart/features/cart/presentation/screens/cart_screen.dart';
import 'modules/categories/core/theme/app_theme.dart' as categories_theme;
import 'modules/categories/features/categories/cubit/categories_cubit.dart';
import 'modules/categories/features/categories/cubit/category_search_cubit.dart';
import 'modules/categories/features/categories/data/repositories/categories_repository.dart';
import 'modules/categories/features/categories/data/repositories/store_categories_repository.dart';
import 'modules/categories/features/categories/presentation/screens/categories_screen.dart';
import 'modules/details/features/product_details/cubit/product_details_cubit.dart';
import 'modules/details/features/product_details/data/repositories/product_details_repository.dart';
import 'modules/details/features/product_details/data/repositories/store_product_details_repository.dart';
import 'modules/details/features/product_details/presentation/screens/product_details_screen.dart';
import 'modules/cart/features/products/data/datasources/product_remote_data_source.dart';
import 'modules/cart/features/products/data/repositories/product_repository.dart';
import 'modules/profile/profile_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/verify_email_screen.dart';

const appName = 'LuxeCart';
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

/// Route names.
class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const verify = '/verify';
  static const home = '/home';
  static const categories = '/categories';
  static const cart = '/cart';
  static const profile = '/profile';
  static const details = '/details';
}

void main() {
  final auth = AuthRepository();
  final storeClient = store.ApiClient(
    baseUrl: 'https://accessories-eshop.runasp.net',
    // restoreSession renews an expired token before it is read.
    readAccessToken: () async {
      await auth.restoreSession();
      return (await auth.storage.read())?.access;
    },
  );

  final catalog = StoreCatalog();

  runApp(MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AuthRepository>.value(value: auth),
      RepositoryProvider<CategoriesRepository>(
        create: (_) => StoreCategoriesRepository(catalog),
      ),
      RepositoryProvider<ProductDetailsRepository>(
        create: (_) => StoreProductDetailsRepository(catalog),
      ),
      RepositoryProvider<ProductRepository>(
        create: (_) => ProductRepositoryImpl(
            ProductRemoteDataSource(storeClient.dio)),
      ),
    ],
    // Above MaterialApp so that pushed screens can read them too.
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => CartCubit(
            CartRepositoryImpl(CartRemoteDataSource(storeClient.dio)),
          ),
        ),
        BlocProvider(
            create: (_) => HomeCubit(HomeRepository(catalog: catalog))),
      ],
      child: const App(),
    ),
  ));
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: categories_theme.AppTheme.light(),
      routes: {
          Routes.splash: (_) => const SplashScreen(),
          Routes.onboarding: (_) => const OnboardingScreen(),
          Routes.login: (_) => const LoginScreen(),
          Routes.register: (_) => const RegisterScreen(),
          Routes.verify: (_) => const VerifyEmailScreen(),
          Routes.home: (_) => const HomeScreen(),
          Routes.categories: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (context) => CategoriesCubit(
                        context.read<CategoriesRepository>())
                      ..loadCategories(),
                  ),
                  BlocProvider(
                    create: (context) => CategorySearchCubit(
                        context.read<CategoriesRepository>()),
                  ),
                ],
                child: const CategoriesScreen(),
              ),
          Routes.cart: (_) => Theme(
                data: cart_theme.AppTheme.light,
                child: const CartScreen(),
              ),
          Routes.profile: (_) => const ProfileScreen(),
          Routes.details: (context) {
            // Read here: inherited widgets cannot be listened to in `create`.
            final id = ModalRoute.of(context)!.settings.arguments as String;
            return BlocProvider(
              create: (context) => ProductDetailsCubit(
                repository: context.read<ProductDetailsRepository>(),
                initialProductId: id,
              )..load(),
              child: ProductDetailsScreen(
                showBottomNav: false,
                onAddToCart: (product, quantity) async {
                  final cart = context.read<CartCubit>();
                  final messenger = ScaffoldMessenger.of(context);
                  final added = await cart.addProduct(product.id,
                      quantity: quantity);
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text(added
                          ? '${product.title} added to your bag'
                          : cart.state.errorMessage ??
                              'Could not add this item.'),
                    ));
                },
              ),
            );
          },
        },
    );
  }
}
