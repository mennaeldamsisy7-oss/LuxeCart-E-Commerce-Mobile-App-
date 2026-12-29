/// Every endpoint used by the Categories feature lives here.
/// No widget or cubit builds a URL by hand.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  static const String categoriesPath = '/products/categories';
  static const String productsPath = '/products';
  static const String searchPath = '/products/search';

  /// `{slug}` is the category slug returned by the categories endpoint.
  static String productsByCategoryPath(String slug) =>
      '/products/category/$slug';

  /// DummyJSON treats `limit=0` as "return everything". The Categories
  /// feature does not paginate, so product lists are requested in one call.
  static const int allItemsLimit = 0;

  static const Duration requestTimeout = Duration(seconds: 20);
}
