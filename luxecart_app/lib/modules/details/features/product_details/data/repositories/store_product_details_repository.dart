import '../../../../../../core/store_catalog.dart';
import '../../../../core/errors/api_exception.dart';
import '../models/product_model.dart';
import 'product_details_repository.dart';

class StoreProductDetailsRepository implements ProductDetailsRepository {
  StoreProductDetailsRepository(this._catalog);

  final StoreCatalog _catalog;

  Future<List<ProductModel>> _all() async {
    try {
      final rows = await _catalog.fetchAll();
      return rows.map((row) {
        final pictures = row['productPictures'];
        return ProductModel.fromJson({
          ...row,
          'title': row['name'],
          'price': StoreCatalog.finalPrice(row),
          'category': StoreCatalog.categoryOf(row),
          'thumbnail': row['coverPictureUrl'],
          'images': [
            row['coverPictureUrl'],
            if (pictures is List) ...pictures.whereType<String>(),
          ],
        });
      }).toList();
    } catch (_) {
      throw ApiException.network();
    }
  }

  @override
  Future<List<ProductModel>> getProducts({int limit = 20, int skip = 0}) async =>
      (await _all()).skip(skip).take(limit).toList();

  @override
  Future<ProductModel> getProductById(String id) async {
    for (final product in await _all()) {
      if (product.id == id) return product;
    }
    throw ApiException.notFound();
  }
}
