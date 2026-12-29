/// Centralized API endpoints and network settings for DummyJSON.
///
/// Keeping every URL here ensures widgets, cubits, and tests never hardcode
/// request paths.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';
  static const String productsPath = '/products';

  static String productByIdPath(int id) => '/products/$id';

  static const int defaultListLimit = 20;
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
