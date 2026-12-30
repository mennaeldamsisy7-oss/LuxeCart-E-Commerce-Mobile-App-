import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Top brand header displaying the `E-COMO.` logo mark and the trailing
/// catalog-switcher / API products action.
class EcomoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EcomoAppBar({
    super.key,
    this.onSwitchProductTap,
  });

  final VoidCallback? onSwitchProductTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              const Text(
                'LuxeCart',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onSwitchProductTap,
                tooltip: 'Browse API products',
                icon: const Icon(
                  Icons.account_tree_outlined,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
