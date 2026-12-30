/// A product row as returned by `GET /api/products`.
/// Fields are read defensively: the list endpoint returns a paged envelope and
/// property names differ slightly from CreateProductResponse.
class ProductSummary {
  const ProductSummary({
    required this.id,
    required this.name,
    required this.coverPictureUrl,
    required this.price,
    required this.stock,
    this.discountPercentage = 0,
  });

  final String id;
  final String name;
  final String coverPictureUrl;
  final double price;
  final int stock;
  final double discountPercentage;

  bool get hasDiscount => discountPercentage > 0;

  factory ProductSummary.fromJson(Map<String, dynamic> json) => ProductSummary(
        id: (json['id'] ?? json['productId'] ?? '').toString(),
        name: json['name'] as String? ??
            json['arabicName'] as String? ??
            json['nameArabic'] as String? ??
            '',
        coverPictureUrl: json['coverPictureUrl'] as String? ??
            json['coverUrl'] as String? ??
            '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        stock: (json['stock'] as num?)?.toInt() ?? 0,
        discountPercentage:
            (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      );
}

/// `POST /api/products` body.
class CreateProductRequest {
  const CreateProductRequest({
    required this.sellerId,
    required this.name,
    required this.description,
    required this.nameArabic,
    required this.descriptionArabic,
    required this.coverPictureUrl,
    required this.price,
    required this.stock,
    required this.weight,
    required this.color,
    required this.discountPercentage,
    required this.categoryIds,
    required this.productPictureUrls,
  });

  final String sellerId;
  final String name;
  final String description;
  final String nameArabic;
  final String descriptionArabic;
  final String coverPictureUrl;
  final double price;
  final int stock;
  final double weight;
  final String color;
  final int discountPercentage;
  final List<String> categoryIds;
  final List<String> productPictureUrls;

  Map<String, dynamic> toJson() => {
        'sellerId': sellerId,
        'name': name,
        'description': description,
        'nameArabic': nameArabic,
        'descriptionArabic': descriptionArabic,
        'coverPictureUrl': coverPictureUrl,
        'price': price,
        'stock': stock,
        'weight': weight,
        'color': color,
        'discountPercentage': discountPercentage,
        'categoryIds': categoryIds,
        'productPictureUrls': productPictureUrls,
      };
}
