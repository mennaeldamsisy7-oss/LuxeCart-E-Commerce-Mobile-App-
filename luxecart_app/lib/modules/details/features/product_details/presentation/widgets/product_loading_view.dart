import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Placeholder skeleton mimicking the Product Details layout while loading.
class ProductLoadingView extends StatelessWidget {
  const ProductLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const _Block(width: 68, height: 18, radius: 6),
        const SizedBox(height: 14),
        AspectRatio(
          aspectRatio: 1.08,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.skeleton,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            _Block(width: 82, height: 38, radius: 12),
            SizedBox(width: 10),
            _Block(width: 96, height: 38, radius: 12),
            SizedBox(width: 10),
            _Block(width: 100, height: 38, radius: 12),
          ],
        ),
        const SizedBox(height: 22),
        const _Block(width: 72, height: 14, radius: 6),
        const SizedBox(height: 10),
        const _Block(width: 220, height: 30, radius: 8),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Block(width: 96, height: 24, radius: 6),
            _Block(width: 48, height: 18, radius: 6),
          ],
        ),
        const SizedBox(height: 16),
        const _Block(width: double.infinity, height: 14, radius: 6),
        const SizedBox(height: 8),
        const _Block(width: 240, height: 14, radius: 6),
        const SizedBox(height: 22),
        const Row(
          children: [
            _Block(width: 112, height: 48, radius: 12),
            SizedBox(width: 12),
            Expanded(child: _Block(height: 48, radius: 12)),
          ],
        ),
        const SizedBox(height: 28),
        const _Block(width: 164, height: 22, radius: 6),
        const SizedBox(height: 14),
        const _Block(width: double.infinity, height: 76, radius: 14),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    this.width,
    required this.height,
    required this.radius,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
