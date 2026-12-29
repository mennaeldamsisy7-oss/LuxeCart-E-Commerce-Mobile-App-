import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../datasources/product_details_remote_datasource.dart';
import '../models/product_model.dart';

/// Repository contract abstracting product fetching for the Cubit and tests.
abstract class ProductDetailsRepository {
  Future<List<ProductModel>> getProducts({
    int limit = ApiConstants.defaultListLimit,
    int skip = 0,
  });

  Future<ProductModel> getProductById(int id);
}

/// Default implementation backed by DummyJSON.
class DummyJsonProductDetailsRepository implements ProductDetailsRepository {
  DummyJsonProductDetailsRepository({
    required ProductDetailsRemoteDatasource remoteDatasource,
  }) : _remoteDatasource = remoteDatasource;

  final ProductDetailsRemoteDatasource _remoteDatasource;

  @override
  Future<List<ProductModel>> getProducts({
    int limit = ApiConstants.defaultListLimit,
    int skip = 0,
  }) async {
    final products = await _remoteDatasource.fetchProducts(
      limit: limit,
      skip: skip,
    );
    if (products.isEmpty) {
      throw ApiException.notFound();
    }
    return products;
  }

  @override
  Future<ProductModel> getProductById(int id) {
    return _remoteDatasource.fetchProductById(id);
  }
}
