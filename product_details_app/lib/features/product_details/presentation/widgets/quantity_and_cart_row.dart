import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Quantity stepper paired side-by-side with the primary Add to cart button.
class QuantityAndCartRow extends StatelessWidget {
  const QuantityAndCartRow({
    super.key,
    required this.quantity,
    required this.canDecrement,
    required this.canIncrement,
    required this.isOutOfStock,
    required this.onDecrement,
    required this.onIncrement,
    required this.onAddToCart,
  });

  final int quantity;
  final bool canDecrement;
  final bool canIncrement;
  final bool isOutOfStock;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepperButton(
                key: const Key('qty_decrement'),
                icon: Icons.remove_rounded,
                enabled: canDecrement && !isOutOfStock,
                tooltip: 'Decrease quantity',
                onPressed: onDecrement,
              ),
              SizedBox(
                width: 30,
                child: Text(
                  '$quantity',
                  key: const Key('qty_value'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _StepperButton(
                key: const Key('qty_increment'),
                icon: Icons.add_rounded,
                enabled: canIncrement && !isOutOfStock,
                tooltip: 'Increase quantity',
                onPressed: onIncrement,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              key: const Key('add_to_cart_button'),
              onPressed: isOutOfStock ? null : onAddToCart,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.skeleton,
                foregroundColor: Colors.white,
                disabledForegroundColor: AppColors.textMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: Icon(
                isOutOfStock
                    ? Icons.remove_shopping_cart_outlined
                    : Icons.shopping_cart_outlined,
                size: 18,
              ),
              label: Text(
                isOutOfStock ? 'Out of stock' : 'Add to cart',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    super.key,
    required this.icon,
    required this.enabled,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final bool enabled;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 46,
      child: IconButton(
        onPressed: enabled ? onPressed : null,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        icon: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.textPrimary : AppColors.textMuted,
        ),
      ),
    );
  }
}
