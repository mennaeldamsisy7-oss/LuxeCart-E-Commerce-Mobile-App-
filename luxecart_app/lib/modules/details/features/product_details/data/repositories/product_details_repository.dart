import '../models/product_model.dart';

/// Repository contract abstracting product fetching for the Cubit and tests.
abstract class ProductDetailsRepository {
  Future<List<ProductModel>> getProducts({
    int limit = 20,
    int skip = 0,
  });

  Future<ProductModel> getProductById(String id);
}
