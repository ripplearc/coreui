import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';
import 'unit_switch_test_helpers.dart';

void main() {
  Widget unitSwitch({
    List<CoreUnitOption> units = testVolumeUnits,
    int? selectedIndex = 1,
    ValueChanged<int>? onChanged,
    String semanticsLabel = testUnitGroupLabel,
  }) =>
      CoreUnitSwitch(
        semanticsLabel: semanticsLabel,
        units: units,
        selectedIndex: selectedIndex,
        onChanged: onChanged ?? (_) {},
      );

  group('CoreUnitSwitch accessibility', () {
    testWidgets('meets the tap target, label and contrast guidelines',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => unitSwitch(),
        find.byType(CoreUnitSwitch),
      );
    });

    testWidgets('meets them too when the units do not fit', (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => unitSwitch(units: testAreaUnits, selectedIndex: 0),
        find.byType(CoreUnitSwitch),
        checkTextContrast: false,
      );
    });

    testWidgets(
        'a radio group with a name holds one radio button per unit, in words',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester
          .pumpWidget(buildTestApp(unitSwitch(), theme: CoreTheme.light()));

      final group = tester.getSemantics(find.byType(CoreUnitSwitch));
      expect(group.label, testUnitGroupLabel);
      expect(group.role, ui.SemanticsRole.radioGroup);
      for (final (index, words, checked) in [
        (0, '80 cubic feet', ui.CheckedState.isFalse),
        (1, '2.96 cubic yards', ui.CheckedState.isTrue),
      ]) {
        final unit = tester.getSemantics(unitAt(index));
        expect(unit.label, words, reason: 'the drawn "ft³" is not read too');
        expect(unit.flagsCollection.isButton, isFalse);
        expect(unit.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
        expect(unit.flagsCollection.isChecked, checked);
        expect(unit.flagsCollection.isSelected, ui.Tristate.none);
      }
      handle.dispose();
    });

    testWidgets('with no words the drawn label is read, once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildTestApp(
        unitSwitch(
          semanticsLabel: '',
          units: const [
            CoreUnitOption(label: '80ft³', semanticsLabel: ''),
            CoreUnitOption(label: '2.96yd³', semanticsLabel: ''),
          ],
        ),
        theme: CoreTheme.light(),
      ));

      expect(tester.takeException(), isNull);
      expect(tester.getSemantics(find.byType(CoreUnitSwitch)).label, isEmpty);
      expect(tester.getSemantics(unitAt(0)).label, '80ft³');
      expect(tester.getSemantics(unitAt(1)).label, '2.96yd³');
      handle.dispose();
    });

    testWidgets('a screen reader tap picks the unit', (tester) async {
      final handle = tester.ensureSemantics();
      final reported = <int>[];
      await tester.pumpWidget(buildTestApp(
        unitSwitch(onChanged: reported.add),
        theme: CoreTheme.light(),
      ));

      tester.semantics.tap(find.semantics.byLabel('80 cubic feet'));
      expect(reported, [0]);
      handle.dispose();
    });

    testWidgets('a unit past the edge is still there for a screen reader',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildTestApp(
        SizedBox(
          width: 300,
          child: unitSwitch(units: testAreaUnits, selectedIndex: 0),
        ),
        theme: CoreTheme.light(),
      ));

      expect(find.semantics.byLabel('100,753,632 square inches'), findsOne);
      expect(
        find.semantics.byAction(SemanticsAction.scrollLeft),
        findsOne,
      );
      handle.dispose();
    });
  });
}
