import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/main.dart';

import 'shots/helpers.dart';

void main() {
  testWidgets('arabic screens', (tester) async {
    await tester.runAsync(() => loadFonts(
        arabicFont: '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'));
    await startApp(tester);

    nav(tester).pushNamed(Routes.profile);
    await shot(tester, 'profile');

    await tester.ensureVisible(find.byIcon(Icons.settings));
    await tester.tap(find.byIcon(Icons.settings));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.inventory_2_outlined));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'demo-seller');
    await tester.tap(find.byType(TextButton).last);
    await shot(tester, 'manage');
  });
}
