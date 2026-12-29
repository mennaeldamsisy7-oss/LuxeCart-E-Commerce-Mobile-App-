import 'package:flutter/material.dart';

/// One editorial department shown on the Categories screen.
///
/// DummyJSON does not have a "departments" endpoint, so a department is a
/// named group of real API categories. [categorySlugs] must only contain
/// slugs the API actually returns: the mapping lives in [DepartmentCatalog]
/// and every product count is computed from live API data, never hardcoded.
@immutable
class Department {
  const Department({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.categorySlugs,
  });

  /// Stable id, used for keys and analytics. Not shown to the user.
  final String id;

  /// Editorial title, e.g. "Fashion & Leather".
  final String title;

  /// One short line describing the department.
  final String description;

  /// Fallback icon when no category cover could be loaded.
  final IconData icon;

  /// The API category slugs grouped under this department.
  final List<String> categorySlugs;

  @override
  bool operator ==(Object other) => other is Department && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Department($id)';
}

/// The five LuxeCart departments, mapped onto the categories DummyJSON
/// actually serves.
///
/// Every one of the API's 24 categories is reachable: the five departments
/// cover most of them, and the screen still shows the full category list
/// (with real counts) underneath, so nothing is hidden by the mapping.
class DepartmentCatalog {
  const DepartmentCatalog._();

  static const List<Department> all = <Department>[
    Department(
      id: 'fashion',
      title: 'Fashion & Leather',
      description: 'Tailoring, leather goods and jewellery',
      icon: Icons.checkroom_rounded,
      categorySlugs: <String>[
        'womens-dresses',
        'mens-shirts',
        'tops',
        'womens-bags',
        'womens-jewellery',
        'mens-shoes',
        'womens-shoes',
      ],
    ),
    Department(
      id: 'timepieces',
      title: 'Timepieces & Eyewear',
      description: 'Watches and sunglasses',
      icon: Icons.watch_rounded,
      categorySlugs: <String>[
        'mens-watches',
        'womens-watches',
        'sunglasses',
      ],
    ),
    Department(
      id: 'tech',
      title: 'Audio & Tech',
      description: 'Devices and everyday electronics',
      icon: Icons.headphones_rounded,
      categorySlugs: <String>[
        'smartphones',
        'laptops',
        'tablets',
        'mobile-accessories',
      ],
    ),
    Department(
      id: 'beauty',
      title: 'Beauty & Skincare',
      description: 'Skincare, colour and fragrance',
      icon: Icons.spa_rounded,
      categorySlugs: <String>[
        'beauty',
        'skin-care',
        'fragrances',
      ],
    ),
    Department(
      id: 'home',
      title: 'Home & Lifestyle',
      description: 'Furniture, decoration and the kitchen',
      icon: Icons.chair_rounded,
      categorySlugs: <String>[
        'furniture',
        'home-decoration',
        'kitchen-accessories',
        'groceries',
      ],
    ),
  ];

  /// The department a category belongs to, if any. Categories outside the
  /// five departments (motorcycle, vehicle, sports-accessories) return null
  /// and are still reachable from the full category list.
  static Department? forCategory(String slug) {
    for (final department in all) {
      if (department.categorySlugs.contains(slug)) return department;
    }
    return null;
  }
}
