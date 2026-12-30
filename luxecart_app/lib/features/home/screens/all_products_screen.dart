import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../main.dart';
import '../add_to_cart.dart';
import '../cubit/home_cubit.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class AllProductsScreen extends StatelessWidget {
  const AllProductsScreen({super.key});

  static const _sortOptions = ['Popular', 'Price: Low to High', 'Price: High to Low', 'Top Rated'];

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
    builder: (context, state) {
      final cubit = context.read<HomeCubit>();
      return Scaffold(
        backgroundColor: luxeCream,
        appBar: AppBar(
          backgroundColor: luxeCream,
          foregroundColor: luxeNavy,
          title: const Text('All Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          actions: [IconButton(onPressed: () => _showSort(context, state.sortBy), icon: const Icon(Icons.sort))],
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              onChanged: cubit.search,
              decoration: InputDecoration(
                hintText: 'Search watches, bags, skincare...',
                prefixIcon: const Icon(Icons.search, color: luxeNavy),
                filled: true, fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Text('${state.visibleProducts.length} products', style: const TextStyle(color: Color(0xFF77736D), fontSize: 12)),
              const Spacer(),
              PopupMenuButton<String>(
                initialValue: state.sortBy,
                onSelected: cubit.sort,
                itemBuilder: (_) => _sortOptions.map((option) => PopupMenuItem(value: option, child: Text(option))).toList(),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)), child: Row(children: [const Icon(Icons.swap_vert, size: 16), const SizedBox(width: 5), Text(state.sortBy, style: const TextStyle(fontSize: 11))])),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: ['All', ...state.products.map((p) => p.category).toSet()].length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final categories = ['All', ...state.products.map((p) => p.category).toSet()];
                final category = categories[index];
                final selected = state.category == category;
                return ChoiceChip(
                  label: Text(category), selected: selected,
                  onSelected: (_) => cubit.selectCategory(category),
                  selectedColor: luxeNavy, backgroundColor: Colors.white,
                  labelStyle: TextStyle(color: selected ? Colors.white : luxeNavy, fontSize: 11),
                  side: BorderSide(color: selected ? luxeNavy : const Color(0xFFE7E0D5)),
                  shape: const StadiumBorder(),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: state.visibleProducts.isEmpty
                ? const Center(child: Text('No products found. Try another search.'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: state.visibleProducts.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .68),
                    itemBuilder: (context, index) {
                      final product = state.visibleProducts[index];
                      return ProductCard(
                        product: product,
                        isFavorite: state.favoriteIds.contains(product.id),
                        onFavorite: () => cubit.toggleFavorite(product),
                        onAddToCart: () {
                          addToRealCart(context, product);
                        },
                        onTap: () => _openDetails(context, product),
                      );
                    },
                  ),
          ),
        ]),
      );
    },
  );

  void _showSort(BuildContext context, String current) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: luxeCream,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Sort Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: luxeNavy)),
            const SizedBox(height: 12),
            ..._sortOptions.map((option) => RadioListTile<String>(
              value: option, groupValue: current, activeColor: luxeNavy, title: Text(option),
              onChanged: (value) { if (value != null) context.read<HomeCubit>().sort(value); Navigator.pop(sheetContext); },
            )),
          ]),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context, Product product) {
    Navigator.of(context).pushNamed(Routes.details, arguments: product.id);
  }
}
