import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';
import '../unit_switch/unit_switch_test_helpers.dart';
import 'display_area_test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  const slotKey = Key('slot');
  const valueKey = Key('display_area_value');
  const chip = CoreCalculatorChip(
    label: 'Length',
    value: '16ft 14in',
    type: CoreCalculatorChipType.editable,
  );

  Widget unitSwitch({
    List<CoreUnitOption> units = testVolumeUnits,
    int selectedIndex = 1,
    ValueChanged<int>? onChanged,
  }) =>
      CoreUnitSwitch(
        key: slotKey,
        units: units,
        selectedIndex: selectedIndex,
        onChanged: onChanged ?? (_) {},
        semanticsLabel: testUnitGroupLabel,
      );

  CoreDisplayArea area({
    String? label = 'Volume',
    bool isTyping = false,
    String value = '2.96yd³',
    Widget? labelTrailing,
    int chips = 1,
    List<CoreDependentKeyData> dependentKeys = const [],
    ValueChanged<DisplayAreaStage>? onStageChanged,
  }) =>
      CoreDisplayArea(
        closeSemanticLabel: testCloseSemanticLabel,
        historyPlaceholder: testHistoryPlaceholder,
        chipsList: List.filled(chips, chip),
        previousSessions: const [
          CoreHistorySessionData(
            dateLabel: 'Yesterday',
            chipsList: [chip],
            value: '16ft 14in',
          ),
        ],
        label: label,
        isTyping: isTyping,
        value: value,
        labelTrailing: labelTrailing,
        dependentKeys: dependentKeys,
        onStageChanged: onStageChanged,
      );

  Future<void> pumpArea(
    WidgetTester tester,
    Widget area, {
    double width = 412,
    double height = 900,
    double textScale = 1,
    ThemeData? theme,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
    final baseTheme = theme ?? CoreTheme.light();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: baseTheme.copyWith(
          textTheme: ThemeData(brightness: baseTheme.brightness)
              .textTheme
              .apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: Align(alignment: Alignment.topCenter, child: area),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('CoreDisplayArea.labelTrailing', () {
    testWidgets('sits at the right end of the title row, above the value',
        (tester) async {
      await pumpArea(tester, area(labelTrailing: unitSwitch()));

      final title = tester.getRect(find.text('Volume'));
      final slot = tester.getRect(find.byKey(slotKey));
      expect(title.left, 16);
      expect(slot.right, 412 - 16);
      expect(slot.height, 48);
      expect(slot.center.dy, moreOrLessEquals(title.center.dy));
      expect(slot.bottom,
          lessThanOrEqualTo(tester.getRect(find.byKey(valueKey)).top));
    });

    testWidgets('units that do not fit start 16 after the title and scroll',
        (tester) async {
      await pumpArea(
        tester,
        area(
          label: 'Calc',
          labelTrailing: unitSwitch(units: testAreaUnits, selectedIndex: 3),
        ),
        width: 360,
      );

      final slot = tester.getRect(find.byKey(slotKey));
      expect(tester.takeException(), isNull);
      expect(
        slot.left - tester.getRect(find.text('Calc')).right,
        moreOrLessEquals(16, epsilon: 0.01),
      );
      expect(slot.right, 360 - 16);
      final checked = tester.getRect(unitAt(3));
      expect(checked.left, greaterThan(slot.left));
      expect(checked.right, lessThan(slot.right));
    });

    testWidgets('without it the title row is as before', (tester) async {
      await pumpArea(tester, area());
      final title = tester.getRect(find.text('Volume'));
      final value = tester.getRect(find.byKey(valueKey));
      expect(value.top, title.bottom);

      await pumpArea(tester, area(labelTrailing: unitSwitch()));
      expect(tester.getRect(find.byKey(valueKey)).top,
          value.top + 48 - title.height);
    });

    testWidgets('a widget lower than 48 still gets a 48 high title row',
        (tester) async {
      await pumpArea(tester, area());
      final titleTop = tester.getRect(find.text('Volume')).top;

      await pumpArea(
        tester,
        area(labelTrailing: const SizedBox.square(key: slotKey, dimension: 20)),
      );

      expect(tester.getRect(find.byKey(valueKey)).top, titleTop + 48);
      expect(tester.getRect(find.byKey(slotKey)).center.dy, titleTop + 24);
    });

    for (final textScale in [1.0, 2.0]) {
      testWidgets(
          'an empty box keeps the value in its place when the units go and '
          'come back, at text scale $textScale', (tester) async {
        Future<Rect> valueRect(String label, Widget labelTrailing) async {
          await pumpArea(
            tester,
            area(label: label, value: '444', labelTrailing: labelTrailing),
            textScale: textScale,
          );
          await tester.pumpAndSettle();
          return tester.getRect(find.byKey(valueKey));
        }

        final withUnits = await valueRect('Volume', unitSwitch());
        final withEmptyBox = await valueRect('Cost', const SizedBox.shrink());
        final withUnitsAgain = await valueRect('Volume', unitSwitch());

        expect(withEmptyBox, withUnits);
        expect(withUnitsAgain, withUnits);
      });
    }

    testWidgets('a title too long for the row wraps and leaves 48 for it',
        (tester) async {
      const longLabel = 'Pitch-rise per 12in run of the whole roof and more';
      await pumpArea(
        tester,
        area(
          label: longLabel,
          labelTrailing: unitSwitch(units: testAreaUnits, selectedIndex: 0),
        ),
        width: 320,
      );

      expect(tester.takeException(), isNull);
      final title = tester.getRect(find.text(longLabel));
      final slot = tester.getRect(find.byKey(slotKey));
      expect(title.height, 52);
      expect(title.right, lessThanOrEqualTo(slot.left - 16));
      expect(slot.width, greaterThanOrEqualTo(48));
      expect(slot.right, 320 - 16);
    });

    testWidgets('shows with no title, and beside the typing dots',
        (tester) async {
      await pumpArea(tester, area(label: null, labelTrailing: unitSwitch()));
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(slotKey)).right, 412 - 16);

      await pumpArea(tester, area(isTyping: true, labelTrailing: unitSwitch()));
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byType(CoreWritingDots)).right,
          lessThan(tester.getRect(find.byKey(slotKey)).left));
    });

    testWidgets('two chip rows, the value and a pill still show whole',
        (tester) async {
      final pill = CoreDependentKeyData(
        label: 'Density',
        value: '4,050lbs/yd³',
        kind: CoreDependentKeyKind.editable,
        onPressed: () {},
      );
      await pumpArea(
        tester,
        area(
          chips: 4,
          dependentKeys: [pill],
          labelTrailing: unitSwitch(),
        ),
      );

      final areaRect = tester.getRect(find.byType(CoreDisplayArea));
      final pillRect =
          tester.getRect(find.byKey(CoreDisplayArea.dependentKeyTestKey(0)));
      expect(areaRect.height, 240);
      expect(pillRect.bottom, lessThanOrEqualTo(areaRect.bottom));

      await pumpArea(tester, area(chips: 4, dependentKeys: [pill]));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(CoreDisplayArea)).height, 228);
    });

    testWidgets('without it an area with more than fits still stops at 228',
        (tester) async {
      await pumpArea(
        tester,
        area(
          label: 'Pitch-rise per 12in run of the whole roof and more',
          chips: 6,
          dependentKeys: [
            CoreDependentKeyData(
              label: 'Density',
              value: '4,050lbs/yd³',
              kind: CoreDependentKeyKind.editable,
              onPressed: () {},
            ),
          ],
        ),
        width: 320,
      );
      expect(tester.getSize(find.byType(CoreDisplayArea)).height, 228);
    });

    testWidgets('with one chip row the area stays 228 high', (tester) async {
      await pumpArea(tester, area(labelTrailing: unitSwitch()));

      expect(tester.getSize(find.byType(CoreDisplayArea)).height, 228);
    });

    testWidgets('at twice the text size the value still shows whole',
        (tester) async {
      await pumpArea(
        tester,
        area(
          label: 'Calc',
          labelTrailing: unitSwitch(units: testAreaUnits, selectedIndex: 0),
        ),
        width: 360,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(valueKey)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(CoreDisplayArea)).bottom),
      );
    });

    testWidgets('a tap on a unit reaches the app', (tester) async {
      final reported = <int>[];
      await pumpArea(
          tester, area(labelTrailing: unitSwitch(onChanged: reported.add)));

      await tester.tap(find.text('80ft³'));
      expect(reported, [0]);
    });

    testWidgets('the check slides and scrolls to a unit the app picks',
        (tester) async {
      Widget withChecked(int index) => area(
            label: 'Calc',
            labelTrailing: unitSwitch(
              units: testAreaUnits,
              selectedIndex: index,
            ),
          );
      await pumpArea(tester, withChecked(0), width: 360);
      await pumpArea(tester, withChecked(3), width: 360);
      expect(tester.takeException(), isNull);
      expect(find.byKey(CoreUnitSwitch.slidingShapeKey), findsOneWidget);

      await tester.pumpAndSettle();
      expect(checkAt(3), findsOneWidget);
      expect(tester.getRect(unitAt(3)).right, 360 - 16 - 4);
    });

    testWidgets(
        'on the units a sideways swipe scrolls them and a swipe down still '
        'opens the history, where the units stay', (tester) async {
      final stages = <DisplayAreaStage>[];
      await pumpArea(
        tester,
        area(
          labelTrailing: unitSwitch(units: testAreaUnits, selectedIndex: 0),
          onStageChanged: stages.add,
        ),
      );
      final firstUnit = tester.getRect(unitAt(0));

      await tester.fling(find.byKey(slotKey), const Offset(-150, 0), 1000);
      await tester.pumpAndSettle();
      expect(tester.getRect(unitAt(0)).left, lessThan(firstUnit.left));
      expect(stages, isEmpty);

      for (final stage in [
        DisplayAreaStage.expandedPrevious,
        DisplayAreaStage.fullScreen,
      ]) {
        await tester.fling(find.byKey(slotKey), const Offset(0, 150), 1000);
        await tester.pumpAndSettle();
        expect(stages.last, stage);
        expect(find.byKey(slotKey), findsOneWidget);
      }
    });

    testWidgets('the units meet the label and contrast guidelines on the panel',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => area(labelTrailing: unitSwitch()),
        find.byType(CoreDisplayArea),
        checkTapTargetSize: false,
      );
    });
  });

  Future<void> expectGolden(
    WidgetTester tester,
    ThemeData theme,
    String golden,
  ) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    await pumpArea(
      tester,
      Column(
        children: [
          area(labelTrailing: unitSwitch()),
          const SizedBox(height: CoreSpacing.space4),
          area(
            label: 'Calc',
            value: '3.168acre',
            labelTrailing: unitSwitch(units: testAreaUnits, selectedIndex: 3),
          ),
        ],
      ),
      width: 390,
      theme: theme,
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
    debugDisableShadows = true;
  }

  testWidgets('DisplayArea units beside the title Golden Test - Light',
      (tester) async {
    await expectGolden(tester, CoreTheme.light(),
        'goldens/display_area_label_trailing_light.png');
  });

  testWidgets('DisplayArea units beside the title Golden Test - Dark',
      (tester) async {
    await expectGolden(tester, CoreTheme.dark(),
        'goldens/display_area_label_trailing_dark.png');
  });

  Future<void> expectSameValuePlaceGolden(
    WidgetTester tester,
    ThemeData theme,
    String golden,
  ) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    await pumpArea(
      tester,
      Row(
        children: [
          Expanded(child: area(labelTrailing: unitSwitch())),
          const SizedBox(width: CoreSpacing.space4),
          Expanded(
            child: area(
              label: 'Cost',
              value: r'$444.00',
              labelTrailing: const SizedBox.shrink(),
            ),
          ),
        ],
      ),
      width: 736,
      height: 228,
      theme: theme,
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
    debugDisableShadows = true;
  }

  testWidgets('DisplayArea value with and without units Golden Test - Light',
      (tester) async {
    await expectSameValuePlaceGolden(tester, CoreTheme.light(),
        'goldens/display_area_label_trailing_no_units_light.png');
  });

  testWidgets('DisplayArea value with and without units Golden Test - Dark',
      (tester) async {
    await expectSameValuePlaceGolden(tester, CoreTheme.dark(),
        'goldens/display_area_label_trailing_no_units_dark.png');
  });
}
