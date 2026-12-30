import 'package:flutter/material.dart';

import 'product_card.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.cartCount = 0});
  final int cartCount;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 38, height: 38,
        decoration: BoxDecoration(color: luxeNavy, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.shopping_bag_outlined, color: luxeGold, size: 21),
      ),
      const SizedBox(width: 10),
      const Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('LuxeCart', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: luxeNavy)),
          Text('Welcome back', style: TextStyle(fontSize: 11, color: Color(0xFF77736D))),
        ],
      )),
      Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications'))),
            style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: luxeNavy),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          if (cartCount > 0)
            Positioned(right: 2, top: 1, child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: luxeGold, shape: BoxShape.circle),
              child: Text('$cartCount', style: const TextStyle(fontSize: 9, color: luxeNavy, fontWeight: FontWeight.bold)),
            )),
        ],
      ),
    ],
  );
}
