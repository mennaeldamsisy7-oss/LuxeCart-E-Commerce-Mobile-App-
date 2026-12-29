import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Presentation sugar for a raw API category: an icon and a short subtitle.
///
/// Category names and slugs always come from the API; this file only supplies
/// decoration, and every lookup has a fallback so a category the backend adds
/// later still renders correctly.
class CategoryStyle {
  const CategoryStyle._();

  static const Map<String, String> _subtitles = <String, String>{
    'beauty': 'Skincare and makeup',
    'fragrances': 'Signature scents',
    'furniture': 'Pieces for your space',
    'groceries': 'Everyday essentials',
    'home-decoration': 'Objects for your space',
    'kitchen-accessories': 'Tools for the kitchen',
    'laptops': 'Work and play machines',
    'mens-shirts': 'Everyday shirts',
    'mens-shoes': 'Footwear for him',
    'mens-watches': 'Timepieces for him',
    'mobile-accessories': 'Gear for your phone',
    'motorcycle': 'Ride in style',
    'skin-care': 'Glow and daily care',
    'smartphones': 'The latest devices',
    'sports-accessories': 'Train and play',
    'sunglasses': 'Shade with style',
    'tablets': 'Bigger screens',
    'tops': 'Everyday layers',
    'vehicle': 'Cars and driving',
    'womens-bags': 'Carry the everyday',
    'womens-dresses': 'Wardrobe essentials',
    'womens-jewellery': 'Small, shining things',
    'womens-shoes': 'Footwear for her',
    'womens-watches': 'Timepieces for her',
  };

  static const Map<String, IconData> _icons = <String, IconData>{
    'beauty': Icons.brush_rounded,
    'fragrances': Icons.local_florist_rounded,
    'furniture': Icons.chair_rounded,
    'groceries': Icons.shopping_basket_rounded,
    'home-decoration': Icons.light_rounded,
    'kitchen-accessories': Icons.kitchen_rounded,
    'laptops': Icons.laptop_mac_rounded,
    'mens-shirts': Icons.checkroom_rounded,
    'mens-shoes': Icons.directions_walk_rounded,
    'mens-watches': Icons.watch_rounded,
    'mobile-accessories': Icons.phone_iphone_rounded,
    'motorcycle': Icons.two_wheeler_rounded,
    'skin-care': Icons.spa_rounded,
    'smartphones': Icons.smartphone_rounded,
    'sports-accessories': Icons.sports_soccer_rounded,
    'sunglasses': Icons.visibility_rounded,
    'tablets': Icons.tablet_mac_rounded,
    'tops': Icons.dry_cleaning_rounded,
    'vehicle': Icons.directions_car_rounded,
    'womens-bags': Icons.shopping_bag_rounded,
    'womens-dresses': Icons.woman_rounded,
    'womens-jewellery': Icons.diamond_rounded,
    'womens-shoes': Icons.directions_walk_rounded,
    'womens-watches': Icons.watch_later_rounded,
  };

  /// Warm cream/gold washes in the LuxeCart palette, cycled by slug so
  /// neighbouring tiles never repeat the same tone.
  static const List<List<Color>> _gradients = <List<Color>>[
    <Color>[AppColors.goldSoft, AppColors.canvas],
    <Color>[AppColors.surfaceLow, AppColors.surface],
    <Color>[AppColors.surfaceContainer, AppColors.canvas],
  ];

  static List<Color> gradientFor(String slug) {
    if (slug.isEmpty) return _gradients.first;
    final sum = slug.codeUnits.fold<int>(0, (total, unit) => total + unit);
    return _gradients[sum % _gradients.length];
  }

  static String subtitleFor(String slug) =>
      _subtitles[slug] ?? 'Explore the collection';

  static IconData iconFor(String slug) =>
      _icons[slug] ?? Icons.category_rounded;
}
