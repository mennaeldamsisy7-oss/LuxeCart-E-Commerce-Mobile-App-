import 'package:flutter/foundation.dart';

/// A lightweight index of the whole catalog, built from a single
/// `GET /products?limit=0&select=category,thumbnail` call.
///
/// It answers two questions the Categories screen needs, without inventing
/// anything: how many products a category really has, and which thumbnail
/// represents it. Both maps are keyed by the API's category slug.
@immutable
class CategoryIndex {
  const CategoryIndex({
    this.covers = const <String, String>{},
    this.counts = const <String, int>{},
  });

  /// Category slug -> cover image URL (first product of that category).
  final Map<String, String> covers;

  /// Category slug -> number of products in that category.
  final Map<String, int> counts;

  bool get isEmpty => covers.isEmpty && counts.isEmpty;

  /// Real product count for a slug, or 0 when the index has no data for it.
  int countFor(String slug) => counts[slug] ?? 0;

  /// Cover image for a slug, or null when the index has none.
  String? coverFor(String slug) => covers[slug];

  /// Sum of the real counts of [slugs]. Slugs missing from the index add
  /// nothing, so a department never shows a made-up number.
  int countForAll(Iterable<String> slugs) =>
      slugs.fold<int>(0, (total, slug) => total + countFor(slug));

  @override
  bool operator ==(Object other) =>
      other is CategoryIndex &&
      mapEquals(other.covers, covers) &&
      mapEquals(other.counts, counts);

  @override
  int get hashCode => Object.hash(covers.length, counts.length);
}
