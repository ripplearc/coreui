import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import 'unit_switch_test_helpers.dart';

void main() {
  const double rowWidth = 300;

  Widget host({
    List<CoreUnitOption> units = testVolumeUnits,
    int? selectedIndex = 0,
    ValueChanged<int>? onChanged,
    double width = rowWidth,
    ThemeData? theme,
    TextDirection textDirection = TextDirection.ltr,
    bool disableAnimations = false,
    double textScale = 1,
  }) {
    return MaterialApp(
      theme: theme ?? CoreTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Directionality(
          textDirection: textDirection,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: CoreUnitSwitch(
                  units: units,
                  selectedIndex: selectedIndex,
                  onChanged: onChanged ?? (_) {},
                  semanticsLabel: testUnitGroupLabel,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ScrollPosition positionOf(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position;

  Rect trackRect(WidgetTester tester) =>
      tester.getRect(find.byKey(CoreUnitSwitch.trackKey));

  void expectWhole(WidgetTester tester, int index) {
    final unit = tester.getRect(unitAt(index));
    final track = trackRect(tester);
    expect(unit.left,
        greaterThanOrEqualTo(track.left + CoreSpacing.space1 - 0.01));
    expect(
        unit.right, lessThanOrEqualTo(track.right - CoreSpacing.space1 + 0.01));
  }

  BoxDecoration faceOf(WidgetTester tester, int index) {
    final face = tester.widget<Container>(
      find.byKey(CoreUnitSwitch.faceKey(index)),
    );
    return face.decoration as BoxDecoration;
  }

  bool showsRing(WidgetTester tester, int index) {
    final face = tester.widget<Container>(
      find.byKey(CoreUnitSwitch.faceKey(index)),
    );
    return face.foregroundDecoration != null;
  }

  Matcher hasColor(Color color) =>
      isA<TextStyle>().having((style) => style.color, 'color', color);

  group('CoreUnitSwitch look', () {
    testWidgets('the checked unit alone shows the check and the teal value',
        (tester) async {
      await tester.pumpWidget(host(selectedIndex: 1));

      expect(checkAt(0), findsNothing);
      expect(checkAt(1), findsOneWidget);
      final colors = CoreTheme.light().coreColors;
      final check = tester.widget<CoreIconWidget>(checkAt(1));
      expect(check.icon, CoreIcons.check12);
      expect(check.size, 12);
      expect(check.color, colors.iconDark);
      expect(tester.widget<Text>(find.text('80ft³')).style,
          hasColor(colors.textHeadline));
      expect(tester.widget<Text>(find.text('2.96yd³')).style,
          hasColor(colors.textLink));
    });

    testWidgets('the track is 44 high and each unit 36 high, 4 inside it',
        (tester) async {
      await tester.pumpWidget(host());

      final track = trackRect(tester);
      final face = tester.getRect(find.byKey(CoreUnitSwitch.faceKey(0)));
      expect(track.height, 44);
      expect(face.height, 36);
      expect(face.top - track.top, 4);
      expect(face.left - track.left, 4);
      expect(track.right - tester.getRect(unitAt(1)).right, 4);
    });

    testWidgets('each part takes its colour and shadow from the theme',
        (tester) async {
      for (final theme in [CoreTheme.light(), CoreTheme.dark()]) {
        await tester.pumpWidget(host(theme: theme));
        await tester.pumpAndSettle();

        final colors = theme.coreColors;
        final track =
            tester.widget<DecoratedBox>(find.byKey(CoreUnitSwitch.trackKey));
        final trackDecoration = track.decoration as BoxDecoration;
        expect(trackDecoration.color, colors.lineLight);
        expect(trackDecoration.boxShadow, isNull);
        expect(faceOf(tester, 0).color, colors.pageBackground);
        expect(faceOf(tester, 0).boxShadow, CoreShadows.small);
        expect(faceOf(tester, 1).color, isNull);
        expect(faceOf(tester, 1).boxShadow, isNull);
      }
    });

    testWidgets('moving the check moves no unit', (tester) async {
      await tester.pumpWidget(host(selectedIndex: 0));
      final before = [
        for (var i = 0; i < 2; i++) tester.getRect(unitAt(i)),
      ];

      await tester.pumpWidget(host(selectedIndex: 1));
      await tester.pumpAndSettle();

      expect([for (var i = 0; i < 2; i++) tester.getRect(unitAt(i))], before);
    });

    testWidgets('with no checked unit there is no check and no white shape',
        (tester) async {
      await tester.pumpWidget(host(selectedIndex: null));

      expect(find.byType(CoreIconWidget), findsNothing);
      expect(faceOf(tester, 0).color, isNull);
      expect(faceOf(tester, 1).color, isNull);
    });

    testWidgets('fewer than two units draw nothing', (tester) async {
      for (final units in [
        const <CoreUnitOption>[],
        [testVolumeUnits.first],
      ]) {
        await tester.pumpWidget(host(units: units, selectedIndex: null));
        await tester.pumpAndSettle();

        expect(find.byKey(CoreUnitSwitch.trackKey), findsNothing);
        expect(tester.getSize(find.byType(CoreUnitSwitch)), Size.zero);
      }

      await tester.pumpWidget(host());
      expect(find.byKey(CoreUnitSwitch.trackKey), findsOneWidget);
    });

    testWidgets('an index that names no unit checks none', (tester) async {
      for (final index in [-1, 2]) {
        await tester.pumpWidget(host(selectedIndex: 0));
        await tester.pumpWidget(host(selectedIndex: index));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(CoreIconWidget), findsNothing);
        expect(find.text('80ft³'), findsOneWidget);

        await tester.pumpWidget(host(selectedIndex: 1));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(checkAt(1), findsOneWidget);
      }
    });

    testWidgets(
        'a unit with no label is left out and the rest keep their index',
        (tester) async {
      const noLabel = CoreUnitOption(label: '', semanticsLabel: 'nothing');
      final reported = <int>[];
      final units = [testVolumeUnits[0], noLabel, testVolumeUnits[1]];
      await tester.pumpWidget(
          host(units: units, selectedIndex: 1, onChanged: reported.add));

      expect(unitAt(1), findsNothing);
      expect(find.byType(CoreIconWidget), findsNothing);
      expect(tester.getRect(unitAt(2)).left, tester.getRect(unitAt(0)).right);
      await tester.tap(unitAt(2));
      expect(reported, [2]);

      await tester.pumpWidget(host(units: units, selectedIndex: 2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(checkAt(2), findsOneWidget);

      await tester.pumpWidget(host(units: [testVolumeUnits.first, noLabel]));
      expect(find.byKey(CoreUnitSwitch.trackKey), findsNothing);
    });

    testWidgets('at three times the text size the track grows with the text',
        (tester) async {
      await tester.pumpWidget(host(textScale: 3, width: 700));

      final text = tester.getRect(find.text('80ft³'));
      final track = trackRect(tester);
      expect(tester.takeException(), isNull);
      expect(text.height, 60);
      expect(track.height, 68);
      expect(track.center.dy, moreOrLessEquals(text.center.dy));
    });
  });

  group('CoreUnitSwitch taps', () {
    testWidgets('a tap on another unit reports it, on the checked one nothing',
        (tester) async {
      final reported = <int>[];
      await tester.pumpWidget(host(onChanged: reported.add));

      await tester.tap(find.text('2.96yd³'));
      expect(reported, [1]);
      expect(checkAt(0), findsOneWidget,
          reason: 'the check moves only when the parent moves it');

      await tester.tap(find.text('80ft³'));
      expect(reported, [1]);
    });

    testWidgets('each unit answers a tap in the whole 48 px of its height',
        (tester) async {
      final reported = <int>[];
      await tester.pumpWidget(host(onChanged: reported.add));

      final unit = tester.getRect(unitAt(1));
      expect(unit.height, 48);
      expect(unit.width, greaterThanOrEqualTo(48));
      await tester.tapAt(unit.topCenter + const Offset(0, 1));
      await tester.tapAt(unit.bottomCenter - const Offset(0, 1));
      expect(reported, [1, 1]);
    });

    testWidgets('a one-letter unit is still 48 wide', (tester) async {
      await tester.pumpWidget(host(units: const [
        CoreUnitOption(label: '1', semanticsLabel: '1'),
        CoreUnitOption(label: '2', semanticsLabel: '2'),
      ]));

      expect(tester.getSize(unitAt(0)), const Size(48, 48));
    });

    testWidgets('a pressed unit gets an 8% layer, the checked one does not',
        (tester) async {
      for (final (theme, layer) in [
        (CoreTheme.light(), CoreTheme.light().coreColors.backgroundDarkGray),
        (CoreTheme.dark(), CoreTheme.dark().coreColors.textHeadline),
      ]) {
        await tester.pumpWidget(host(theme: theme));
        await tester.pumpAndSettle();

        final press = await tester.press(unitAt(1));
        await tester.pump(kPressTimeout);
        expect(faceOf(tester, 1).color, layer.withValues(alpha: 0.08));
        await press.up();
        await tester.pump();
        expect(faceOf(tester, 1).color, isNull);

        final checkedPress = await tester.press(unitAt(0));
        await tester.pump(kPressTimeout);
        expect(faceOf(tester, 0).color, theme.coreColors.pageBackground);
        await checkedPress.up();
        await tester.pump();
      }
    });

    testWidgets('a swipe that starts on a unit drops the layer and picks none',
        (tester) async {
      final reported = <int>[];
      await tester
          .pumpWidget(host(units: testAreaUnits, onChanged: reported.add));

      final finger = await tester.press(unitAt(1));
      await tester.pump(kPressTimeout);
      expect(faceOf(tester, 1).color, isNotNull);

      await finger.moveBy(const Offset(-40, 0));
      await finger.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(faceOf(tester, 1).color, isNull);
      expect(positionOf(tester).pixels, greaterThan(0));

      await finger.up();
      await tester.pumpAndSettle();
      expect(reported, isEmpty);
    });

    testWidgets('Tab draws a ring and Enter or Space picks the unit',
        (tester) async {
      final reported = <int>[];
      await tester.pumpWidget(host(onChanged: reported.add));
      expect(showsRing(tester, 0), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(showsRing(tester, 0), isTrue);
      expect(faceOf(tester, 0).boxShadow, CoreShadows.small);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(showsRing(tester, 0), isFalse);
      expect(showsRing(tester, 1), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(reported, [1, 1]);
    });

    testWidgets('on the web, where Enter presses a button, it picks the unit',
        (tester) async {
      final reported = <int>[];
      await tester.pumpWidget(host(onChanged: reported.add));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      Actions.invoke(primaryFocus!.context!, const ButtonActivateIntent());
      expect(reported, [1]);
    });
  });

  group('CoreUnitSwitch scroll', () {
    testWidgets('units that fit make a switch as wide as they are',
        (tester) async {
      await tester.pumpWidget(host(width: 800));

      expect(positionOf(tester).maxScrollExtent, 0);
      expect(
        trackRect(tester).width,
        moreOrLessEquals(tester.getSize(unitAt(0)).width +
            tester.getSize(unitAt(1)).width +
            8),
      );
    });

    testWidgets('units that do not fit take the width given and swipe',
        (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits));

      expect(tester.takeException(), isNull);
      expect(trackRect(tester).width, rowWidth);
      expect(positionOf(tester).pixels, 0);

      await tester.drag(find.byType(CoreUnitSwitch), const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(positionOf(tester).pixels, positionOf(tester).maxScrollExtent);
      expectWhole(tester, 3);
    });

    testWidgets('it opens with a checked unit that was out of sight whole',
        (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 3));
      await tester.pump();

      expectWhole(tester, 3);
    });

    testWidgets('it scrolls to a unit the parent checks, and back',
        (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 0));
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 3));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      expect(
        positionOf(tester).pixels,
        allOf(greaterThan(0), lessThan(positionOf(tester).maxScrollExtent)),
        reason: 'the row slides there',
      );
      await tester.pumpAndSettle();
      expectWhole(tester, 3);

      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 0));
      await tester.pumpAndSettle();
      expectWhole(tester, 0);
      expect(positionOf(tester).pixels, 0);
    });

    testWidgets('it keeps its place when the unit checked next is whole',
        (tester) async {
      await tester
          .pumpWidget(host(units: testAreaUnits, selectedIndex: 3, width: 600));
      await tester.pump();
      final place = positionOf(tester).pixels;
      expect(place, greaterThan(0));

      await tester
          .pumpWidget(host(units: testAreaUnits, selectedIndex: 2, width: 600));
      await tester.pumpAndSettle();

      expectWhole(tester, 2);
      expect(positionOf(tester).pixels, place);
    });

    testWidgets('a new answer starts again from its first unit',
        (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 3));
      await tester.pump();
      expect(positionOf(tester).pixels, greaterThan(0));

      final nextAnswer = [
        for (final unit in testAreaUnits)
          CoreUnitOption(
            label: '1${unit.label}',
            semanticsLabel: '1${unit.semanticsLabel}',
          ),
      ];
      await tester.pumpWidget(host(units: nextAnswer, selectedIndex: null));
      await tester.pump();

      expect(positionOf(tester).pixels, 0);
      expect(find.byKey(CoreUnitSwitch.slidingShapeKey), findsNothing);
    });

    testWidgets('a new answer of another length keeps the checked unit whole',
        (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 3));
      await tester.pump();

      await tester.pumpWidget(host(units: testVolumeUnits, selectedIndex: 1));
      await tester.pumpAndSettle();
      expectWhole(tester, 1);

      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 3));
      await tester.pumpAndSettle();
      expectWhole(tester, 3);
    });

    testWidgets('a narrower row keeps the checked unit whole', (tester) async {
      await tester
          .pumpWidget(host(units: testAreaUnits, selectedIndex: 1, width: 700));
      await tester.pump();
      expectWhole(tester, 1);

      await tester
          .pumpWidget(host(units: testAreaUnits, selectedIndex: 1, width: 220));
      await tester.pump();

      expectWhole(tester, 1);
    });

    testWidgets('a rebuild with nothing new leaves a swiped row in its place',
        (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 0));
      await tester.drag(find.byType(CoreUnitSwitch), const Offset(-2000, 0));
      await tester.pumpAndSettle();
      final place = positionOf(tester).pixels;

      await tester
          .pumpWidget(host(units: [...testAreaUnits], selectedIndex: 0));
      await tester.pumpAndSettle();

      expect(positionOf(tester).pixels, place);
    });

    testWidgets('a tap on the checked unit, cut by the edge, makes it whole',
        (tester) async {
      final reported = <int>[];
      await tester.pumpWidget(host(
          units: testAreaUnits, selectedIndex: 0, onChanged: reported.add));
      positionOf(tester).jumpTo(40);
      await tester.pump();

      await tester
          .tapAt(tester.getRect(unitAt(0)).centerRight - const Offset(20, 0));
      await tester.pumpAndSettle();

      expect(reported, isEmpty);
      expectWhole(tester, 0);
    });

    testWidgets('Tab scrolls to a unit that was out of sight', (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 0));

      for (var i = 0; i < testAreaUnits.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }

      expect(showsRing(tester, 3), isTrue);
      final unit = tester.getRect(unitAt(3));
      final track = trackRect(tester);
      expect(unit.left, greaterThanOrEqualTo(track.left));
      expect(unit.right, lessThanOrEqualTo(track.right));
    });

    testWidgets('a unit wider than the row shows its first digits',
        (tester) async {
      await tester
          .pumpWidget(host(units: testAreaUnits, selectedIndex: 2, width: 100));
      await tester.pump();

      final unit = tester.getRect(unitAt(2));
      final track = trackRect(tester);
      expect(unit.width, greaterThan(track.width));
      expect(unit.left, moreOrLessEquals(track.left + CoreSpacing.space1));
    });

    testWidgets('right to left, the first unit is at the right and it scrolls',
        (tester) async {
      await tester.pumpWidget(host(
        units: testAreaUnits,
        selectedIndex: 0,
        textDirection: TextDirection.rtl,
      ));
      await tester.pump();
      expectWhole(tester, 0);
      expect(tester.getRect(unitAt(0)).left,
          greaterThan(tester.getRect(unitAt(1)).left));

      await tester.pumpWidget(host(
        units: testAreaUnits,
        selectedIndex: 3,
        textDirection: TextDirection.rtl,
      ));
      await tester.pumpAndSettle();
      expectWhole(tester, 3);
    });
  });

  group('CoreUnitSwitch motion', () {
    testWidgets('the white shape slides from the old unit to the new one',
        (tester) async {
      await tester.pumpWidget(host(selectedIndex: 0));
      final from = tester.getRect(find.byKey(CoreUnitSwitch.faceKey(0)));
      final to = tester.getRect(find.byKey(CoreUnitSwitch.faceKey(1)));

      await tester.pumpWidget(host(selectedIndex: 1));
      expect(tester.getRect(find.byKey(CoreUnitSwitch.slidingShapeKey)), from);
      expect(faceOf(tester, 1).color, isNull,
          reason: 'one white shape at a time');

      await tester.pump(const Duration(milliseconds: 90));
      final halfway =
          tester.getRect(find.byKey(CoreUnitSwitch.slidingShapeKey));
      expect(halfway.left, allOf(greaterThan(from.left), lessThan(to.left)));

      await tester.pumpAndSettle();
      expect(find.byKey(CoreUnitSwitch.slidingShapeKey), findsNothing);
      expect(faceOf(tester, 1).boxShadow, CoreShadows.small);
    });

    testWidgets('a second pick during the slide goes on from where it is',
        (tester) async {
      await tester.pumpWidget(host(selectedIndex: 0));
      await tester.pumpWidget(host(selectedIndex: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      final halfway =
          tester.getRect(find.byKey(CoreUnitSwitch.slidingShapeKey));

      await tester.pumpWidget(host(selectedIndex: 0));
      expect(
        tester.getRect(find.byKey(CoreUnitSwitch.slidingShapeKey)).left,
        moreOrLessEquals(halfway.left, epsilon: 0.01),
      );
      await tester.pumpAndSettle();
      expect(faceOf(tester, 0).boxShadow, CoreShadows.small);
    });

    testWidgets('from or to no checked unit nothing slides', (tester) async {
      await tester.pumpWidget(host(selectedIndex: null));
      await tester.pumpWidget(host(selectedIndex: 1));
      expect(find.byKey(CoreUnitSwitch.slidingShapeKey), findsNothing);
      expect(checkAt(1), findsOneWidget);

      await tester.pumpWidget(host(selectedIndex: null));
      expect(find.byKey(CoreUnitSwitch.slidingShapeKey), findsNothing);
      expect(checkAt(1), findsNothing);
    });

    testWidgets('with less motion the shape and the row are there at once',
        (tester) async {
      await tester.pumpWidget(host(
          units: testAreaUnits, selectedIndex: 0, disableAnimations: true));
      await tester.pumpWidget(host(
          units: testAreaUnits, selectedIndex: 3, disableAnimations: true));
      expect(find.byKey(CoreUnitSwitch.slidingShapeKey), findsNothing);
      await tester.pump();

      expectWhole(tester, 3);
      expect(faceOf(tester, 3).boxShadow, CoreShadows.small);
    });

    testWidgets('it can leave the tree during the slide', (tester) async {
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 0));
      await tester.pumpWidget(host(units: testAreaUnits, selectedIndex: 3));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  test('two options are equal when their label and spoken words are', () {
    const option = CoreUnitOption(label: '1ft', semanticsLabel: '1 foot');
    // ignore: prefer_const_constructors
    final same = CoreUnitOption(label: '1ft', semanticsLabel: '1 foot');

    expect(same, option);
    expect(same.hashCode, option.hashCode);
    expect(const CoreUnitOption(label: '2ft', semanticsLabel: '1 foot'),
        isNot(option));
    expect(const CoreUnitOption(label: '1ft', semanticsLabel: 'one foot'),
        isNot(option));
  });
}
