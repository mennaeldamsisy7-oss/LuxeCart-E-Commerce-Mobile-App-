import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../cubit/cart_state.dart';

/// Coupon field + subtotal / discount / total + the checkout button.
class CartSummary extends StatefulWidget {
  const CartSummary({
    super.key,
    required this.state,
    required this.onApplyCoupon,
    required this.onCheckout,
  });

  final CartState state;
  final ValueChanged<String> onApplyCoupon;
  final VoidCallback onCheckout;

  @override
  State<CartSummary> createState() => _CartSummaryState();
}

class _CartSummaryState extends State<CartSummary> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.state.cart;
    final coupon = widget.state.coupon;
    final subtotal = coupon?.originalTotal ?? cart.total;
    final discount = coupon?.discountAmount ?? cart.productDiscount;
    final total = coupon?.finalTotal ?? cart.total;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(hintText: 'Coupon code'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: widget.state.isApplyingCoupon
                      ? null
                      : () => widget.onApplyCoupon(_controller.text),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.midnightNavy,
                    side: const BorderSide(color: AppColors.midnightNavy),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                  ),
                  child: widget.state.isApplyingCoupon
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Apply'),
                ),
              ),
            ],
          ),
          if (widget.state.couponMessage != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                widget.state.couponMessage!,
                style: TextStyle(
                  fontSize: 12,
                  color: coupon != null ? AppColors.success : AppColors.error,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _SummaryRow(label: 'Subtotal', value: money(subtotal)),
          if (discount > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            _SummaryRow(
              label: 'Discount',
              value: '-${money(discount)}',
              valueColor: AppColors.success,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          _SummaryRow(label: 'Total', value: money(total), emphasise: true),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: widget.onCheckout,
            child: const Text('Checkout'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasise = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: emphasise ? 15 : 13,
            fontWeight: emphasise ? FontWeight.w700 : FontWeight.w500,
            color: emphasise ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasise ? 17 : 13,
            fontWeight: FontWeight.w700,
            color: valueColor ??
                (emphasise ? AppColors.midnightNavy : AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
