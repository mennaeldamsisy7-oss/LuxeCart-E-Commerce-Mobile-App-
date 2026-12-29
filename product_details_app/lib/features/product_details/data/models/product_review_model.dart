import 'package:flutter/foundation.dart';

/// A single customer review returned inside a DummyJSON product payload.
@immutable
class ProductReviewModel {
  const ProductReviewModel({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    this.reviewerEmail,
    this.date,
  });

  final double rating;
  final String comment;
  final String reviewerName;
  final String? reviewerEmail;
  final DateTime? date;

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      rating: _toDouble(json['rating']).clamp(0, 5).toDouble(),
      comment: _clean(json['comment']) ?? '',
      reviewerName: _clean(json['reviewerName']) ?? 'Verified Buyer',
      reviewerEmail: _clean(json['reviewerEmail']),
      date: _parseDate(json['date']),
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

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is ProductReviewModel &&
      other.rating == rating &&
      other.comment == comment &&
      other.reviewerName == reviewerName &&
      other.reviewerEmail == reviewerEmail &&
      other.date == date;

  @override
  int get hashCode =>
      Object.hash(rating, comment, reviewerName, reviewerEmail, date);

  @override
  String toString() =>
      'ProductReviewModel(reviewerName: $reviewerName, rating: $rating)';
}
