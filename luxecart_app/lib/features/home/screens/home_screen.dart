import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../main.dart';
import '../../../modules/cart/features/cart/cubit/cart_cubit.dart';
import '../add_to_cart.dart';
import '../cubit/home_cubit.dart';
import '../models/product.dart';
import '../widgets/home_header.dart';
import '../widgets/product_card.dart';
import 'all_products_screen.dart';
import 'search_results_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadProducts();
    context.read<CartCubit>().loadCart();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(Product product) {
    Navigator.of(context).pushNamed(Routes.details, arguments: product.id);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
    builder: (context, state) {
      final cubit = context.read<HomeCubit>();
      final cartCount = context.watch<CartCubit>().state.cart.itemCount;
      final categories = ['All', ...state.products.map((p) => p.category).toSet()];
      return Scaffold(
        backgroundColor: luxeCream,
        body: SafeArea(
          child: RefreshIndicator(
            color: luxeNavy,
            onRefresh: cubit.loadProducts,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  sliver: SliverToBoxAdapter(child: HomeHeader(cartCount: cartCount)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(child: _searchBar(context)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                  sliver: SliverToBoxAdapter(child: _offerBanner()),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 23, 16, 10),
                  sliver: SliverToBoxAdapter(child: _sectionTitle('Categories', onSeeAll: () => Navigator.of(context).pushNamed(Routes.categories))),
                ),
                SliverToBoxAdapter(child: SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final selected = state.category == category;
                      return ChoiceChip(
                        label: Text(category), selected: selected,
                        onSelected: (_) => cubit.selectCategory(category),
                        selectedColor: luxeNavy,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(color: selected ? Colors.white : luxeNavy, fontSize: 12, fontWeight: FontWeight.w600),
                        side: BorderSide(color: selected ? luxeNavy : const Color(0xFFE7E0D5)),
                        shape: const StadiumBorder(),
                      );
                    },
                  ),
                )),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                  sliver: SliverToBoxAdapter(child: _sectionTitle('Featured Products', onSeeAll: () => _openAllProducts(context))),
                ),
                if (state.isLoading && state.products.isEmpty)
                  const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator(color: luxeNavy))))
                else if (state.error != null && state.products.isEmpty)
                  SliverToBoxAdapter(child: _errorPanel(state.error!, cubit.loadProducts))
                else
                  _horizontalProducts(state.featuredProducts.isEmpty ? state.products.take(4).toList() : state.featuredProducts, state),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                  sliver: SliverToBoxAdapter(child: _sectionTitle('Best Sellers', onSeeAll: () => _openAllProducts(context))),
                ),
                _horizontalProducts(state.bestSellers.isEmpty ? state.products.take(4).toList() : state.bestSellers, state),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
                  sliver: SliverToBoxAdapter(child: _sectionTitle('Explore All Products', onSeeAll: () => _openAllProducts(context))),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid.builder(
                    itemCount: state.visibleProducts.length > 4 ? 4 : state.visibleProducts.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .68,
                    ),
                    itemBuilder: (context, index) => _productCard(state.visibleProducts[index], state),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _bottomNavigation(context),
      );
    },
  );

  Widget _searchBar(BuildContext context) => TextField(
    controller: _searchController,
    onChanged: context.read<HomeCubit>().search,
    onSubmitted: (value) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchResultsScreen(initialQuery: value))),
    decoration: InputDecoration(
      hintText: 'Search watches, bags, skincare...',
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF99938A)),
      prefixIcon: const Icon(Icons.search, size: 20, color: luxeNavy),
      suffixIcon: IconButton(icon: const Icon(Icons.tune, size: 19), onPressed: () => _openAllProducts(context)),
      filled: true, fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
    ),
  );

  Widget _offerBanner() => Container(
    height: 188,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(colors: [Color(0xFF10203A), Color(0xFF263D5C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(children: [
      Positioned(right: -18, top: -8, bottom: -8, width: 165,
        child: Opacity(opacity: .34, child: Image.network(
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=700', fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ))),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: luxeGold, borderRadius: BorderRadius.circular(20)), child: const Text('30% OFF SEASONAL EDIT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: luxeNavy, letterSpacing: .4))),
          const SizedBox(height: 10),
          const Text('Autumn Atelier\nCollection', style: TextStyle(fontSize: 21, height: 1.15, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 6),
          const Text('Code: LUXE30', style: TextStyle(fontSize: 10, color: Color(0xFFE8D9B6))),
          const SizedBox(height: 10),
          SizedBox(height: 29, child: FilledButton(
            onPressed: () => _openAllProducts(context),
            style: FilledButton.styleFrom(backgroundColor: luxeGold, foregroundColor: luxeNavy, padding: const EdgeInsets.symmetric(horizontal: 13)),
            child: const Text('Shop Now  →', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          )),
        ]),
      ),
    ]),
  );

  Widget _sectionTitle(String title, {required VoidCallback onSeeAll}) => Row(
    children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: luxeNavy))),
      TextButton(onPressed: onSeeAll, child: const Text('See All', style: TextStyle(color: luxeGold, fontSize: 11, fontWeight: FontWeight.bold)))],
  );

  Widget _horizontalProducts(List<Product> products, HomeState state) => SliverToBoxAdapter(
    child: SizedBox(
      height: 270,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SizedBox(width: 166, child: _productCard(products[index], state)),
      ),
    ),
  );

  Widget _productCard(Product product, HomeState state) => ProductCard(
    product: product,
    isFavorite: state.favoriteIds.contains(product.id),
    onFavorite: () => context.read<HomeCubit>().toggleFavorite(product),
    onAddToCart: () {
      addToRealCart(context, product);
    },
    onTap: () => _openDetails(product),
  );

  Widget _bottomNavigation(BuildContext context) => NavigationBar(
    height: 68,
    backgroundColor: Colors.white,
    indicatorColor: const Color(0xFFFFEFD3),
    selectedIndex: 0,
    onDestinationSelected: (index) {
      if (index == 1) Navigator.of(context).pushNamed(Routes.categories);
      if (index == 2) Navigator.of(context).pushNamed(Routes.cart);
      if (index == 3) Navigator.of(context).pushNamed(Routes.profile);
    },
    destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Categories'),
      NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
    ],
  );

  Widget _errorPanel(String message, VoidCallback retry) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(children: [Text(message, textAlign: TextAlign.center), const SizedBox(height: 8), OutlinedButton(onPressed: retry, child: const Text('Try again'))]),
  );

  void _openAllProducts(BuildContext context) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AllProductsScreen()));
}
