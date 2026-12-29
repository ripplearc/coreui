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
  group('CoreStandardIconButton – accessibility', () {
    testWidgets('meets tap target and label guidelines', (tester) async {
      await setupA11yTest(tester);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreStandardIconButton(
          icon: CoreIcons.history,
          onTap: () {},
          semanticLabel: 'History',
        ),
        find.byType(CoreStandardIconButton),
      );
    });

    // WCAG 1.4.11 asks 3:1 of the only sign of what a button does and of its
    // focus.
    for (final theme in kA11yTestThemes) {
      final colors = theme.coreColors;
      final surfaces = {
        'the page': colors.pageBackground,
        'the display': colors.backgroundBlueLight,
        'the history': colors.backgroundBlueMid,
      };
      final pressedLayer = (theme.brightness == Brightness.dark
              ? colors.textHeadline
              : colors.backgroundDarkGray)
          .withValues(alpha: 0.08);
      final parts = {
        'icon': (colors.iconDark, colors.transparent),
        'pressed icon': (colors.iconDark, pressedLayer),
        'focus ring': (colors.outlineFocus, colors.transparent),
      };
      for (final MapEntry(key: surface, value: background)
          in surfaces.entries) {
        for (final MapEntry(key: part, value: (foreground, layer))
            in parts.entries) {
          final name = '$part on $surface – ${theme.brightness.name}';
          test('the $name holds 3:1', () {
            final ratio = _contrastRatio(
              foreground,
              Color.alphaBlend(layer, background),
            );

            expect(ratio, greaterThanOrEqualTo(3), reason: '$name: $ratio:1');
          });
        }
      }
    }
  });
}
