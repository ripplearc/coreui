import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

double _contrastRatio(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
}

void main() {
  group('CoreTextLink – accessibility', () {
    testWidgets(
        'meets tap target, label and contrast guidelines in both themes',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreTextLink(label: 'Save as my default', onPressed: () {}),
        find.byType(CoreTextLink),
      );
    });

    testWidgets('a short label still meets the tap target in both themes',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreTextLink(label: 'Go', onPressed: () {}),
        find.byType(CoreTextLink),
      );
    });

    testWidgets('a disabled link keeps its label and tap size in both themes',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => const CoreTextLink(
          label: 'Save as my default',
          onPressed: null,
        ),
        find.byType(CoreTextLink),
      );
    });

    // The guideline samples the link at rest only, so the pressed colour is
    // checked on its own.
    for (final theme in kA11yTestThemes) {
      final colors = theme.coreColors;
      for (final (name, color) in [
        ('textLink', colors.textLink),
        ('buttonPress', colors.buttonPress),
      ]) {
        test(
            '$name on the page background meets 4.5:1 – '
            '${theme.brightness.name}', () {
          expect(
            _contrastRatio(color, colors.pageBackground),
            greaterThanOrEqualTo(4.5),
          );
        });
      }
    }
  });
}
