import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

void main() {
  group('CoreOptionRow – accessibility', () {
    // Flutter's tap target, label and contrast guidelines skip disabled
    // nodes, so a disabled row is not checked here; its look is in the
    // golden and its behaviour in core_option_row_test.dart.
    for (final (name, description) in [
      ('with a description', 'Gallon'),
      ('without a description', null),
    ]) {
      for (final selected in [false, true]) {
        testWidgets(
            '${selected ? 'selected' : 'unselected'} row $name meets tap '
            'target, label and contrast guidelines', (tester) async {
          await setupA11yTest(tester);

          await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
            tester,
            (theme) => Padding(
              // The tap target guideline skips a node at the screen edge.
              padding: const EdgeInsets.all(16),
              child: CoreOptionRow(
                label: 'gal',
                description: description,
                selected: selected,
                onSelected: () {},
              ),
            ),
            find.byType(CoreOptionRow),
          );
        });
      }
    }
  });
}
