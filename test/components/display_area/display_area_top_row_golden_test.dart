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

  const tape = [
    CoreCalculatorChip(
      label: 'Length',
      value: '18ft',
      type: CoreCalculatorChipType.editable,
    ),
    CoreCalculatorChip(
      label: 'Width',
      value: '10ft',
      type: CoreCalculatorChipType.active,
    ),
  ];
  const sessions = [
    CoreHistorySessionData(
      dateLabel: 'Yesterday',
      value: '60ft²',
      chipsList: tape,
    ),
    CoreHistorySessionData(
      dateLabel: 'Today',
      value: '180ft²',
      chipsList: tape,
    ),
  ];

  Future<void> pumpDisplay(
    WidgetTester tester, {
    required ThemeData theme,
    required DisplayAreaStage stage,
    required List<CoreCalculatorChip> chips,
    required List<CoreHistorySessionData> previousSessions,
    double width = 390,
    double textScale = 1,
    bool hasValue = true,
  }) async {
    tester.view.physicalSize = Size(width * 2, 1200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    final bodyStyle = theme.coreTypography.bodyMediumRegular
        .copyWith(color: theme.coreColors.textDark);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          backgroundColor: theme.coreColors.pageBackground,
          body: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: chips,
              label: chips.isEmpty ? null : 'Width',
              value: !hasValue
                  ? null
                  : chips.isEmpty
                      ? '0'
                      : '10ft',
              previousSessions: previousSessions,
              stage: stage,
              historyTitle: 'History',
              historyEmptyState: Text(
                'No calculations yet',
                style: bodyStyle,
              ),
              emptyTapeTrailing: CoreButton(
                size: CoreButtonSize.small,
                variant: CoreButtonVariant.secondary,
                fullWidth: false,
                onPressed: () {},
                semanticsLabel: 'Imperial',
                child: Text(
                  'Imperial',
                  style: bodyStyle,
                ),
              ),
              topRowTrailing: CoreStandardIconButton(
                icon: CoreIcons.history,
                semanticLabel: 'History',
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final theme in [CoreTheme.light(), CoreTheme.dark()]) {
    final brightness = theme.brightness.name;
    for (final (name, stage, chips, previousSessions) in [
      ('empty', DisplayAreaStage.collapsed, <CoreCalculatorChip>[], sessions),
      ('typed', DisplayAreaStage.collapsed, tape, sessions),
      ('peek', DisplayAreaStage.expandedPrevious, tape, sessions),
      ('list', DisplayAreaStage.fullScreen, tape, sessions),
      (
        'empty_list',
        DisplayAreaStage.fullScreen,
        tape,
        <CoreHistorySessionData>[],
      ),
    ]) {
      testWidgets('CoreDisplayArea top row Golden Test - $name $brightness',
          (WidgetTester tester) async {
        await pumpDisplay(
          tester,
          theme: theme,
          stage: stage,
          chips: chips,
          previousSessions: previousSessions,
        );

        await expectLater(
          find.byType(CoreDisplayArea),
          matchesGoldenFile(
            'goldens/core_display_area_top_row_${name}_$brightness.png',
          ),
        );
      });
    }

    testWidgets(
        'CoreDisplayArea top row Golden Test - empty display on a 320 dp '
        'phone at 200% text $brightness', (WidgetTester tester) async {
      await pumpDisplay(
        tester,
        theme: theme,
        stage: DisplayAreaStage.collapsed,
        chips: const [],
        previousSessions: sessions,
        width: 320,
        textScale: 2,
        hasValue: false,
      );

      await expectLater(
        find.byType(CoreDisplayArea),
        matchesGoldenFile(
          'goldens/core_display_area_top_row_large_text_$brightness.png',
        ),
      );
    });
  }
}
