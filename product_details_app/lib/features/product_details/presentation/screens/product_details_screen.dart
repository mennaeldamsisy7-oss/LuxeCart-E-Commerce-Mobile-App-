import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../cubit/product_details_cubit.dart';
import '../../cubit/product_details_state.dart';
import '../../data/models/product_model.dart';
import '../widgets/ecomo_app_bar.dart';
import '../widgets/ecomo_bottom_nav.dart';
import '../widgets/image_variant_chips.dart';
import '../widgets/product_error_view.dart';
import '../widgets/product_image_gallery.dart';
import '../widgets/product_loading_view.dart';
import '../widgets/product_switcher_sheet.dart';
import '../widgets/quantity_and_cart_row.dart';
import '../widgets/review_card.dart';

/// Callback fired when the user adds a product quantity to the cart.
typedef AddToCartCallback = void Function(ProductModel product, int quantity);

/// Full Product Details screen matching the E-COMO reference design and wired
/// to `https://dummyjson.com/products`.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    this.onBack,
    this.onAddToCart,
    this.onNavigateTab,
    this.showBottomNav = true,
  });

  final VoidCallback? onBack;
  final AddToCartCallback? onAddToCart;
  final ValueChanged<int>? onNavigateTab;
  final bool showBottomNav;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _selectedTabIndex = 0;

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleAddToCart(ProductDetailsCubit cubit, ProductModel product) {
    final added = cubit.addToCart();
    if (added <= 0) return;

    widget.onAddToCart?.call(product, added);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Added $added × ${product.title} to cart',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
  }

  void _handleNavTap(int index) {
    setState(() => _selectedTabIndex = index);

    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(index);
      return;
    }

    if (index == 0) return;

    const tabNames = ['Home', 'Categories', 'Cart', 'Profile'];
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${tabNames[index]} screen connects in team integration.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openProductSwitcher(ProductDetailsState state) {
    final cubit = context.read<ProductDetailsCubit>();
    ProductSwitcherSheet.show(
      context,
      products: state.catalog,
      selectedProductId: state.product?.id,
      onSelect: cubit.selectProduct,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        final cubit = context.read<ProductDetailsCubit>();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: EcomoAppBar(
            onSwitchProductTap: state.catalog.isNotEmpty
                ? () => _openProductSwitcher(state)
                : () => cubit.load(forceRefresh: true),
          ),
          body: _buildBody(context, cubit, state),
          bottomNavigationBar: widget.showBottomNav
              ? EcomoBottomNav(
                  currentIndex: _selectedTabIndex,
                  cartCount: state.cartCount,
                  onTap: _handleNavTap,
                )
              : null,
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ProductDetailsCubit cubit,
    ProductDetailsState state,
  ) {
    if (state.isLoading && state.product == null) {
      return const ProductLoadingView();
    }

    if (state.status == ProductDetailsStatus.failure && state.product == null) {
      return ProductErrorView(
        message: state.errorMessage ?? 'Something went wrong.',
        onRetry: () => cubit.load(forceRefresh: true),
      );
    }

    final product = state.product;
    if (product == null) {
      return ProductErrorView(
        message: 'No product data available.',
        onRetry: () => cubit.load(forceRefresh: true),
      );
    }

    final images = product.displayImages;
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => cubit.load(productId: product.id, forceRefresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('back_button'),
              onPressed: _handleBack,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text(
                'Back',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ProductImageGallery(
            images: images,
            selectedIndex: state.selectedImageIndex,
            onPageChanged: cubit.selectImage,
            heroTag: 'product-image-${product.id}',
          ),
          const SizedBox(height: 14),
          ImageVariantChips(
            imageCount: images.length,
            selectedIndex: state.selectedImageIndex,
            onSelected: cubit.selectImage,
          ),
          const SizedBox(height: 22),
          Text(
            Formatters.formatCategory(product.category),
            style: textTheme.labelMedium,
          ),
          const SizedBox(height: 6),
          Text(
            product.title,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                Formatters.formatPrice(product.price),
                style: textTheme.headlineSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.star_border_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                Formatters.formatRating(product.rating),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            product.description.isEmpty
                ? 'No description provided for this product.'
                : product.description,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          QuantityAndCartRow(
            quantity: state.quantity,
            canDecrement: state.canDecrement,
            canIncrement: state.canIncrement,
            isOutOfStock: product.isOutOfStock,
            onDecrement: cubit.decrementQuantity,
            onIncrement: cubit.incrementQuantity,
            onAddToCart: () => _handleAddToCart(cubit, product),
          ),
          const Divider(
            height: 44,
            thickness: 1,
            color: AppColors.divider,
          ),
          Text(
            'Customer reviews',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          if (product.reviews.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: const Text(
                'No reviews yet for this product.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            for (int i = 0; i < product.reviews.length; i++) ...[
              ReviewCard(review: product.reviews[i]),
              if (i != product.reviews.length - 1) const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
