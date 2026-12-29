import 'package:flutter/material.dart';

import 'app_colors.dart';

/// LuxeCart type scale.
///
/// Families and sizes come from the Stitch design system
/// (`docs/design/luxecart_design_system.md`, section "Typography"):
/// Playfair Display for editorial headings, Afacad Flux for UI copy.
class AppTypography {
  const AppTypography._();

  static const String display = 'PlayfairDisplay';
  static const String body = 'AfacadFlux';

  /// Full Material text theme built from the design system scale.
  static TextTheme textTheme() {
    const base = TextStyle(
      fontFamily: body,
      color: AppColors.textPrimary,
      height: 1.35,
    );

    return TextTheme(
      displayLarge: base.copyWith(
        fontFamily: display,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 42 / 36,
        letterSpacing: -0.5,
      ),
      displayMedium: base.copyWith(
        fontFamily: display,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.25,
      ),
      displaySmall: base.copyWith(
        fontFamily: display,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.2,
      ),
      headlineLarge: base.copyWith(
        fontFamily: display,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.2,
      ),
      headlineMedium: base.copyWith(
        fontFamily: display,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 26 / 20,
      ),
      headlineSmall: base.copyWith(
        fontFamily: display,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
      ),
      titleLarge: base.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      titleMedium: base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
      ),
      titleSmall: base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
      ),
      bodyLarge: base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
      ),
      bodyMedium: base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
      ),
      bodySmall: base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        letterSpacing: 0.1,
      ),
      labelLarge: base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 18 / 14,
        letterSpacing: 0.1,
      ),
      labelMedium: base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.2,
      ),
      labelSmall: base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 14 / 11,
        letterSpacing: 0.2,
      ),
    );
  }

  /// Brand wordmark: Playfair, wide tracking, used in the header.
  static const TextStyle wordmark = TextStyle(
    fontFamily: display,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.4,
    color: AppColors.primary,
  );

  /// Small all-caps editorial eyebrow above a section title.
  static const TextStyle eyebrow = TextStyle(
    fontFamily: body,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    color: AppColors.gold,
  );
}
