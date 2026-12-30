import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/api_exception.dart';
import '../data/models/product_model.dart';
import '../data/repositories/product_details_repository.dart';
import 'product_details_state.dart';

/// Manages Product Details API fetching, gallery selection, quantity stepper,
/// and cart item feedback.
class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit({
    required ProductDetailsRepository repository,
    String? initialProductId,
    ProductModel? initialProduct,
  })  : _repository = repository,
        _initialProductId = initialProductId,
        super(
          initialProduct != null
              ? ProductDetailsState(
                  status: ProductDetailsStatus.loaded,
                  product: initialProduct,
                )
              : const ProductDetailsState(),
        );

  final ProductDetailsRepository _repository;
  final String? _initialProductId;

  /// Loads the target product (if an id is provided) or the first product
  /// from `GET https://dummyjson.com/products`, and populates the catalog list
  /// for the quick product switcher.
  Future<void> load({String? productId, bool forceRefresh = false}) async {
    final targetId = productId ?? _initialProductId ?? state.product?.id;

    if (!forceRefresh && state.product != null && targetId == state.product!.id) {
      return;
    }

    emit(
      state.copyWith(
        status: ProductDetailsStatus.loading,
        clearError: true,
      ),
    );

    try {
      if (targetId != null) {
        final Future<List<ProductModel>> catalogFuture =
            state.catalog.isEmpty || forceRefresh
                ? _repository
                    .getProducts()
                    .catchError((_) => state.catalog)
                : Future.value(state.catalog);

        final product = await _repository.getProductById(targetId);
        final catalog = await catalogFuture;

        if (isClosed) return;
        emit(
          state.copyWith(
            status: ProductDetailsStatus.loaded,
            product: product,
            catalog: catalog,
            selectedImageIndex: 0,
            quantity: 1,
            clearError: true,
          ),
        );
        return;
      }

      final products = await _repository.getProducts();
      if (products.isEmpty) {
        throw ApiException.notFound();
      }

      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProductDetailsStatus.loaded,
          product: products.first,
          catalog: products,
          selectedImageIndex: 0,
          quantity: 1,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProductDetailsStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProductDetailsStatus.failure,
          errorMessage: ApiException.unknown().message,
        ),
      );
    }
  }

  /// Switches the active product from the DummyJSON catalog sheet.
  void selectProduct(ProductModel product) {
    if (product.id == state.product?.id) return;
    emit(
      state.copyWith(
        status: ProductDetailsStatus.loaded,
        product: product,
        selectedImageIndex: 0,
        quantity: 1,
        clearError: true,
      ),
    );
  }

  /// Changes the currently displayed product image index.
  void selectImage(int index) {
    final images = state.product?.displayImages ?? const [];
    if (images.isEmpty) return;
    final clamped = index.clamp(0, images.length - 1);
    if (clamped == state.selectedImageIndex) return;
    emit(state.copyWith(selectedImageIndex: clamped));
  }

  /// Increments quantity up to the available product stock.
  void incrementQuantity() {
    if (!state.canIncrement) return;
    emit(state.copyWith(quantity: state.quantity + 1));
  }

  /// Decrements quantity down to a minimum of 1.
  void decrementQuantity() {
    if (!state.canDecrement) return;
    emit(state.copyWith(quantity: state.quantity - 1));
  }

  /// Adds the current quantity to the local cart count and returns the added
  /// count (or 0 if the product is unavailable / out of stock).
  int addToCart() {
    final product = state.product;
    if (product == null || product.isOutOfStock) return 0;
    final added = state.quantity;
    emit(state.copyWith(cartCount: state.cartCount + added));
    return added;
  }
}
