import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Pill search field from the LuxeCart design system: white surface, hairline
/// border, leading search icon and a clear button once there is text.
class LuxeSearchField extends StatelessWidget {
  const LuxeSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onClear,
    this.hintText = 'Search watches, bags, skincare...',
    this.focusNode,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final String hintText;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final hasText = value.text.isNotEmpty;
          return TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            style: textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.outline,
                size: 21,
              ),
              suffixIcon: hasText
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        controller.clear();
                        onClear?.call();
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 19,
                        color: AppColors.outline,
                      ),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          );
        },
      ),
    );
  }
}
