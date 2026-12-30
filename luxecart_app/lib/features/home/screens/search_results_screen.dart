import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../main.dart';
import '../add_to_cart.dart';
import '../cubit/home_cubit.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key, required this.initialQuery});
  final String initialQuery;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeCubit>().search(widget.initialQuery);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
    builder: (context, state) {
      final cubit = context.read<HomeCubit>();
      final products = state.visibleProducts;
      return Scaffold(
        backgroundColor: luxeCream,
        appBar: AppBar(backgroundColor: luxeCream, foregroundColor: luxeNavy, title: const Text('Search Results', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _controller,
              autofocus: false,
              onChanged: cubit.search,
              decoration: InputDecoration(
                hintText: 'Search products...', prefixIcon: const Icon(Icons.search, color: luxeNavy),
                suffixIcon: IconButton(icon: const Icon(Icons.close), onPressed: () { _controller.clear(); cubit.search(''); }),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [Text('Search results', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: luxeNavy)), const SizedBox(width: 8), Expanded(child: Text('${products.length} matching products', textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF77736D))))]),
          ),
          Expanded(
            child: products.isEmpty
                ? const _EmptySearchState()
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .68),
                    itemBuilder: (context, index) {
                      final product = products[index];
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

  void _openDetails(BuildContext context, Product product) {
    Navigator.of(context).pushNamed(Routes.details, arguments: product.id);
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 76, height: 76, decoration: const BoxDecoration(color: Color(0xFFFFEFD3), shape: BoxShape.circle), child: const Icon(Icons.search_off_rounded, size: 34, color: luxeNavy)),
        const SizedBox(height: 16),
        const Text('No products found', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: luxeNavy)),
        const SizedBox(height: 6),
        const Text('Try another keyword to find what you are looking for.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF77736D))),
      ]),
    ),
  );
}
