import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/models/cart_item.dart';
import '../data/repositories/cart_repository.dart';
import 'cart_state.dart';

/// Owns the cart screen. Every mutation goes to the server first and the cart
/// is then re-read, so the totals on screen are always the server's numbers.
class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository) : super(const CartState());

  final CartRepository _repository;

  /// Forgets the previous user's cart (called on logout).
  void reset() => emit(const CartState());

  Future<void> loadCart() async {
    emit(state.copyWith(status: CartStatus.loading, clearError: true));
    await _refresh(showLoading: false);
  }

  /// Called from the product details screen's "Add to cart" button.
  Future<bool> addProduct(String productId, {int quantity = 1}) async {
    try {
      await _repository.addItem(productId: productId, quantity: quantity);
      emit(state.copyWith(clearCoupon: true));
      await _refresh(showLoading: false);
      return true;
    } on ApiException catch (error) {
      emit(state.copyWith(errorMessage: error.message));
      return false;
    }
  }

  Future<void> increase(String itemId) async {
    final item = _find(itemId);
    if (item == null) return;
    await _mutate(
      itemId: itemId,
      action: () => _repository.updateQuantity(
        itemId: itemId,
        quantity: item.quantity + 1,
      ),
    );
  }

  Future<void> decrease(String itemId) async {
    final item = _find(itemId);
    if (item == null) return;
    await _mutate(
      itemId: itemId,
      action: () => item.quantity <= 1
          ? _repository.removeItem(itemId: itemId)
          : _repository.decrementItem(itemId: itemId),
    );
  }

  Future<void> remove(String itemId) => _mutate(
        itemId: itemId,
        action: () => _repository.removeItem(itemId: itemId),
      );

  Future<void> applyCoupon(String code) async {
    if (code.trim().isEmpty) return;
    emit(state.copyWith(isApplyingCoupon: true, clearCoupon: true));
    try {
      final result = await _repository.applyCoupon(code);
      emit(state.copyWith(
        isApplyingCoupon: false,
        coupon: result,
        couponMessage: result.couponCode == null
            ? 'Coupon applied.'
            : 'Coupon ${result.couponCode} applied.',
      ));
    } on ApiException catch (error) {
      emit(state.copyWith(
        isApplyingCoupon: false,
        couponMessage: error.message,
        clearCoupon: true,
      ));
    }
  }

  Future<void> _mutate({
    required String itemId,
    required Future<void> Function() action,
  }) async {
    if (state.busyItemId != null) return;
    emit(state.copyWith(busyItemId: itemId, clearError: true));
    try {
      await action();
      emit(state.copyWith(clearCoupon: true));
      await _refresh(showLoading: false);
    } on ApiException catch (error) {
      emit(state.copyWith(
        busyItemId: itemId,
        errorMessage: error.message,
      ));
    } finally {
      emit(state.copyWith(clearBusy: true));
    }
  }

  Future<void> _refresh({required bool showLoading}) async {
    try {
      final cart = await _repository.getCart();
      emit(state.copyWith(
        status: cart.isEmpty ? CartStatus.empty : CartStatus.success,
        cart: cart,
        clearError: true,
      ));
    } on ApiException catch (error) {
      emit(state.copyWith(
        status: CartStatus.failure,
        errorMessage: error.message,
      ));
    }
  }

  CartItem? _find(String itemId) {
    for (final item in state.cart.items) {
      if (item.itemId == itemId) return item;
    }
    return null;
  }
}
