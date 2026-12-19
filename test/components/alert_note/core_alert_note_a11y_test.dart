import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

void main() {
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
  });
}
