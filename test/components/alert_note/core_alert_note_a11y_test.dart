import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../painted_pixels.dart';
import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

void main() {
  const infoMessage = 'Judy gets no prices or markup here. Your 15% markup is '
      'still saved.';

  group('CoreAlertNote – accessibility', () {
    testWidgets('alert note text meets 4.5:1 in both themes', (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => const CoreAlertNote(
          message: 'Not your own rates. Anything you pick is tagged Sample '
              'rate until you save it as your default.',
        ),
        find.byType(CoreAlertNote),
      );
    });

    testWidgets('info note text meets 4.5:1 in both themes', (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => const CoreAlertNote(
          message: infoMessage,
          variant: CoreAlertNoteVariant.info,
        ),
        find.byType(CoreAlertNote),
      );
    });

    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets('info icon holds 3:1 on the fill in $name', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            const CoreAlertNote(
              message: infoMessage,
              variant: CoreAlertNoteVariant.info,
            ),
            theme: theme,
          ),
        );
        final icon = tester.widget<CoreIconWidget>(
          find.byKey(CoreAlertNote.iconKey),
        );
        final box = tester.widget<DecoratedBox>(
          find.byKey(CoreAlertNote.boxKey),
        );

        expect(
          (icon.color, (box.decoration as BoxDecoration).color),
          isA<(Color, Color)>().having(
            (colors) => contrast(colors.$1, colors.$2),
            'contrast of the icon on the fill',
            greaterThanOrEqualTo(3),
          ),
        );
      });
    }
  });
}
