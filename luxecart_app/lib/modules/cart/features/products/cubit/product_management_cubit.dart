import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/repositories/product_repository.dart';
import '../data/models/product_summary.dart';
import 'product_management_state.dart';

/// Add / delete products. Only a seller should reach this screen; the API is
/// the one that decides, so a 403 is surfaced as a normal error message.
class ProductManagementCubit extends Cubit<ProductManagementState> {
  ProductManagementCubit(this._repository)
      : super(const ProductManagementState());

  final ProductRepository _repository;

  Future<void> loadProducts({String? searchTerm}) async {
    emit(state.copyWith(status: ProductListStatus.loading, clearError: true));
    try {
      final products = await _repository.list(searchTerm: searchTerm);
      emit(state.copyWith(
        status: products.isEmpty
            ? ProductListStatus.empty
            : ProductListStatus.success,
        products: products,
      ));
    } on ApiException catch (error) {
      emit(state.copyWith(
        status: ProductListStatus.failure,
        errorMessage: error.message,
      ));
    }
  }

  Future<bool> createProduct(CreateProductRequest request) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      await _repository.create(request);
      await loadProducts();
      return true;
    } on ApiException catch (error) {
      emit(state.copyWith(isSubmitting: false, errorMessage: error.message));
      return false;
    } finally {
      if (state.isSubmitting) emit(state.copyWith(isSubmitting: false));
    }
  }

  Future<void> deleteProduct(String productId) async {
    emit(state.copyWith(deletingId: productId, clearError: true));
    try {
      await _repository.delete(productId);
      await loadProducts();
    } on ApiException catch (error) {
      emit(state.copyWith(errorMessage: error.message));
    } finally {
      emit(state.copyWith(clearDeleting: true));
    }
  }
}
