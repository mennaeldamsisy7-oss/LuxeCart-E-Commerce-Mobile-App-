import '../datasources/cart_remote_data_source.dart';
import '../models/cart.dart';

abstract interface class CartRepository {
  Future<Cart> getCart();
  Future<void> addItem({required String productId, int quantity});
  Future<void> updateQuantity({required String itemId, required int quantity});
  Future<void> decrementItem({required String itemId, int quantity});
  Future<void> removeItem({required String itemId});
  Future<CouponResult> applyCoupon(String couponCode);
}

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._remote);

  final CartRemoteDataSource _remote;

  @override
  Future<Cart> getCart() => _remote.getCart();

  @override
  Future<void> addItem({required String productId, int quantity = 1}) =>
      _remote.addItem(productId: productId, quantity: quantity);

  @override
  Future<void> updateQuantity({required String itemId, required int quantity}) =>
      _remote.updateQuantity(itemId: itemId, quantity: quantity);

  @override
  Future<void> decrementItem({required String itemId, int quantity = 1}) =>
      _remote.decrementItem(itemId: itemId, quantity: quantity);

  @override
  Future<void> removeItem({required String itemId}) =>
      _remote.removeItem(itemId: itemId);

  @override
  Future<CouponResult> applyCoupon(String couponCode) =>
      _remote.applyCoupon(couponCode);
}
