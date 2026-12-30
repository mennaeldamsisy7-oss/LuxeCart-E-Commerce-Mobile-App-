import 'package:flutter/material.dart';

/// LuxeCart colour tokens, taken from the team's Stitch design system.
/// Keep these as the single source of truth; do not hardcode hex values
/// inside widgets.
abstract final class AppColors {
  static const midnightNavy = Color(0xFF10203A);
  static const warmCream = Color(0xFFFDF9F3);
  static const champagneGold = Color(0xFFC8A24A);
  static const goldSoft = Color(0xFFFFEFD3);
  static const goldContainer = Color(0xFFFFD577);
  static const darkUmber = Color(0xFF5D411F);

  static const success = Color(0xFF1B6B45);
  static const error = Color(0xFFBA1A1A);

  static const border = Color(0xFFC5C6CE);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceQuiet = Color(0xFFF7F3ED);
  static const surfaceMuted = Color(0xFFF1EDE7);
  static const surfaceDeep = Color(0xFFEBE8E2);

  static const textPrimary = Color(0xFF1C1C18);
  static const textSecondary = Color(0xFF44474D);
}

/// 4px spacing grid used across the app.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const pageMargin = 16.0;
  static const navHeight = 68.0;
}

/// Card / banner / chip radii from the design system.
abstract final class AppRadius {
  static const card = 16.0;
  static const banner = 20.0;
  static const image = 12.0;
  static const pill = 999.0;
}
