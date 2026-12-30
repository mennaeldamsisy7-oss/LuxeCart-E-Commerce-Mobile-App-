import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../cubit/cart_cubit.dart';
import '../../cubit/cart_state.dart';

/// Cart icon with a live count, for the shell's bottom navigation.
class CartBadge extends StatelessWidget {
  const CartBadge({super.key, this.onTap, this.color});

  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previous, current) =>
          previous.cart.itemCount != current.cart.itemCount,
      builder: (context, state) {
        final count = state.cart.itemCount;
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Badge(
              isLabelVisible: count > 0,
              backgroundColor: AppColors.champagneGold,
              textColor: AppColors.midnightNavy,
              label: Text('$count'),
              child: Icon(
                Icons.shopping_bag_outlined,
                color: color ?? AppColors.midnightNavy,
              ),
            ),
          ),
        );
      },
    );
  }
}
