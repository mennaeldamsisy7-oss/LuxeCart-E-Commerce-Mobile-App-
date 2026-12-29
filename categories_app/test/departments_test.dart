import 'package:ecommerce_categories/features/categories/data/models/category_index.dart';
import 'package:ecommerce_categories/features/categories/data/models/department.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DepartmentCatalog', () {
    test('has the five LuxeCart departments in order', () {
      expect(
        DepartmentCatalog.all.map((department) => department.title),
        <String>[
          'Fashion & Leather',
          'Timepieces & Eyewear',
          'Audio & Tech',
          'Beauty & Skincare',
          'Home & Lifestyle',
        ],
      );
    });

    test('no category slug is claimed by two departments', () {
      final seen = <String>{};
      for (final department in DepartmentCatalog.all) {
        for (final slug in department.categorySlugs) {
          expect(
            seen.add(slug),
            isTrue,
            reason: '$slug is listed twice',
          );
        }
      }
    });

    test('forCategory finds the owning department', () {
      expect(DepartmentCatalog.forCategory('mens-watches')?.id, 'timepieces');
      expect(DepartmentCatalog.forCategory('beauty')?.id, 'beauty');
      expect(DepartmentCatalog.forCategory('laptops')?.id, 'tech');
      // Categories outside the five departments stay reachable elsewhere.
      expect(DepartmentCatalog.forCategory('motorcycle'), isNull);
    });

    test('product counts come from the live index, never from the catalog',
        () {
      const index = CategoryIndex(
        counts: <String, int>{
          'womens-dresses': 5,
          'mens-shirts': 5,
          'tops': 5,
          'womens-bags': 5,
          'womens-jewellery': 5,
          'mens-shoes': 5,
          'womens-shoes': 5,
        },
      );
      final fashion = DepartmentCatalog.all.first;

      expect(index.countForAll(fashion.categorySlugs), 35);

      // A slug the API did not return adds nothing.
      const partial = CategoryIndex(counts: <String, int>{'womens-bags': 4});
      expect(partial.countForAll(fashion.categorySlugs), 4);
    });
  });
}
