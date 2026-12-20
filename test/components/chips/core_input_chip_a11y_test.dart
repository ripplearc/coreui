import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

void main() {
  group('CoreInputChip – accessibility', () {
    testWidgets('remove button meets tap target and label guidelines in both themes', (
      tester,
    ) async {
      await setupA11yTest(tester);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreInputChip(
          label: 'alice@example.com',
          onRemove: () {},
        ),
        find.byKey(CoreInputChip.removeButtonKey),
      );
    });

    testWidgets(
      'remove button meets guidelines with a custom removeSemanticLabel in both themes',
      (tester) async {
        await setupA11yTest(tester);

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (theme) => CoreInputChip(
            label: 'alice@example.com',
            onRemove: () {},
            removeSemanticLabel: 'Supprimer alice@example.com',
          ),
          find.byKey(CoreInputChip.removeButtonKey),
        );
      },
    );

    testWidgets(
        'whole chip meets tap target and label guidelines with '
        'removeOnChipTap in both themes', (tester) async {
      await setupA11yTest(tester);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreInputChip(
          label: 'Jan 05, 2026',
          onRemove: () {},
          removeOnChipTap: true,
        ),
        find.byType(CoreInputChip),
      );
    });

    for (final wholeChip in [false, true]) {
      testWidgets(
          'Tab focuses the remove node, and a chip made display-only shows '
          'no focus${wholeChip ? ', whole chip' : ', ×'}', (tester) async {
        await setupA11yTest(tester);
        final semantics = tester.ensureSemantics();
        final colors = CoreTheme.light().coreColors;
        late StateSetter rebuild;
        VoidCallback? onRemove = () {};
        await tester.pumpWidget(
          buildTestApp(
            StatefulBuilder(builder: (context, setState) {
              rebuild = setState;
              return CoreInputChip(
                label: 'Jan 05, 2026',
                onRemove: onRemove,
                removeOnChipTap: wholeChip,
              );
            }),
            theme: CoreTheme.light(),
          ),
        );
        BorderSide side() =>
            (tester.widget<Material>(find.byKey(CoreInputChip.fillKey)).shape!
                    as RoundedRectangleBorder)
                .side;

        final remove = find.byKey(CoreInputChip.removeButtonKey);

        try {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final node = tester.getSemantics(remove);
          expect(node.label, contains('Remove Jan 05, 2026'));
          expect(node.flagsCollection.isFocused, ui.Tristate.isTrue);
          expect(side(), BorderSide(color: colors.lineHighlight, width: 2));

          rebuild(() => onRemove = null);
          await tester.pump();
          expect(remove, findsNothing);
          expect(side(), BorderSide.none, reason: 'nothing has focus');
        } finally {
          semantics.dispose();
        }
      });
    }
  });
}
