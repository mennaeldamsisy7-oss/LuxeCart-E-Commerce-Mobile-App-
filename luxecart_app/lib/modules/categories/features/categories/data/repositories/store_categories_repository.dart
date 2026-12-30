import '../../../../../../core/store_catalog.dart';
import '../../../../core/errors/api_exception.dart';
import '../models/category_index.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import 'categories_repository.dart';

class StoreCategoriesRepository implements CategoriesRepository {
  StoreCategoriesRepository(this._catalog);

  final StoreCatalog _catalog;

  Future<List<Map<String, dynamic>>> _rows() async {
    try {
      return await _catalog.fetchAll();
    } catch (_) {
      throw ApiException.network();
    }
  }

  static ProductModel _product(Map<String, dynamic> row) => ProductModel.fromJson({
        ...row,
        'title': row['name'],
        'thumbnail': row['coverPictureUrl'],
        'category': StoreCatalog.categoryOf(row),
      });

  @override
  Future<List<CategoryModel>> getCategories() async {
    final names = (await _rows()).map(StoreCatalog.categoryOf).toSet().toList()
      ..sort();
    return [for (final name in names) CategoryModel(slug: name, name: name)];
  }

  @override
  Future<CategoryIndex> getCategoryIndex() async {
    final covers = <String, String>{};
    final counts = <String, int>{};
    for (final row in await _rows()) {
      final slug = StoreCatalog.categoryOf(row);
      counts[slug] = (counts[slug] ?? 0) + 1;
      final cover = row['coverPictureUrl'];
      if (cover is String && cover.isNotEmpty) covers.putIfAbsent(slug, () => cover);
    }
    return CategoryIndex(covers: covers, counts: counts);
  }

  @override
  Future<List<ProductModel>> getProducts({String? categorySlug}) async =>
      (await _rows())
          .where((row) =>
              categorySlug == null ||
              categorySlug.isEmpty ||
              StoreCatalog.categoryOf(row) == categorySlug)
          .map(_product)
          .toList();

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final needle = query.toLowerCase();
    return (await _rows())
        .where((row) => '${row['name']} ${row['description']}'
            .toLowerCase()
            .contains(needle))
        .map(_product)
        .toList();
  }
}
