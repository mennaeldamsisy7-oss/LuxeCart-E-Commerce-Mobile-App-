import 'package:flutter/foundation.dart';

/// A product as returned by `GET /products` and
/// `GET /products/category/{slug}`.
///
/// Only the fields this feature displays are kept. Every field is parsed
/// defensively: the API omits `brand` on some items and could change types.
@immutable
class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    this.brand,
    this.thumbnail,
    this.rating = 0,
    this.discountPercentage = 0,
    this.stock = 0,
    this.category,
    this.availabilityStatus,
  });

  final String id;
  final String title;
  final double price;
  final String? brand;
  final String? thumbnail;
  final double rating;
  final double discountPercentage;
  final int stock;
  final String? category;
  final String? availabilityStatus;

  bool get hasDiscount => discountPercentage > 0;
  bool get isOutOfStock => stock <= 0;

  /// Price after the API's discount, rounded to cents.
  double get discountedPrice {
    if (!hasDiscount) return price;
    final value = price * (1 - discountPercentage / 100);
    return double.parse(value.toStringAsFixed(2));
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: '${json['id'] ?? ''}',
      title: _clean(json['title']) ?? 'Untitled product',
      price: _toDouble(json['price']),
      brand: _clean(json['brand']),
      thumbnail: _thumbnailOf(json),
      rating: _toDouble(json['rating']),
      discountPercentage: _toDouble(json['discountPercentage']),
      stock: _toInt(json['stock']),
      category: _clean(json['category']),
      availabilityStatus: _clean(json['availabilityStatus']),
    );
  }

  static String? _thumbnailOf(Map<String, dynamic> json) {
    final thumbnail = _clean(json['thumbnail']);
    if (thumbnail != null) return thumbnail;
    final images = json['images'];
    if (images is List && images.isNotEmpty) {
      return _clean(images.first);
    }
    return null;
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
      other.thumbnail == thumbnail;

  @override
  int get hashCode => Object.hash(id, title, price, thumbnail);

  @override
  String toString() => 'ProductModel(id: $id, title: $title)';
}
