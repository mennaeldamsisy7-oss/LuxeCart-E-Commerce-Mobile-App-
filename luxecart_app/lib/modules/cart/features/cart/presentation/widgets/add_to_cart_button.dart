import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../cubit/cart_cubit.dart';

/// Drop this into Member 4's product details screen.
/// It owns the pending state and the feedback, so the details screen only has
/// to pass the product id and whether the product is in stock.
class AddToCartButton extends StatefulWidget {
  const AddToCartButton({
    super.key,
    required this.productId,
    this.quantity = 1,
    this.inStock = true,
  });

  final String productId;
  final int quantity;
  final bool inStock;

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton> {
  bool _isAdding = false;

  Future<void> _add() async {
    setState(() => _isAdding = true);
    final messenger = ScaffoldMessenger.of(context);
    final added = await context
        .read<CartCubit>()
        .addProduct(widget.productId, quantity: widget.quantity);
    if (!mounted) return;
    setState(() => _isAdding = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(added ? 'Added to cart.' : 'Could not add this item.'),
          backgroundColor: added ? AppColors.success : AppColors.error,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: (!widget.inStock || _isAdding) ? null : _add,
      icon: _isAdding
          ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.warmCream,
              ),
            )
          : const Icon(Icons.shopping_bag_outlined, size: 18),
      label: Text(widget.inStock ? 'Add to cart' : 'Out of stock'),
    );
  }
}
