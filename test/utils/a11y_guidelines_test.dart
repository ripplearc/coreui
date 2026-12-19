import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'a11y_guidelines.dart';

void main() {
  group('setupA11yTest', () {
    testWidgets('sets the view itself to a 375 x 667 dp phone at 2x',
        (tester) async {
      await setupA11yTest(tester);
      late Size screen;
      await tester.pumpWidget(
        Builder(builder: (context) {
          screen = MediaQuery.sizeOf(context);
          return const SizedBox();
        }),
      );

      expect(tester.view.devicePixelRatio, kDefaultA11yDevicePixelRatio);
      expect(tester.view.physicalSize, const Size(750, 1334));
      expect(screen, kDefaultA11yScreenSize);
    });

    // Tear-downs run in reverse order, so this check, registered before
    // setupA11yTest registers its own, runs after the view is put back.
    testWidgets('puts the view back after the test', (tester) async {
      addTearDown(() {
        expect(tester.view.devicePixelRatio, 3);
        expect(tester.view.physicalSize, const Size(2400, 1800));
      });

      await setupA11yTest(tester);

      expect(tester.view.devicePixelRatio, kDefaultA11yDevicePixelRatio);
    });
  });
}
