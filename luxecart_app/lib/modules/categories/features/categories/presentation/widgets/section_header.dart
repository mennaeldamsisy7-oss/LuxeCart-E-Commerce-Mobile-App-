import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Editorial section header: a small gold eyebrow, a serif title, and an
/// optional text action on the trailing edge.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.pageMargin,
      AppSpacing.xl,
      AppSpacing.pageMargin,
      AppSpacing.md,
    ),
  });

  final String title;
  final String? eyebrow;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(eyebrow!.toUpperCase(), style: _eyebrowStyle),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(
                  title,
                  style: textTheme.headlineMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

const TextStyle _eyebrowStyle = TextStyle(
  fontFamily: 'AfacadFlux',
  fontSize: 11,
  fontWeight: FontWeight.w600,
  letterSpacing: 1.4,
  color: AppColors.gold,
);
