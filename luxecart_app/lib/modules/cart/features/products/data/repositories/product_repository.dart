import '../datasources/product_remote_data_source.dart';
import '../models/product_summary.dart';

abstract interface class ProductRepository {
  Future<List<ProductSummary>> list({String? searchTerm, int page, int pageSize});
  Future<String> create(CreateProductRequest request);
  Future<void> delete(String productId);
}

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<List<ProductSummary>> list({
    String? searchTerm,
    int page = 1,
    int pageSize = 20,
  }) =>
      _remote.list(searchTerm: searchTerm, page: page, pageSize: pageSize);

  @override
  Future<String> create(CreateProductRequest request) => _remote.create(request);

  @override
  Future<void> delete(String productId) => _remote.delete(productId);
}
