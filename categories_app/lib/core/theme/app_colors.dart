import 'package:flutter/material.dart';

/// LuxeCart colour tokens.
///
/// Every value here is copied from the team's Stitch design system
/// (`docs/design/luxecart_design_system.md`, section "Colors"). Nothing in
/// this file is invented: if the design system changes, change it here once.
class AppColors {
  const AppColors._();

  /// Midnight Navy - brand headers, primary CTAs, active navigation.
  static const Color primary = Color(0xFF10203A);

  /// Deeper navy used behind the primary for gradients and pressed states.
  static const Color primaryDeep = Color(0xFF00081B);

  /// Container tone for navy surfaces (design system `primary-container`).
  static const Color primaryContainer = Color(0xFF10203A);

  /// On-primary text/icon colour.
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Champagne Gold - promotional badges, star ratings, featured highlights.
  static const Color gold = Color(0xFFC8A24A);

  /// Soft gold wash for chips and highlight surfaces.
  static const Color goldSoft = Color(0xFFFFEFD3);

  /// Stronger gold container (`secondary-container`).
  static const Color goldContainer = Color(0xFFFFD577);

  /// Dark Umber - tertiary accent.
  static const Color umber = Color(0xFF5D411F);

  /// Warm Cream - the page background.
  static const Color canvas = Color(0xFFFDF9F3);

  /// White product cards (`surface-container-lowest`).
  static const Color surface = Color(0xFFFFFFFF);

  /// `surface-container-low` - category pills, quiet blocks.
  static const Color surfaceLow = Color(0xFFF7F3ED);

  /// `surface-container` - nested surfaces.
  static const Color surfaceContainer = Color(0xFFF1EDE7);

  /// `surface-container-high`.
  static const Color surfaceHigh = Color(0xFFEBE8E2);

  /// Subtle neutral hairline (`outline-variant`).
  static const Color border = Color(0xFFC5C6CE);

  /// Stronger neutral outline.
  static const Color outline = Color(0xFF75777E);

  /// Primary text (`on-surface`).
  static const Color textPrimary = Color(0xFF1C1C18);

  /// Secondary text (`on-surface-variant`).
  static const Color textSecondary = Color(0xFF44474D);

  /// Success (`success`).
  static const Color success = Color(0xFF1B6B45);

  /// Error (`error`).
  static const Color error = Color(0xFFBA1A1A);

  /// Error container for soft error surfaces.
  static const Color errorSoft = Color(0xFFFFDAD6);

  /// Star rating colour (gold, per the design system).
  static const Color star = gold;

  /// Ambient shadow: `0 4px 16px rgba(16, 32, 58, 0.08)`.
  static const Color shadow = Color(0x1410203A);
}

/// Radii from the design system (`rounded` scale).
class AppRadii {
  const AppRadii._();

  static const double sm = 6;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 9999;
}

/// Spacing scale: a strict 4px grid with 16px page margins.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double section = 24;
  static const double pageMargin = 16;

  /// Height of the fixed bottom navigation bar.
  static const double bottomNavHeight = 68;
}
