import 'package:equatable/equatable.dart';

import '../data/models/cart.dart';

enum CartStatus { initial, loading, success, empty, failure }

class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.cart = Cart.empty,
    this.errorMessage,
    this.busyItemId,
    this.coupon,
    this.couponMessage,
    this.isApplyingCoupon = false,
  });

  final CartStatus status;
  final Cart cart;
  final String? errorMessage;

  /// The line whose quantity is being changed right now, so only that row
  /// shows a spinner instead of the whole screen.
  final String? busyItemId;

  /// Totals returned by `apply-coupon`, when a code was accepted.
  final CouponResult? coupon;
  final String? couponMessage;
  final bool isApplyingCoupon;

  bool get isEmpty => status == CartStatus.empty;

  CartState copyWith({
    CartStatus? status,
    Cart? cart,
    String? errorMessage,
    String? busyItemId,
    CouponResult? coupon,
    String? couponMessage,
    bool? isApplyingCoupon,
    bool clearError = false,
    bool clearBusy = false,
    bool clearCoupon = false,
  }) {
    return CartState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      busyItemId: clearBusy ? null : (busyItemId ?? this.busyItemId),
      coupon: clearCoupon ? null : (coupon ?? this.coupon),
      couponMessage: clearCoupon ? null : (couponMessage ?? this.couponMessage),
      isApplyingCoupon: isApplyingCoupon ?? this.isApplyingCoupon,
    );
  }

  @override
  List<Object?> get props =>
      [status, cart, errorMessage, busyItemId, coupon, couponMessage, isApplyingCoupon];
}
