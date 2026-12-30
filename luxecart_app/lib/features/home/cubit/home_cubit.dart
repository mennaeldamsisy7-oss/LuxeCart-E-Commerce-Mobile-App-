import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../repository/home_repository.dart';

class HomeState {
  const HomeState({
    this.isLoading = false,
    this.products = const [],
    this.query = '',
    this.category = 'All',
    this.sortBy = 'Popular',
    this.favoriteIds = const {},
    this.cartCount = 0,
    this.error,
  });

  final bool isLoading;
  final List<Product> products;
  final String query;
  final String category;
  final String sortBy;
  final Set<String> favoriteIds;
  final int cartCount;
  final String? error;

  List<Product> get visibleProducts {
    var result = products.where((product) {
      final matchesQuery = query.trim().isEmpty ||
          product.name.toLowerCase().contains(query.toLowerCase()) ||
          product.category.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = category == 'All' || product.category == category;
      return matchesQuery && matchesCategory;
    }).toList();

    switch (sortBy) {
      case 'Price: Low to High':
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Top Rated':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    return result;
  }

  List<Product> get featuredProducts => products.where((p) => p.isFeatured).toList();
  List<Product> get bestSellers => products.where((p) => p.isBestSeller).toList();

  HomeState copyWith({
    bool? isLoading,
    List<Product>? products,
    String? query,
    String? category,
    String? sortBy,
    Set<String>? favoriteIds,
    int? cartCount,
    String? error,
    bool clearError = false,
  }) => HomeState(
    isLoading: isLoading ?? this.isLoading,
    products: products ?? this.products,
    query: query ?? this.query,
    category: category ?? this.category,
    sortBy: sortBy ?? this.sortBy,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    cartCount: cartCount ?? this.cartCount,
    error: clearError ? null : (error ?? this.error),
  );
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());
  final HomeRepository _repository;

  Future<void> loadProducts() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final products = await _repository.getProducts();
      emit(state.copyWith(isLoading: false, products: products));
    } catch (error) {
      emit(state.copyWith(isLoading: false, error: 'Could not load products: $error'));
    }
  }

  void search(String value) => emit(state.copyWith(query: value));
  void selectCategory(String value) => emit(state.copyWith(category: value));
  void sort(String value) => emit(state.copyWith(sortBy: value));

  void toggleFavorite(Product product) {
    final ids = Set<String>.from(state.favoriteIds);
    if (!ids.add(product.id)) ids.remove(product.id);
    emit(state.copyWith(favoriteIds: ids));
  }

  void addToCart(Product product) => emit(state.copyWith(cartCount: state.cartCount + 1));
}
