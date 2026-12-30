import '../../../core/store_catalog.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.imageUrl,
    this.description = '',
    this.isFeatured = false,
    this.isBestSeller = false,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final double rating;
  final String imageUrl;
  final String description;
  final bool isFeatured;
  final bool isBestSeller;

  factory Product.fromJson(Map<String, dynamic> json) {
    double number(dynamic value, [double fallback = 0]) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? fallback;
    }

    return Product(
      id: (json['id'] ?? json['productId'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? 'Product').toString(),
      category: (json['categories'] is List && (json['categories'] as List).isNotEmpty
              ? (json['categories'] as List).first
              : json['categoryName'] ?? json['category'] ?? 'General')
          .toString(),
      price: StoreCatalog.finalPrice(json),
      rating: number(json['rating'] ?? json['averageRating']),
      imageUrl: (json['coverPictureUrl'] ?? json['imageUrl'] ?? json['image'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      isFeatured: json['isFeatured'] == true,
      isBestSeller: json['isBestSeller'] == true,
    );
  }
}
