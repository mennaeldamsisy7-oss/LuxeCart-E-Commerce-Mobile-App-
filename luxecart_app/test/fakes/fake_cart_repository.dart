import 'package:luxecart/modules/cart/core/network/api_exception.dart';
import 'package:luxecart/modules/cart/features/cart/data/models/cart.dart';
import 'package:luxecart/modules/cart/features/cart/data/models/cart_item.dart';
import 'package:luxecart/modules/cart/features/cart/data/repositories/cart_repository.dart';

CartItem buildItem({
  String itemId = 'item-1',
  String productId = 'product-1',
  int quantity = 1,
  double finalPrice = 100,
  double basePrice = 120,
  double discount = 16.67,
  int stock = 10,
}) {
  return CartItem(
    itemId: itemId,
    productId: productId,
    productName: 'Leather tote',
    productCoverUrl: '',
    productStock: stock,
    quantity: quantity,
    discountPercentage: discount,
    basePricePerUnit: basePrice,
    finalPricePerUnit: finalPrice,
    totalPrice: finalPrice * quantity,
  );
}

class FakeCartRepository implements CartRepository {
  FakeCartRepository({List<CartItem>? items}) : _items = [...?items];

  final List<CartItem> _items;
  ApiException? failure;
  int updateQuantityCalls = 0;
  int decrementCalls = 0;
  int removeCalls = 0;

  List<CartItem> get items => List.unmodifiable(_items);

  void _throwIfFailing() {
    final error = failure;
    if (error != null) throw error;
  }

  @override
  Future<Cart> getCart() async {
    _throwIfFailing();
    return Cart(cartId: 'cart-1', items: List.of(_items));
  }

  @override
  Future<void> addItem({required String productId, int quantity = 1}) async {
    _throwIfFailing();
    final index = _items.indexWhere((item) => item.productId == productId);
    if (index == -1) {
      _items.add(buildItem(productId: productId, quantity: quantity));
    } else {
      _items[index] =
          _items[index].copyWith(quantity: _items[index].quantity + quantity);
    }
  }

  @override
  Future<void> updateQuantity({
    required String itemId,
    required int quantity,
  }) async {
    _throwIfFailing();
    updateQuantityCalls++;
    final index = _items.indexWhere((item) => item.itemId == itemId);
    if (index != -1) _items[index] = _items[index].copyWith(quantity: quantity);
  }

  @override
  Future<void> decrementItem({required String itemId, int quantity = 1}) async {
    _throwIfFailing();
    decrementCalls++;
    final index = _items.indexWhere((item) => item.itemId == itemId);
    if (index != -1) {
      _items[index] =
          _items[index].copyWith(quantity: _items[index].quantity - quantity);
    }
  }

  @override
  Future<void> removeItem({required String itemId}) async {
    _throwIfFailing();
    removeCalls++;
    _items.removeWhere((item) => item.itemId == itemId);
  }

  @override
  Future<CouponResult> applyCoupon(String couponCode) async {
    _throwIfFailing();
    final total = _items.fold<double>(0, (sum, item) => sum + item.totalPrice);
    return CouponResult(
      originalTotal: total,
      discountAmount: total * 0.1,
      finalTotal: total * 0.9,
      couponCode: couponCode,
    );
  }
}
