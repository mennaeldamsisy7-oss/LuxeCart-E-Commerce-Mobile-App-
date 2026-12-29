import 'package:flutter/foundation.dart';

import '../data/models/product_model.dart';

/// High-level lifecycle status of the Product Details screen.
enum ProductDetailsStatus { initial, loading, loaded, failure }

@immutable
class ProductDetailsState {
  const ProductDetailsState({
    this.status = ProductDetailsStatus.initial,
    this.product,
    this.catalog = const [],
    this.selectedImageIndex = 0,
    this.quantity = 1,
    this.cartCount = 0,
    this.errorMessage,
  });

  final ProductDetailsStatus status;
  final ProductModel? product;
  final List<ProductModel> catalog;
  final int selectedImageIndex;
  final int quantity;
  final int cartCount;
  final String? errorMessage;

  bool get isLoading =>
      status == ProductDetailsStatus.initial ||
      status == ProductDetailsStatus.loading;

  bool get canDecrement => quantity > 1;

  bool get canIncrement {
    final current = product;
    if (current == null || current.isOutOfStock) return false;
    return quantity < current.stock;
  }

  ProductDetailsState copyWith({
    ProductDetailsStatus? status,
    ProductModel? product,
    List<ProductModel>? catalog,
    int? selectedImageIndex,
    int? quantity,
    int? cartCount,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailsState(
      status: status ?? this.status,
      product: product ?? this.product,
      catalog: catalog ?? this.catalog,
      selectedImageIndex: selectedImageIndex ?? this.selectedImageIndex,
      quantity: quantity ?? this.quantity,
      cartCount: cartCount ?? this.cartCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ProductDetailsState &&
      other.status == status &&
      other.product == product &&
      listEquals(other.catalog, catalog) &&
      other.selectedImageIndex == selectedImageIndex &&
      other.quantity == quantity &&
      other.cartCount == cartCount &&
      other.errorMessage == errorMessage;

  @override
  int get hashCode => Object.hash(
        status,
        product,
        Object.hashAll(catalog),
        selectedImageIndex,
        quantity,
        cartCount,
        errorMessage,
      );
}
