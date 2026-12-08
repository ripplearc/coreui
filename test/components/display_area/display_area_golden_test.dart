import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

import 'display_area_test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  testWidgets('DisplayArea Component Visual Regression Test',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetDevicePixelRatio());
    await tester.binding.setSurfaceSize(const Size(412, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final widget = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CoreTheme.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: const Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text('Display Area'),
            SizedBox(height: CoreSpacing.space8),
            CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Area',
              chipsList: [
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.active,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(widget);
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_component.png'),
    );
  });

  testWidgets(
      'DisplayArea Component with all chip types Visual Regression Test',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetDevicePixelRatio());
    await tester.binding.setSurfaceSize(const Size(412, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final widget = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CoreTheme.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: const Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text('Display Area - two rows of chips'),
            SizedBox(height: CoreSpacing.space8),
            CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Length',
              isTyping: true,
              chipsList: [
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.active,
                ),
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.disabled,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(widget);
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_component_two_rows_chips.png'),
    );
  });

  testWidgets('DisplayArea Component empty state Visual Regression Test',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetDevicePixelRatio());
    await tester.binding.setSurfaceSize(const Size(412, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final widget = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CoreTheme.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text('Display Area - empty state'),
            const SizedBox(height: CoreSpacing.space8),
            CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              onClose: () {},
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(widget);
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_component_empty_state.png'),
    );
  });

  testWidgets(
      'DisplayArea Component with more than two rows of chips Visual Regression Test',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetDevicePixelRatio());
    await tester.binding.setSurfaceSize(const Size(412, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final widget = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CoreTheme.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text('Display Area - more than two rows'),
            const SizedBox(height: CoreSpacing.space8),
            CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              onClose: () {},
              label: 'Length',
              isTyping: true,
              value: '16ft 14in',
              dependentKeys: [
                CoreDependentKeyData(
                  label: 'O.C',
                  value: '16in',
                  kind: CoreDependentKeyKind.editable,
                  onPressed: () {},
                ),
              ],
              chipsList: const [
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.active,
                ),
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.disabled,
                ),
                CoreCalculatorChip(
                  label: "Width",
                  value: "10ft",
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: "Height",
                  value: "8ft",
                  type: CoreCalculatorChipType.active,
                ),
                CoreCalculatorChip(
                  label: "Weight",
                  value: "20lbs",
                  type: CoreCalculatorChipType.disabled,
                ),
                CoreCalculatorChip(
                  label: "Volume",
                  value: "100gal",
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: "Width",
                  value: "10ft",
                  type: CoreCalculatorChipType.editable,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(widget);
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
          'goldens/display_area_component_more_than_two_rows.png'),
    );
  });

  testWidgets(
      'DisplayArea Component with all chip types Visual Regression Test',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetDevicePixelRatio());
    await tester.binding.setSurfaceSize(const Size(412, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final widget = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CoreTheme.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: const Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text('Display Area - Error state'),
            SizedBox(height: CoreSpacing.space8),
            CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Length',
              hasError: true,
              errorMessage: 'Dimension Error',
              errorTitle: 'Error',
              chipsList: [
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.active,
                ),
                CoreCalculatorChip(
                  label: "Length",
                  value: "16ft 14in",
                  type: CoreCalculatorChipType.disabled,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(widget);
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_component_error_state.png'),
    );
  });

  Future<void> pumpDependentKeys(WidgetTester tester, ThemeData theme) async {
    final colors = theme.coreColors;

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    // physicalSize is in physical pixels; logical size = physicalSize / DPR.
    // 824x456 @ 2.0 => 412x228 logical: exactly the collapsed display area
    // (CoreSpacing.space57 tall), so the golden holds the area and nothing
    // else. Four pills outgrow the width on purpose: the row anchors the
    // trailing pill and scrolls the leading one off the start edge.
    tester.view.physicalSize = const Size(824, 456);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: colors.pageBackground,
          body: CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            label: 'Cost',
            value: '\$84.25',
            chipsList: const [
              CoreCalculatorChip(
                label: 'Length',
                value: '20ft',
                type: CoreCalculatorChipType.editable,
              ),
              CoreCalculatorChip(
                label: 'Height',
                value: '9ft',
                type: CoreCalculatorChipType.editable,
              ),
              CoreCalculatorChip(
                label: 'Sheets',
                value: '5.81',
                type: CoreCalculatorChipType.result,
              ),
            ],
            dependentKeys: [
              CoreDependentKeyData(
                label: 'Re-input 38.30° as',
                value: '38°30′',
                kind: CoreDependentKeyKind.offer,
                onPressed: () {},
              ),
              CoreDependentKeyData(
                label: 'Shown as',
                value: 'in/12in',
                kind: CoreDependentKeyKind.toggle,
                onPressed: () {},
              ),
              CoreDependentKeyData(
                label: 'Rate',
                value: '\$14.5/sheet',
                kind: CoreDependentKeyKind.editable,
                onPressed: () {},
              ),
              CoreDependentKeyData(
                label: 'Waste',
                value: '10%',
                kind: CoreDependentKeyKind.editable,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('DisplayArea dependent keys Golden Test - Light',
      (WidgetTester tester) async {
    await pumpDependentKeys(tester, CoreTheme.light());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_dependent_keys_light.png'),
    );
    debugDisableShadows = true;
  });

  testWidgets('DisplayArea dependent keys Golden Test - Dark',
      (WidgetTester tester) async {
    await pumpDependentKeys(tester, CoreTheme.dark());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_dependent_keys_dark.png'),
    );
    debugDisableShadows = true;
  });

  Future<void> pumpEmptyTapeTrailing(
      WidgetTester tester, ThemeData theme) async {
    final colors = theme.coreColors;
    final typography = theme.coreTypography;

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    // physicalSize is in physical pixels; logical size = physicalSize / DPR.
    // 824x456 @ 2.0 => 412x228 logical: exactly the collapsed display area
    // (CoreSpacing.space57 tall), so the golden holds the empty tape row with
    // the pill in its slot and nothing else.
    tester.view.physicalSize = const Size(824, 456);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: colors.pageBackground,
          body: CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            emptyTapeTrailing: CoreButton(
              size: CoreButtonSize.small,
              variant: CoreButtonVariant.secondary,
              fullWidth: false,
              shadows: CoreShadows.small,
              borderColor: colors.lineMid,
              borderWidth: CoreButton.hairlineBorderWidth,
              trailing: true,
              icon: CoreIconWidget(
                icon: CoreIcons.swapHorizontal,
                color: colors.iconDark,
                size: CoreIconSize.size16,
              ),
              semanticsLabel: 'System of units: Imperial',
              onPressed: () {},
              child: Text(
                'Imperial',
                style: typography.bodySmallSemiBold
                    .copyWith(color: colors.textDark),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('DisplayArea empty tape trailing slot Golden Test - Light',
      (WidgetTester tester) async {
    await pumpEmptyTapeTrailing(tester, CoreTheme.light());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_empty_tape_trailing_light.png'),
    );
    debugDisableShadows = true;
  });

  testWidgets('DisplayArea empty tape trailing slot Golden Test - Dark',
      (WidgetTester tester) async {
    await pumpEmptyTapeTrailing(tester, CoreTheme.dark());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_empty_tape_trailing_dark.png'),
    );
    debugDisableShadows = true;
  });

  Future<void> pumpLongLabel(WidgetTester tester, ThemeData theme) async {
    final colors = theme.coreColors;

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    // physicalSize is in physical pixels; logical size = physicalSize / DPR.
    // 780x600 @ 2.0 => 390x300 logical: a phone-wide collapsed display area
    // with its text at twice the size, where the label wraps and the chip's
    // name ends in an ellipsis. The area grows past CoreSpacing.space57 to
    // show the value, with the close icon centred on the chip, and the page
    // background shows under it.
    tester.view.physicalSize = const Size(780, 600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: colors.pageBackground,
          body: MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            maxScaleFactor: 2,
            child: const CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Pitch-rise per 12in run',
              isTyping: true,
              value: '6in/12in',
              chipsList: [
                CoreCalculatorChip(
                  label: 'Pitch-rise per 12in run',
                  value: '6in/12in',
                  type: CoreCalculatorChipType.active,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> pumpWorkedFirstBand(WidgetTester tester, ThemeData theme) async {
    final colors = theme.coreColors;

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    // 780x456 @ 2.0 => 390x228 logical: a phone-wide collapsed display area
    // with 2, +3 and ×4 on the tape and the band behind 2 and +3, the part
    // of the chain that is worked first (UX Design Doc rule 4.6).
    tester.view.physicalSize = const Size(780, 456);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: colors.pageBackground,
          body: const CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            label: 'Calc',
            value: '5',
            chipsList: [
              CoreCalculatorChip(
                value: '2',
                type: CoreCalculatorChipType.editable,
              ),
              CoreCalculatorChip(
                value: '+3',
                type: CoreCalculatorChipType.editable,
              ),
              CoreCalculatorChip(
                value: '×4',
                type: CoreCalculatorChipType.active,
              ),
            ],
            workedFirstBand: CoreWorkedFirstBand(
              start: 0,
              end: 1,
              semanticsLabel: 'Worked first, 2 plus 3, equals 5',
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('DisplayArea worked-first band Golden Test - Light',
      (WidgetTester tester) async {
    await pumpWorkedFirstBand(tester, CoreTheme.light());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_worked_first_band_light.png'),
    );
    debugDisableShadows = true;
  });

  testWidgets('DisplayArea worked-first band Golden Test - Dark',
      (WidgetTester tester) async {
    await pumpWorkedFirstBand(tester, CoreTheme.dark());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_worked_first_band_dark.png'),
    );
    debugDisableShadows = true;
  });

  Future<void> pumpSessionBand(WidgetTester tester, ThemeData theme) async {
    final colors = theme.coreColors;

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    // physicalSize is in physical pixels; logical size = physicalSize / DPR.
    // 780x708 @ 2.0 => 390x354 logical: a phone-wide display area in
    // expandedPrevious, as tall as the area is there, whose session card
    // draws its own band behind 2 and +3 on the card's backgroundBlueMid.
    tester.view.physicalSize = const Size(780, 708);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: colors.pageBackground,
          body: const CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            label: 'Calc',
            value: '7',
            chipsList: [
              CoreCalculatorChip(
                value: '7',
                type: CoreCalculatorChipType.active,
              ),
            ],
            previousSessions: [
              CoreHistorySessionData(
                dateLabel: 'Today',
                value: '20',
                chipsList: [
                  CoreCalculatorChip(
                    value: '2',
                    type: CoreCalculatorChipType.editable,
                  ),
                  CoreCalculatorChip(
                    value: '+3',
                    type: CoreCalculatorChipType.editable,
                  ),
                  CoreCalculatorChip(
                    value: '×4',
                    type: CoreCalculatorChipType.editable,
                  ),
                ],
                workedFirstBand: CoreWorkedFirstBand(
                  start: 0,
                  end: 1,
                  semanticsLabel: 'Worked first, 2 plus 3, equals 5',
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.fling(
      find.byType(CoreDisplayArea),
      const Offset(0, 300),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets(
      'DisplayArea worked-first band in a session card Golden Test - Light',
      (WidgetTester tester) async {
    await pumpSessionBand(tester, CoreTheme.light());

    await expectLater(
      find.byType(CoreDisplayArea),
      matchesGoldenFile(
        'goldens/display_area_worked_first_band_session_light.png',
      ),
    );
    debugDisableShadows = true;
  });

  testWidgets(
      'DisplayArea worked-first band in a session card Golden Test - Dark',
      (WidgetTester tester) async {
    await pumpSessionBand(tester, CoreTheme.dark());

    await expectLater(
      find.byType(CoreDisplayArea),
      matchesGoldenFile(
        'goldens/display_area_worked_first_band_session_dark.png',
      ),
    );
    debugDisableShadows = true;
  });

  testWidgets(
      'DisplayArea worked-first band on two runs at 320 dp Golden Test - Light',
      (WidgetTester tester) async {
    final colors = CoreTheme.light().coreColors;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    // 640x456 @ 2.0 => 320x228 logical: a small phone's collapsed display
    // area where the two chips under the band each take a run of their own,
    // so the band is drawn as one box per run.
    tester.view.physicalSize = const Size(640, 456);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: CoreTheme.light().copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: colors.pageBackground,
          body: const CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            value: '12in',
            chipsList: [
              CoreCalculatorChip(
                value: 'Pitch-rise per 12in run 6in/12in',
                type: CoreCalculatorChipType.editable,
              ),
              CoreCalculatorChip(
                value: '+ Pitch-rise per 12in run 6in/12in',
                type: CoreCalculatorChipType.editable,
              ),
            ],
            workedFirstBand: CoreWorkedFirstBand(
              start: 0,
              end: 1,
              semanticsLabel: 'Worked first, 12in',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
          'goldens/display_area_worked_first_band_two_runs_light.png'),
    );
    debugDisableShadows = true;
  });

  testWidgets('DisplayArea long label Golden Test - Light',
      (WidgetTester tester) async {
    await pumpLongLabel(tester, CoreTheme.light());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_long_label_light.png'),
    );
    debugDisableShadows = true;
  });

  testWidgets('DisplayArea long label Golden Test - Dark',
      (WidgetTester tester) async {
    await pumpLongLabel(tester, CoreTheme.dark());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_long_label_dark.png'),
    );
    debugDisableShadows = true;
  });
}
