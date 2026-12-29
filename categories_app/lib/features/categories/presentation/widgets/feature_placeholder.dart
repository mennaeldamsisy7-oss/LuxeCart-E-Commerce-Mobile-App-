import 'package:flutter/material.dart';

/// The standalone project only contains Member 3's feature. Tapping anything
/// that belongs to another team member explains that instead of pretending.
void showMemberPlaceholder(BuildContext context, String label) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('$label belongs to another team member, not part of this feature.'),
        duration: const Duration(seconds: 2),
      ),
    );
}
