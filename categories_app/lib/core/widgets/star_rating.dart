import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Compact rating badge: a gold star plus the numeric value.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.rating, this.size = 13});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size, color: AppColors.star),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontFamily: 'AfacadFlux',
            fontSize: size - 1,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
