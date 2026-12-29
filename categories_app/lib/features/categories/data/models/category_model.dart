import 'package:flutter/foundation.dart';

/// One product category as returned by `GET /products/categories`.
@immutable
class CategoryModel {
  const CategoryModel({required this.slug, required this.name, this.url});

  /// The value to send to `GET /products/category/{slug}`.
  final String slug;

  /// Display label. Never hardcoded in the UI, always taken from the API.
  final String name;

  final String? url;

  /// DummyJSON has served two shapes for this endpoint over time: a list of
  /// objects (`{slug, name, url}`) and a list of bare slug strings. Both are
  /// accepted; anything else returns null and is skipped by the data source.
  static CategoryModel? tryFromJsonValue(Object? value) {
    if (value is String) {
      final slug = value.trim();
      if (slug.isEmpty) return null;
      return CategoryModel(slug: slug, name: titleFromSlug(slug));
    }
    if (value is Map) {
      final slug = (value['slug'] ?? '').toString().trim();
      final rawName = (value['name'] ?? '').toString().trim();
      if (slug.isEmpty && rawName.isEmpty) return null;
      return CategoryModel(
        slug: slug.isNotEmpty ? slug : rawName.toLowerCase().replaceAll(' ', '-'),
        name: rawName.isNotEmpty ? rawName : titleFromSlug(slug),
        url: value['url']?.toString(),
      );
    }
    return null;
  }

  /// `home-decoration` -> `Home Decoration`.
  static String titleFromSlug(String slug) {
    final parts = slug.split('-').where((part) => part.isNotEmpty);
    if (parts.isEmpty) return 'Category';
    return parts
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  @override
  bool operator ==(Object other) =>
      other is CategoryModel &&
      other.slug == slug &&
      other.name == name &&
      other.url == url;

  @override
  int get hashCode => Object.hash(slug, name, url);

  @override
  String toString() => 'CategoryModel(slug: $slug, name: $name)';
}
