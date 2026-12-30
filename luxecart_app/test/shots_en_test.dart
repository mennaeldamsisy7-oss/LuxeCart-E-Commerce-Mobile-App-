import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/main.dart';

import 'shots/helpers.dart';

void main() {
  testWidgets('english screens', (tester) async {
    await tester.runAsync(loadFonts);
    final cart = await startApp(tester);
    await shot(tester, 'home');

    for (final (route, name) in [
      (Routes.login, 'login'),
      (Routes.register, 'register'),
    ]) {
      nav(tester).pushNamed(route);
      await shot(tester, name);
      nav(tester).pop();
      await settle(tester);
    }

    nav(tester).pushNamed(Routes.details, arguments: '1');
    await shot(tester, 'details');
    nav(tester).pop();
    await settle(tester);

    nav(tester).pushNamed(Routes.cart);
    await shot(tester, 'cart');
    cart.applyCoupon('SAVE10');
    await settle(tester);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await shot(tester, 'coupon');
  });
}
