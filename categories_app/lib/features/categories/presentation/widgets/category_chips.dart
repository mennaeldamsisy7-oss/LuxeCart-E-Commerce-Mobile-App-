import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/category_index.dart';
import '../../data/models/category_model.dart';
import 'category_style.dart';

/// Horizontal category switcher: pill chips, navy when selected, with the
/// real product count when the index has one.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selectedSlug,
    required this.onSelected,
    this.index = const CategoryIndex(),
    this.allLabel = 'All',
    this.showCounts = true,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.pageMargin,
      AppSpacing.sm,
      AppSpacing.pageMargin,
      AppSpacing.md,
    ),
  });

  final List<CategoryModel> categories;
  final String? selectedSlug;

  /// Called with the tapped category, or null for the leading chip.
  final ValueChanged<CategoryModel?> onSelected;

  final CategoryIndex index;
  final String allLabel;
  final bool showCounts;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: categories.length + 1,
        separatorBuilder: (context, i) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          if (i == 0) {
            return _Chip(
              label: allLabel,
              selected: selectedSlug == null,
              onTap: () => onSelected(null),
            );
          }
          final category = categories[i - 1];
          final showCount = showCounts && index.counts.containsKey(category.slug);
          return _Chip(
            label: category.name,
            count: showCount ? index.countFor(category.slug) : null,
            icon: CategoryStyle.iconFor(category.slug),
            selected: category.slug == selectedSlug,
            onTap: () => onSelected(category),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final foreground = selected ? AppColors.onPrimary : AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: textTheme.labelLarge?.copyWith(
                color: foreground,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.onPrimary.withValues(alpha: 0.16)
                      : AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '$count',
                  style: textTheme.labelSmall?.copyWith(
                    color: selected ? AppColors.onPrimary : AppColors.umber,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
