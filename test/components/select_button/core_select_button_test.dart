import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  group('CoreSelectButton', () {
    testWidgets('renders all tabs correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreSelectButton(
              tabs: ['Tab 1', 'Tab 2', 'Tab 3'],
              selectedIndex: 0,
            ),
          ),
        ),
      );

      expect(find.text('Tab 1'), findsOneWidget);
      expect(find.text('Tab 2'), findsOneWidget);
      expect(find.text('Tab 3'), findsOneWidget);
    });
    testWidgets('does not call onChanged when already-selected tab is tapped',
        (tester) async {
      bool called = false;
      await tester.pumpWidget(MaterialApp(
        theme: CoreTheme.light(),
        home: Scaffold(
          body: CoreSelectButton(
            tabs: const ['Tab 1', 'Tab 2'],
            selectedIndex: 0,
            onChanged: (_) => called = true,
          ),
        ),
      ));

      await tester.tap(find.text('Tab 1'));
      await tester.pumpAndSettle();

      expect(called, isFalse);
    });

    testWidgets('does not crash when selectedIndex is out of bounds',
        (tester) async {
      expect(
        () => tester.pumpWidget(MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
              body: CoreSelectButton(
            tabs: ['A', 'B'],
            selectedIndex: 5,
          )),
        )),
        throwsAssertionError,
      );
    });
    testWidgets('highlights selected tab via semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreSelectButton(
              tabs: ['Tab 1', 'Tab 2', 'Tab 3'],
              selectedIndex: 1,
            ),
          ),
        ),
      );

      final tab1Semantics = tester.getSemantics(find.text('Tab 1'));
      final tab2Semantics = tester.getSemantics(find.text('Tab 2'));

      expect(tab1Semantics.flagsCollection.isSelected, ui.Tristate.isFalse);
      expect(tab2Semantics.flagsCollection.isSelected, ui.Tristate.isTrue);
    });

    testWidgets('calls onChanged when tab is tapped',
        (WidgetTester tester) async {
      int selectedIndex = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreSelectButton(
              tabs: const ['Tab 1', 'Tab 2', 'Tab 3'],
              selectedIndex: 0,
              onChanged: (index) {
                selectedIndex = index;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();

      expect(selectedIndex, equals(1));
    });

    testWidgets('handles single tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreSelectButton(
              tabs: ['Only Tab'],
              selectedIndex: 0,
            ),
          ),
        ),
      );

      expect(find.text('Only Tab'), findsOneWidget);
    });

    testWidgets('handles multiple tab selections', (WidgetTester tester) async {
      int selectedIndex = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return CoreSelectButton(
                  tabs: const ['Tab 1', 'Tab 2', 'Tab 3'],
                  selectedIndex: selectedIndex,
                  onChanged: (index) {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();
      expect(selectedIndex, equals(1));

      await tester.tap(find.text('Tab 3'));
      await tester.pumpAndSettle();
      expect(selectedIndex, equals(2));

      await tester.tap(find.text('Tab 1'));
      await tester.pumpAndSettle();
      expect(selectedIndex, equals(0));
    });

    testWidgets('outer container uses design tokens for decoration',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreSelectButton(
              tabs: ['Tab 1', 'Tab 2'],
              selectedIndex: 0,
            ),
          ),
        ),
      );

      final outerContainer = tester.widget<Container>(
        find.byKey(const Key('core_select_button_outer')),
      );

      expect(outerContainer.decoration, isA<BoxDecoration>());

      final decoration = outerContainer.decoration as BoxDecoration;

      expect(
        decoration.borderRadius,
        equals(BorderRadius.circular(CoreSpacing.space12)),
      );
    });

    testWidgets('track is 40 high with a 32 high segment',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Center(
              child: CoreSelectButton(
                tabs: ['Tab 1', 'Tab 2'],
                selectedIndex: 0,
              ),
            ),
          ),
        ),
      );

      final track = find.byKey(const Key('core_select_button_outer'));
      expect(tester.getSize(track).height, CoreSpacing.space10);

      Finder segment(int index) =>
          find.byKey(Key('core_select_button_segment_$index'));
      expect(tester.getSize(segment(0)).height, CoreSpacing.space8);
      expect(
        tester.getTopLeft(segment(1)).dx - tester.getTopRight(segment(0)).dx,
        CoreSpacing.space1,
      );
    });

    testWidgets('keeps a 32 high segment when the text line height changes',
        (WidgetTester tester) async {
      final theme = CoreTheme.light();
      final typography = theme.extension<AppTypographyExtension>()!;
      const tallLine = 22 / 14;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme.copyWith(
            extensions: [
              ...theme.extensions.values
                  .where((e) => e is! AppTypographyExtension),
              typography.copyWith(
                bodyMediumRegular:
                    typography.bodyMediumRegular.copyWith(height: tallLine),
                bodyMediumSemiBold:
                    typography.bodyMediumSemiBold.copyWith(height: tallLine),
              ),
            ],
          ),
          home: Scaffold(
            body: Center(
              child: CoreSelectButton(
                tabs: ['Tab 1', 'Tab 2'],
                selectedIndex: 0,
              ),
            ),
          ),
        ),
      );

      for (final index in [0, 1]) {
        final segment = find.byKey(Key('core_select_button_segment_$index'));
        expect(tester.getSize(segment).height, CoreSpacing.space8);
        expect(
          tester.getCenter(find.text('Tab ${index + 1}')).dy,
          tester.getCenter(segment).dy,
        );
      }
    });

    testWidgets('handles null onChanged callback', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreSelectButton(
              tabs: ['Tab 1', 'Tab 2'],
              selectedIndex: 0,
              onChanged: null,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();

      expect(find.byType(CoreSelectButton), findsOneWidget);

      final CoreSelectButton button =
          tester.widget(find.byType(CoreSelectButton));

      // Verifies the tap doesn't throw when onChanged is null.
      // selectedIndex stays 0 because this is a controlled widget with no setState.
      expect(button.selectedIndex, 0);
    });

    testWidgets('gives every segment a 48 dp tap target in the scroll view',
        (WidgetTester tester) async {
      final tabs = List.generate(6, (index) => 'Tab ${index + 1}');
      await tester.pumpWidget(
        buildTestApp(
          CoreSelectButton(tabs: tabs, selectedIndex: 0),
          theme: CoreTheme.light(),
        ),
      );

      for (var i = 0; i < tabs.length; i++) {
        final target = tester.getSize(
          find.byKey(CoreSelectButton.tapTargetKey(i)),
        );
        expect(target.height, greaterThanOrEqualTo(CoreSpacing.space12));
        expect(target.width, greaterThanOrEqualTo(CoreSpacing.space12));
      }
    });

    testWidgets('selects a segment from a tap just above the track',
        (WidgetTester tester) async {
      int? selected;
      await tester.pumpWidget(
        buildTestApp(
          CoreSelectButton(
            tabs: const ['Tab 1', 'Tab 2'],
            selectedIndex: 0,
            onChanged: (index) => selected = index,
          ),
          theme: CoreTheme.light(),
        ),
      );

      final track = tester.getRect(
        find.byKey(const Key('core_select_button_outer')),
      );
      final tab2 = tester.getCenter(find.text('Tab 2'));
      await tester.tapAt(Offset(tab2.dx, track.top - 2));

      expect(selected, 1);
    });

    testWidgets('fills a pressed segment with backgroundGrayMid',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          CoreSelectButton(tabs: const ['Tab 1', 'Tab 2'], selectedIndex: 0),
          theme: CoreTheme.light(),
        ),
      );

      final gesture = await tester.press(find.text('Tab 2'));
      await tester.pumpAndSettle();

      final segment = find.byKey(const Key('core_select_button_segment_1'));
      final decoration =
          tester.widget<AnimatedContainer>(segment).decoration as BoxDecoration;
      final colors = AppColorsExtension.of(tester.element(segment));
      expect(decoration.color, colors.backgroundGrayMid);
      await gesture.cancel();
    });

    testWidgets('draws the Tab focus as a border on the segment',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          CoreSelectButton(tabs: const ['Tab 1', 'Tab 2'], selectedIndex: 0),
          theme: CoreTheme.light(),
        ),
      );
      final segment = find.byKey(const Key('core_select_button_segment_1'));
      final restingSize = tester.getSize(segment);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final decoration =
          tester.widget<AnimatedContainer>(segment).decoration as BoxDecoration;
      final colors = AppColorsExtension.of(tester.element(segment));
      expect(
        decoration.border,
        Border.all(color: colors.outlineFocus, width: 2),
      );
      expect(tester.getSize(segment), restingSize);
    });

    testWidgets('renders all tabs when many tabs provided',
        (WidgetTester tester) async {
      final tabs = List.generate(10, (index) => 'Tab ${index + 1}');

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreSelectButton(
              tabs: tabs,
              selectedIndex: 0,
            ),
          ),
        ),
      );

      for (int i = 0; i < tabs.length; i++) {
        expect(find.text(tabs[i]), findsOneWidget);
      }

      expect(
        find.descendant(
          of: find.byType(CoreSelectButton),
          matching: find.byWidgetPredicate(
            (w) =>
                w is SingleChildScrollView &&
                w.scrollDirection == Axis.horizontal,
          ),
        ),
        findsOneWidget,
      );
    });
  });
  group('CoreSelectButton - accessibility', () {
    const tabs = ['Tab 1', 'Tab 2', 'Tab 3'];

    testWidgets('exposes semantic label for selected and unselected tabs',
        (tester) async {
      await setupA11yTest(tester);

      await tester.pumpWidget(
        buildTestApp(
          CoreSelectButton(
            tabs: tabs,
            selectedIndex: 0,
          ),
          theme: CoreTheme.light(),
        ),
      );
      // The label is surfaced implicitly from the Text child since
      // CoreSelectButton's Semantics node does not set label explicitly.
      final selectedSemantics = tester.getSemantics(find.text('Tab 1'));
      expect(selectedSemantics.label, contains('Tab 1'));
      expect(selectedSemantics.flagsCollection.isSelected, ui.Tristate.isTrue);

      final unselectedSemantics = tester.getSemantics(find.text('Tab 2'));
      expect(unselectedSemantics.label, contains('Tab 2'));
      expect(
          unselectedSemantics.flagsCollection.isSelected, ui.Tristate.isFalse);
      expect(unselectedSemantics.flagsCollection.isButton, isTrue);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreSelectButton(
          tabs: tabs,
          selectedIndex: 0,
        ),
        find.text('Tab 2'),
      );
    });
  });

  group('CoreSelectButton - full width', () {
    const levels = ['Detailed', 'Summary', 'Quantities'];
    final theme = CoreTheme.light().copyWith(
      textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
    );

    Widget fullWidthApp({
      List<String> tabs = levels,
      ValueChanged<int>? onChanged,
      double width = 380,
      double textScale = 1,
      bool fullWidth = true,
      TextDirection textDirection = TextDirection.ltr,
      int selectedIndex = 0,
    }) {
      return buildTestApp(
        Directionality(
          textDirection: textDirection,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: SizedBox(
                width: width,
                child: CoreSelectButton(
                  tabs: tabs,
                  selectedIndex: selectedIndex,
                  onChanged: onChanged,
                  fullWidth: fullWidth,
                ),
              ),
            ),
          ),
        ),
        theme: theme,
      );
    }

    Finder target(int index) =>
        find.byKey(CoreSelectButton.tapTargetKey(index));

    Finder pill(int index) => find.descendant(
          of: target(index),
          matching: find.byType(AnimatedContainer),
        );

    double pillWidth(WidgetTester tester, int index) =>
        tester.getSize(pill(index)).width;

    testWidgets('draws equal segments across the width it is given',
        (tester) async {
      await tester.pumpWidget(fullWidthApp());

      final control = tester.getRect(find.byType(CoreSelectButton));
      expect(control.width, 380);
      const share = (380 - 4 * CoreSpacing.space1) / 3;
      for (final (index, tab) in levels.indexed) {
        final segment = tester.getRect(pill(index));
        expect(segment.width, moreOrLessEquals(share));
        expect(segment.height, CoreSpacing.space8);
        expect(
          segment.left,
          moreOrLessEquals(
            control.left +
                CoreSpacing.space1 +
                index * (share + CoreSpacing.space1),
          ),
        );
        expect(
          tester.getCenter(find.text(tab)).dx,
          moreOrLessEquals(segment.center.dx),
        );
      }
    });

    testWidgets('gives two tabs half of the width each', (tester) async {
      await tester.pumpWidget(
        fullWidthApp(tabs: const ['Overall', 'Per category']),
      );

      expect(pillWidth(tester, 0), moreOrLessEquals(184));
      expect(pillWidth(tester, 1), moreOrLessEquals(184));
    });

    testWidgets('gives one tab the whole width', (tester) async {
      await tester.pumpWidget(fullWidthApp(tabs: const ['Overall']));

      expect(pillWidth(tester, 0), moreOrLessEquals(372));
    });

    testWidgets('builds with no tabs', (tester) async {
      await tester.pumpWidget(fullWidthApp(tabs: const []));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CoreSelectButton)).width, 380);
    });

    testWidgets(
        'keeps equal segments and scrolls when a label does not fit its share',
        (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(
        fullWidthApp(width: 288, textScale: 2, onChanged: picked.add),
      );

      final widest = tester.getSize(find.text('Quantities')).width +
          2 * CoreSpacing.space2;
      expect(widest, greaterThan((288 - 4 * CoreSpacing.space1) / 3));
      for (final (index, tab) in levels.indexed) {
        expect(pillWidth(tester, index), moreOrLessEquals(widest));
        expect(tester.getSize(find.text(tab)).height, 40);
      }

      await tester.ensureVisible(find.text('Quantities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quantities'));
      expect(picked, [2]);
    });

    testWidgets('takes the width of the longest label when width is unbounded',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          Row(
            children: [
              CoreSelectButton(
                tabs: levels,
                selectedIndex: 0,
                fullWidth: true,
              ),
            ],
          ),
          theme: theme,
        ),
      );

      expect(tester.takeException(), isNull);
      final widest = tester.getSize(find.text('Quantities')).width +
          2 * CoreSpacing.space2;
      for (var index = 0; index < levels.length; index++) {
        expect(pillWidth(tester, index), moreOrLessEquals(widest));
      }
    });

    testWidgets('keeps every tap target at least 48 x 48', (tester) async {
      final tabs = List.generate(10, (index) => '$index');
      await tester.pumpWidget(fullWidthApp(tabs: tabs, width: 320));

      for (var index = 0; index < tabs.length; index++) {
        final size = tester.getSize(target(index));
        expect(size.width, greaterThanOrEqualTo(CoreSpacing.space12));
        expect(size.height, greaterThanOrEqualTo(CoreSpacing.space12));
      }
    });

    testWidgets('picks a segment from a tap just inside its edges only',
        (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(fullWidthApp(onChanged: picked.add));
      final segment = tester.getRect(target(1));

      await tester.tapAt(segment.centerLeft + const Offset(2, 0));
      await tester.tapAt(segment.centerRight - const Offset(2, 0));
      await tester.tapAt(segment.topCenter + const Offset(0, 2));
      await tester.tapAt(segment.bottomCenter - const Offset(0, 2));
      expect(picked, [1, 1, 1, 1]);

      picked.clear();
      await tester.tapAt(segment.centerLeft - const Offset(2, 0));
      await tester.tapAt(segment.centerRight + const Offset(2, 0));
      expect(picked, isEmpty);
    });

    testWidgets('is as wide as its labels unless fullWidth is set',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          SizedBox(
            width: 380,
            child: CoreSelectButton(tabs: levels, selectedIndex: 0),
          ),
          theme: theme,
        ),
      );
      final hugging = pillWidth(tester, 0);
      expect(
        hugging,
        moreOrLessEquals(
          tester.getSize(find.text('Detailed')).width + 2 * CoreSpacing.space4,
        ),
      );

      await tester.pumpWidget(fullWidthApp());
      await tester.pumpAndSettle();
      expect(pillWidth(tester, 0), greaterThan(hugging));

      await tester.pumpWidget(fullWidthApp(fullWidth: false));
      await tester.pumpAndSettle();
      expect(pillWidth(tester, 0), hugging);
      expect(tester.takeException(), isNull);
    });

    Rect visibleRow(WidgetTester tester) =>
        tester.getRect(find.byType(CoreSelectButton)).deflate(
              CoreSpacing.space1,
            );

    void expectWhollyVisible(WidgetTester tester, int index) {
      final row = visibleRow(tester);
      final segment = tester.getRect(pill(index));
      expect(segment.left, greaterThanOrEqualTo(row.left - 0.01));
      expect(segment.right, lessThanOrEqualTo(row.right + 0.01));
    }

    testWidgets('shows the chosen tab when the row scrolls, in both directions',
        (tester) async {
      for (final textDirection in TextDirection.values) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          fullWidthApp(
            width: 288,
            textScale: 2,
            selectedIndex: 2,
            textDirection: textDirection,
          ),
        );
        await tester.pumpAndSettle();

        expectWhollyVisible(tester, 2);
      }
    });

    testWidgets('scrolls to a new choice and back', (tester) async {
      for (final selectedIndex in [0, 2, 0]) {
        await tester.pumpWidget(
          fullWidthApp(
            width: 288,
            textScale: 2,
            selectedIndex: selectedIndex,
          ),
        );
        await tester.pumpAndSettle();

        expectWhollyVisible(tester, selectedIndex);
      }
    });

    for (final (name, before, after) in [
      (
        'the room narrows',
        fullWidthApp(width: 600, selectedIndex: 2),
        fullWidthApp(width: 200, selectedIndex: 2),
      ),
      (
        'the text grows',
        fullWidthApp(width: 288, selectedIndex: 2),
        fullWidthApp(width: 288, selectedIndex: 2, textScale: 2),
      ),
      (
        'the labels change',
        fullWidthApp(tabs: ['A', 'B', 'C'], width: 200, selectedIndex: 2),
        fullWidthApp(width: 200, selectedIndex: 2),
      ),
      (
        'the direction changes',
        fullWidthApp(width: 288, selectedIndex: 2, textScale: 2),
        fullWidthApp(
          width: 288,
          selectedIndex: 2,
          textScale: 2,
          textDirection: TextDirection.rtl,
        ),
      ),
    ]) {
      testWidgets('shows the chosen tab again when $name', (tester) async {
        await tester.pumpWidget(before);
        await tester.pumpAndSettle();

        await tester.pumpWidget(after);
        await tester.pumpAndSettle();

        expectWhollyVisible(tester, 2);
      });
    }

    testWidgets(
        'leaves a scrolled row alone when nothing that moves it changes',
        (tester) async {
      Widget app() => fullWidthApp(width: 200, selectedIndex: 2);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final row =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      row.jumpTo(0);
      await tester.pump();

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(row.pixels, 0);
    });

    testWidgets('does not scroll to the chosen tab without fullWidth',
        (tester) async {
      await tester.pumpWidget(
        fullWidthApp(
          width: 288,
          textScale: 2,
          selectedIndex: 2,
          fullWidth: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getRect(pill(0)).left,
        moreOrLessEquals(visibleRow(tester).left),
      );
    });

    testWidgets('shows the chosen tab without scrolling the page',
        (tester) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(
        buildTestApp(
          SingleChildScrollView(
            controller: page,
            child: Column(
              children: [
                const SizedBox(height: 1000),
                CoreSelectButton(
                  tabs: List.generate(10, (index) => 'Level $index'),
                  selectedIndex: 9,
                  fullWidth: true,
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();

      expect(page.offset, 0);
      expect(
        tester.getRect(pill(9)).right,
        lessThanOrEqualTo(
          tester.getRect(find.byType(CoreSelectButton)).right,
        ),
      );
    });

    testWidgets('keeps the pill inside the track at very large text',
        (tester) async {
      await tester.pumpWidget(fullWidthApp(textScale: 3));
      await tester.pumpAndSettle();

      final track = tester.getRect(
        find.byKey(const Key('core_select_button_outer')),
      );
      final segment = tester.getRect(pill(0));
      expect(segment.height, greaterThan(CoreSpacing.space10));
      expect(segment.top, greaterThanOrEqualTo(track.top));
      expect(segment.bottom, lessThanOrEqualTo(track.bottom));
    });

    testWidgets('keeps the segment size when it has Tab focus', (tester) async {
      await tester.pumpWidget(fullWidthApp());
      final resting = tester.getRect(pill(1));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final decoration =
          tester.widget<AnimatedContainer>(pill(1)).decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
      expect(tester.getRect(pill(1)), resting);
    });

    testWidgets('starts from the right in right-to-left, scrolling or not',
        (tester) async {
      for (final textScale in [1.0, 2.0]) {
        await tester.pumpWidget(
          fullWidthApp(
            width: 288,
            textScale: textScale,
            textDirection: TextDirection.rtl,
          ),
        );
        await tester.pumpAndSettle();

        final control = tester.getRect(find.byType(CoreSelectButton));
        expect(
          tester.getRect(target(0)).right,
          moreOrLessEquals(control.right - CoreSpacing.space1),
        );
      }
    });
  });

  group('CoreSelectButton - parents and text size', () {
    const levels = ['Detailed', 'Summary', 'Quantities'];
    const boundary = Key('select_button_boundary');
    final theme = CoreTheme.light().copyWith(
      textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
    );
    // A colour that is neither the track's nor the chosen tab's.
    final boxColor = theme.coreColors.outlineFocus;

    Future<Uint8List> pixels(WidgetTester tester, Widget box) async {
      await tester.pumpWidget(
        buildTestApp(
          RepaintBoundary(key: boundary, child: box),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      final render =
          tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
      final data = await tester.runAsync(() async {
        final image = await render.toImage();
        final bytes =
            await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return bytes;
      });
      return switch (data) {
        final ByteData bytes => bytes.buffer.asUint8List(),
        null => throw StateError('No pixels'),
      };
    }

    for (final fullWidth in [false, true]) {
      Widget selectButton() => CoreSelectButton(
            tabs: levels,
            selectedIndex: 0,
            fullWidth: fullWidth,
          );

      testWidgets('looks the same in a coloured box, fullWidth: $fullWidth',
          (tester) async {
        final onMaterial = await pixels(
          tester,
          Material(color: boxColor, child: selectButton()),
        );
        final inBox = await pixels(
          tester,
          Container(color: boxColor, child: selectButton()),
        );

        expect(listEquals(inBox, onMaterial), isTrue);
      });

      testWidgets('needs no Material above it, fullWidth: $fullWidth',
          (tester) async {
        await tester.pumpWidget(
          MaterialApp(theme: theme, home: Center(child: selectButton())),
        );

        expect(tester.takeException(), isNull);
        for (final tab in levels) {
          final style =
              DefaultTextStyle.of(tester.element(find.text(tab))).style;
          expect(style.decorationStyle, isNot(TextDecorationStyle.double));
        }
      });

      testWidgets(
          'keeps each label whole inside its pill at large text, '
          'fullWidth: $fullWidth', (tester) async {
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        for (final textScale in [1.5, 2.0]) {
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          await tester.pumpWidget(
            buildTestApp(
              SizedBox(width: 288, child: selectButton()),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();

          for (final (index, tab) in levels.indexed) {
            final pill = tester.getRect(
              find.descendant(
                of: find.byKey(CoreSelectButton.tapTargetKey(index)),
                matching: find.byType(AnimatedContainer),
              ),
            );
            expect(pill.expandToInclude(tester.getRect(find.text(tab))), pill);
            // A squeezed label still fits in the pill, so check that its box is
            // as big as the text needs.
            final label = tester.renderObject<RenderBox>(find.text(tab));
            expect(
              label.size.width,
              greaterThanOrEqualTo(
                label.getMaxIntrinsicWidth(double.infinity),
              ),
            );
            expect(
              label.size.height,
              greaterThanOrEqualTo(
                label.getMaxIntrinsicHeight(label.size.width),
              ),
            );
          }
        }
      });
    }
  });
}
