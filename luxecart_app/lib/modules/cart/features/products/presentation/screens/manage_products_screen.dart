import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../cubit/product_management_cubit.dart';
import '../../cubit/product_management_state.dart';
import 'add_product_screen.dart';

/// Seller view: list, add and delete products.
/// Reached from the profile/settings area, not from the shopper's home tab.
class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key, required this.sellerId});

  final String sellerId;

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductManagementCubit>().loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My products')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.midnightNavy,
        foregroundColor: AppColors.warmCream,
        onPressed: _openAddProduct,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: BlocConsumer<ProductManagementCubit, ProductManagementState>(
        listenWhen: (previous, current) =>
            current.errorMessage != null &&
            previous.errorMessage != current.errorMessage,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
              ),
            );
        },
        builder: (context, state) {
          if (state.status == ProductListStatus.loading ||
              state.status == ProductListStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == ProductListStatus.failure) {
            return Center(
              child: FilledButton(
                onPressed: () =>
                    context.read<ProductManagementCubit>().loadProducts(),
                child: const Text('Retry'),
              ),
            );
          }
          if (state.status == ProductListStatus.empty) {
            return const Center(child: Text('You have no products yet.'));
          }
          return RefreshIndicator(
            onRefresh: () =>
                context.read<ProductManagementCubit>().loadProducts(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.pageMargin,
                AppSpacing.pageMargin,
                AppSpacing.xxl * 2,
              ),
              itemCount: state.products.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final product = state.products[index];
                final isDeleting = state.deletingId == product.id;
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(AppSpacing.md),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.image),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: product.coverPictureUrl.isEmpty
                            ? const ColoredBox(color: AppColors.surfaceMuted)
                            : Image.network(
                                product.coverPictureUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const ColoredBox(
                                  color: AppColors.surfaceMuted,
                                ),
                              ),
                      ),
                    ),
                    title: Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      '${money(product.price)}  ·  ${product.stock} in stock',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: isDeleting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : IconButton(
                            tooltip: 'Delete',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error,
                            ),
                            onPressed: () => _confirmDelete(product.id, product.name),
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _openAddProduct() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProductManagementCubit>(),
          child: AddProductScreen(sellerId: widget.sellerId),
        ),
      ),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product added.')),
      );
    }
  }

  Future<void> _confirmDelete(String productId, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('"$name" will be removed from the store.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<ProductManagementCubit>().deleteProduct(productId);
    }
  }
}
