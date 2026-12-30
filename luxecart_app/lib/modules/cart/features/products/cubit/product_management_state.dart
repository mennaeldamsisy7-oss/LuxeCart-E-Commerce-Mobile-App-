import 'package:equatable/equatable.dart';

import '../data/models/product_summary.dart';

enum ProductListStatus { initial, loading, success, empty, failure }

class ProductManagementState extends Equatable {
  const ProductManagementState({
    this.status = ProductListStatus.initial,
    this.products = const [],
    this.errorMessage,
    this.isSubmitting = false,
    this.deletingId,
  });

  final ProductListStatus status;
  final List<ProductSummary> products;
  final String? errorMessage;
  final bool isSubmitting;
  final String? deletingId;

  ProductManagementState copyWith({
    ProductListStatus? status,
    List<ProductSummary>? products,
    String? errorMessage,
    bool? isSubmitting,
    String? deletingId,
    bool clearError = false,
    bool clearDeleting = false,
  }) {
    return ProductManagementState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      deletingId: clearDeleting ? null : (deletingId ?? this.deletingId),
    );
  }

  @override
  List<Object?> get props =>
      [status, products, errorMessage, isSubmitting, deletingId];
}
