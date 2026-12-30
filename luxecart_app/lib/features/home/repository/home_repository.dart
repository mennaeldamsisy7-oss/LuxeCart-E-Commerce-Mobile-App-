import '../../../core/store_catalog.dart';
import '../models/product.dart';

class HomeRepository {
  HomeRepository({StoreCatalog? catalog}) : _catalog = catalog ?? StoreCatalog();

  final StoreCatalog _catalog;

  Future<List<Product>> getProducts() async =>
      (await _catalog.fetchAll()).map(Product.fromJson).toList();
}
