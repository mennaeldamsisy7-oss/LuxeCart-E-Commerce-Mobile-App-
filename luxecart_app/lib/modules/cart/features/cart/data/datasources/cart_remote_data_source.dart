import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../models/cart.dart';

/// All cart calls live here so the cubit never sees Dio.
class CartRemoteDataSource {
  CartRemoteDataSource(this._dio);

  final Dio _dio;

  static const _cart = '/api/cart';
  static const _items = '/api/cart/items';

  Future<Cart> getCart() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(_cart);
      return Cart.fromJson(response.data ?? const {});
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// `POST /api/cart/items` — body {productId, quantity}.
  Future<void> addItem({required String productId, int quantity = 1}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _items,
        data: {'productId': productId, 'quantity': quantity},
      );
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// `PUT /api/cart/items/{id}` — raise the quantity of a line.
  /// The published schema for UpdateItemRequest was cut off in the docs export;
  /// the shape below matches the sibling decrement endpoint. If the API
  /// rejects it, only this method needs to change.
  Future<void> updateQuantity({required String itemId, required int quantity}) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        '$_items/$itemId',
        data: {'itemId': itemId, 'quantity': quantity},
      );
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// `POST /api/cart/items/decrement` — body {itemId, quantity}.
  Future<void> decrementItem({required String itemId, int quantity = 1}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '$_items/decrement',
        data: {'itemId': itemId, 'quantity': quantity},
      );
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// `DELETE /api/cart/items/{id}` — this endpoint takes a body, {id}.
  /// Dio sends it with `data:`; a plain `delete(url)` would drop it.
  Future<void> removeItem({required String itemId}) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '$_items/$itemId',
        data: {'id': itemId},
      );
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// `POST /api/cart/apply-coupon` — body {couponCode}.
  Future<CouponResult> applyCoupon(String couponCode) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/cart/apply-coupon',
        data: {'couponCode': couponCode.trim()},
      );
      return CouponResult.fromJson(response.data ?? const {});
    } catch (error) {
      throw ApiException.from(error);
    }
  }
}
