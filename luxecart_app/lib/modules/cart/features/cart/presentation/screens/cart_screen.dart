import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../cubit/cart_cubit.dart';
import '../../cubit/cart_state.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary.dart';

/// Cart screen for Member 5's part.
///
/// The cubit is provided above this screen (see README): the same instance is
/// used by the product details screen's "Add to cart" button, so the badge and
/// this screen never disagree.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CartCubit>();
    if (cubit.state.status == CartStatus.initial) {
      cubit.loadCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            buildWhen: (previous, current) =>
                previous.cart.itemCount != current.cart.itemCount,
            builder: (context, state) => Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
              child: Center(
                child: Text(
                  '${state.cart.itemCount} items',
                  style: const TextStyle(fontSize: 13, color: AppColors.goldSoft),
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocConsumer<CartCubit, CartState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage &&
            current.errorMessage != null,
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
          if (state.status == CartStatus.loading ||
              state.status == CartStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == CartStatus.failure) {
            return _CartMessage(
              icon: Icons.wifi_off_rounded,
              title: 'Could not load your cart',
              subtitle: state.errorMessage ?? 'Try again in a moment.',
              actionLabel: 'Retry',
              onAction: () => context.read<CartCubit>().loadCart(),
            );
          }
          if (state.isEmpty) {
            return const _CartMessage(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              subtitle: 'Products you add will show up here.',
            );
          }

          final cubit = context.read<CartCubit>();
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: cubit.loadCart,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    itemCount: state.cart.items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final item = state.cart.items[index];
                      return CartItemCard(
                        item: item,
                        isBusy: state.busyItemId == item.itemId,
                        onIncrease: () => cubit.increase(item.itemId),
                        onDecrease: () => cubit.decrease(item.itemId),
                        onRemove: () => cubit.remove(item.itemId),
                      );
                    },
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: CartSummary(
                  state: state,
                  onApplyCoupon: cubit.applyCoupon,
                  onCheckout: () => _onCheckout(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onCheckout(BuildContext context) {
    // Checkout itself belongs to whoever owns `POST /api/orders/checkout`.
    // Hand the cart id and the totals over instead of duplicating that call.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Checkout is handled by the orders flow.')),
    );
  }
}

class _CartMessage extends StatelessWidget {
  const _CartMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: AppColors.champagneGold),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(subtitle, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
