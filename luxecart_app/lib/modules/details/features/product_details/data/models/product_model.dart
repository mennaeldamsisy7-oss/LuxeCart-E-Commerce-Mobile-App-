import 'package:flutter/foundation.dart';

import 'product_review_model.dart';

/// Product model mapped directly from `https://dummyjson.com/products`.
@immutable
class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    this.discountPercentage = 0,
    this.stock = 0,
    this.brand,
    this.thumbnail,
    this.availabilityStatus,
    this.images = const [],
    this.reviews = const [],
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final double discountPercentage;
  final int stock;
  final String? brand;
  final String? thumbnail;
  final String? availabilityStatus;
  final List<String> images;
  final List<ProductReviewModel> reviews;

  bool get isOutOfStock => stock <= 0;

  /// Ordered, deduplicated image URLs for the gallery viewer.
  /// Falls back to [thumbnail] when [images] is empty.
  List<String> get displayImages {
    final result = <String>[];
    for (final url in images) {
      final clean = url.trim();
      if (clean.isNotEmpty && !result.contains(clean)) {
        result.add(clean);
      }
    }
    if (result.isEmpty) {
      final thumb = thumbnail?.trim();
      if (thumb != null && thumb.isNotEmpty) {
        result.add(thumb);
      }
    }
    return List.unmodifiable(result);
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final parsedImages = <String>[];
    if (rawImages is List) {
      for (final item in rawImages) {
        final cleaned = _clean(item);
        if (cleaned != null) parsedImages.add(cleaned);
      }
    }

    final rawReviews = json['reviews'];
    final parsedReviews = <ProductReviewModel>[];
    if (rawReviews is List) {
      for (final item in rawReviews) {
        if (item is Map<String, dynamic>) {
          parsedReviews.add(ProductReviewModel.fromJson(item));
        } else if (item is Map) {
          parsedReviews.add(
            ProductReviewModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return ProductModel(
      id: '${json['id'] ?? ''}',
      title: _clean(json['title']) ?? 'Untitled product',
      description: _clean(json['description']) ?? '',
      category: _clean(json['category']) ?? 'general',
      price: _toDouble(json['price']),
      rating: _toDouble(json['rating']).clamp(0, 5).toDouble(),
      discountPercentage: _toDouble(json['discountPercentage']),
      stock: _toInt(json['stock']),
      brand: _clean(json['brand']),
      thumbnail: _clean(json['thumbnail']),
      availabilityStatus: _clean(json['availabilityStatus']),
      images: List.unmodifiable(parsedImages),
      reviews: List.unmodifiable(parsedReviews),
    );
  }

  static String? _clean(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int _toInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  bool operator ==(Object other) =>
      other is ProductModel &&
      other.id == id &&
      other.title == title &&
      other.price == price &&
      other.rating == rating &&
      other.stock == stock &&
      listEquals(other.images, images) &&
      listEquals(other.reviews, reviews);

  @override
  int get hashCode => Object.hash(
        id,
        title,
        price,
        rating,
        stock,
        Object.hashAll(images),
        Object.hashAll(reviews),
      );

  @override
  String toString() => 'ProductModel(id: $id, title: $title, price: $price)';
}
