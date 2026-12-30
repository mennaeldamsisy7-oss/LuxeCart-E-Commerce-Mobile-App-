import 'package:luxecart/modules/cart/core/network/api_exception.dart';
import 'package:luxecart/modules/cart/features/products/data/models/product_summary.dart';
import 'package:luxecart/modules/cart/features/products/data/repositories/product_repository.dart';

ProductSummary buildProduct({
  String id = 'product-1',
  String name = 'Leather tote',
  double price = 100,
  int stock = 5,
}) {
  return ProductSummary(
    id: id,
    name: name,
    coverPictureUrl: '',
    price: price,
    stock: stock,
  );
}

class FakeProductRepository implements ProductRepository {
  FakeProductRepository({List<ProductSummary>? products})
      : _products = [...?products];

  final List<ProductSummary> _products;
  ApiException? failure;
  int createCalls = 0;
  int deleteCalls = 0;

  void _throwIfFailing() {
    final error = failure;
    if (error != null) throw error;
  }

  @override
  Future<List<ProductSummary>> list({
    String? searchTerm,
    int page = 1,
    int pageSize = 20,
  }) async {
    _throwIfFailing();
    return List.of(_products);
  }

  @override
  Future<String> create(CreateProductRequest request) async {
    _throwIfFailing();
    createCalls++;
    final created = buildProduct(
      id: 'product-${_products.length + 1}',
      name: request.name,
      price: request.price,
      stock: request.stock,
    );
    _products.add(created);
    return created.id;
  }

  @override
  Future<void> delete(String productId) async {
    _throwIfFailing();
    deleteCalls++;
    _products.removeWhere((product) => product.id == productId);
  }
}
