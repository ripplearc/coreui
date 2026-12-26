import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

void main() {
  group('CoreEstimateTotalBar – accessibility', () {
    testWidgets(
        'text meets 4.5:1 and slot buttons keep 48 dp targets in '
        'both themes', (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreEstimateTotalBar(
          label: 'Total',
          amount: r'$4,209.58',
          note: r'Cost $3,658.62 · Markup $550.96',
          trailing: const CoreButton(
            label: 'Preview',
            fullWidth: false,
            onPressed: null,
          ),
          actions: Row(
            spacing: CoreSpacing.space3,
            children: [
              Expanded(
                child: CoreButton(
                  label: 'Add cost',
                  variant: CoreButtonVariant.secondary,
                  onPressed: () {},
                ),
              ),
              Expanded(
                child: CoreButton(label: 'Preview', onPressed: () {}),
              ),
            ],
          ),
        ),
        find.byType(CoreEstimateTotalBar),
      );
    });

    testWidgets('document preview text meets 4.5:1 in both themes',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => const CoreEstimateTotalBar.documentPreview(
          label: 'Total',
          amount: r'$4,209.58',
        ),
        find.byType(CoreEstimateTotalBar),
      );
    });
  });
}
