import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

const _rowsKey = Key('document_row_a11y_rows');

void main() {
  group('CoreDocumentRow – accessibility', () {
    testWidgets('document row text meets 4.5:1 in both themes', (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => Container(
          key: _rowsKey,
          color: theme.coreColors.pageBackground,
          width: 388,
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CoreDocumentRow.summary(label: 'Materials', amount: r'$1,436.62'),
              CoreDocumentRow.category(label: 'Labor', amount: r'$1,557.00'),
              CoreDocumentRow.line(
                label: 'Hang & finish — labor',
                amount: r'$832.00',
                detail: r'16 h at $52.00/h',
              ),
              CoreDocumentRow.subtotal(
                label: 'Subtotal',
                amount: r'$3,658.62',
              ),
              CoreDocumentRow.markup(
                label: 'Markup · Per category',
                amount: r'$553.80',
                rates: ['Materials 20%', r'Labor +$199.98'],
              ),
            ],
          ),
        ),
        find.byKey(_rowsKey),
      );
    });
  });
}
