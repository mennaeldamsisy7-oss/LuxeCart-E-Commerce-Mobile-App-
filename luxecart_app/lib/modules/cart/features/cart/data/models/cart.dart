import 'cart_item.dart';

/// `GetCartResponse`: the cart id plus its lines.
class Cart {
  const Cart({required this.cartId, required this.items});

  final String cartId;
  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Sum of the server's line totals.
  double get total => items.fold(0, (sum, item) => sum + item.totalPrice);

  /// What the customer saved thanks to product discounts.
  double get productDiscount => items.fold(
        0,
        (sum, item) =>
            sum + (item.basePricePerUnit - item.finalPricePerUnit) * item.quantity,
      );

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
        cartId: json['cartId'] as String? ?? '',
        items: (json['cartItems'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList(growable: false),
      );

  static const empty = Cart(cartId: '', items: []);
}

/// `ApplyCouponResponse`: totals after a coupon code was accepted.
class CouponResult {
  const CouponResult({
    required this.originalTotal,
    required this.discountAmount,
    required this.finalTotal,
    this.couponCode,
  });

  final double originalTotal;
  final double discountAmount;
  final double finalTotal;
  final String? couponCode;

  factory CouponResult.fromJson(Map<String, dynamic> json) {
    final coupon = json['coupon'];
    return CouponResult(
      originalTotal: (json['originalTotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
      finalTotal: (json['finalTotal'] as num?)?.toDouble() ?? 0,
      couponCode: coupon is Map ? coupon['code'] as String? : null,
    );
  }
}
