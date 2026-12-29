import 'package:flutter/material.dart';

import 'feature_placeholder.dart';

/// App shell navigation for the standalone project.
///
/// The team's shared app owns the real bottom navigation. This widget mirrors
/// the four tabs agreed for LuxeCart (Home, Categories, Cart, Profile) so the
/// feature looks at home in a standalone build; the three tabs that belong to
/// other members explain themselves instead of pretending to work.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, this.currentIndex = 1});

  final int currentIndex;

  static const List<String> _labels = <String>[
    'Home',
    'Categories',
    'Cart',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE6E2DC))),
        boxShadow: [
          BoxShadow(
            color: Color(0x1410203A),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          if (index == currentIndex) return;
          showMemberPlaceholder(context, _labels[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag_rounded),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
