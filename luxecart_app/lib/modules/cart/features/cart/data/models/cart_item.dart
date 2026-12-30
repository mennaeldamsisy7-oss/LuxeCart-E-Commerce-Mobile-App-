/// One line of the server-side cart (`CartItemResponse` in the API schema).
///
/// Money comes from the server: [totalPrice] is the line total after the
/// product discount, so the UI must display it instead of multiplying again.
class CartItem {
  const CartItem({
    required this.itemId,
    required this.productId,
    required this.productName,
    required this.productCoverUrl,
    required this.productStock,
    required this.quantity,
    required this.discountPercentage,
    required this.basePricePerUnit,
    required this.finalPricePerUnit,
    required this.totalPrice,
  });

  final String itemId;
  final String productId;
  final String productName;
  final String productCoverUrl;
  final int productStock;
  final int quantity;
  final double discountPercentage;
  final double basePricePerUnit;
  final double finalPricePerUnit;
  final double totalPrice;

  bool get hasDiscount => discountPercentage > 0;
  bool get canIncrease => quantity < productStock;
  bool get canDecrease => quantity > 1;

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        itemId: json['itemId'] as String? ?? '',
        productId: json['productId'] as String? ?? '',
        productName: json['productName'] as String? ?? '',
        productCoverUrl: json['productCoverUrl'] as String? ?? '',
        productStock: (json['productStock'] as num?)?.toInt() ?? 0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
        basePricePerUnit: (json['basePricePerUnit'] as num?)?.toDouble() ?? 0,
        finalPricePerUnit: (json['finalPricePerUnit'] as num?)?.toDouble() ?? 0,
        totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      );

  CartItem copyWith({int? quantity}) => CartItem(
        itemId: itemId,
        productId: productId,
        productName: productName,
        productCoverUrl: productCoverUrl,
        productStock: productStock,
        quantity: quantity ?? this.quantity,
        discountPercentage: discountPercentage,
        basePricePerUnit: basePricePerUnit,
        finalPricePerUnit: finalPricePerUnit,
        totalPrice: finalPricePerUnit * (quantity ?? this.quantity),
      );
}
