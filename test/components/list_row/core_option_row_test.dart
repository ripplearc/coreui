import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/pixel_reader.dart';
import '../../utils/test_harness.dart';

void main() {
  final theme = CoreTheme.light();
  final colors = theme.coreColors;
  final typography = theme.coreTypography;

  const boundaryKey = Key('option_row_boundary');
  final rowFinder = find.byType(CoreOptionRow);

  CoreOptionRow optionRow({
    String label = 'gal',
    String? description = 'Gallon',
    bool selected = false,
    bool enabled = true,
    String? semanticLabel,
    VoidCallback? onSelected,
  }) {
    return CoreOptionRow(
      label: label,
      description: description,
      selected: selected,
      enabled: enabled,
      semanticLabel: semanticLabel,
      onSelected: onSelected ?? () {},
    );
  }

  Future<void> pumpRow(
    WidgetTester tester,
    Widget row, {
    double width = 412,
    Color? parent,
  }) {
    return tester.pumpWidget(
      buildTestApp(
        RepaintBoundary(
          key: boundaryKey,
          child: Container(
            width: width,
            color: parent ?? colors.pageBackground,
            child: row,
          ),
        ),
        theme: theme,
      ),
    );
  }

  Future<int> pixel(WidgetTester tester, Offset point) =>
      pixelAt(tester, find.byKey(boundaryKey), point);

  Future<int> ringPixel(WidgetTester tester) {
    final row = tester.getRect(rowFinder);
    return pixel(tester, Offset(row.left + 1, row.center.dy));
  }

  group('CoreOptionRow – look', () {
    testWidgets('default uses the Figma Option row styles and colours',
        (tester) async {
      await pumpRow(tester, optionRow());

      expect(
        tester.widget<Text>(find.text('gal')).style,
        typography.bodyLargeRegular.copyWith(color: colors.textHeadline),
      );
      expect(
        tester.widget<Text>(find.text('Gallon')).style,
        typography.bodyMediumRegular.copyWith(color: colors.textBody),
      );
      final radio = tester.widget<CoreIconWidget>(find.byType(CoreIconWidget));
      expect(radio.icon, CoreIcons.radio);
      expect(radio.color, colors.lineMid);
      expect(radio.size, CoreIconSize.size24);
    });

    testWidgets('selected uses the Figma Option row styles and colours',
        (tester) async {
      await pumpRow(tester, optionRow(selected: true));

      expect(
        tester.widget<Text>(find.text('gal')).style,
        typography.bodyLargeSemiBold.copyWith(color: colors.textLink),
      );
      expect(
        tester.widget<Text>(find.text('Gallon')).style,
        typography.bodyMediumRegular.copyWith(color: colors.textBody),
      );
      final radio = tester.widget<CoreIconWidget>(find.byType(CoreIconWidget));
      expect(radio.icon, CoreIcons.radioChecked);
      expect(radio.color, colors.textLink);
    });

    testWidgets('a selected row is not filled', (tester) async {
      await pumpRow(tester, optionRow(selected: true));
      final row = tester.getRect(rowFinder);

      expect(
        await pixel(tester, Offset(row.center.dx, row.top + 4)),
        colors.pageBackground.toARGB32(),
      );
    });

    testWidgets('is 54 dp high, at least 48, with 20 dp sides and a 12 dp gap',
        (tester) async {
      await pumpRow(tester, optionRow());
      final row = tester.getRect(rowFinder);
      final radio = tester.getRect(find.byType(CoreIconWidget));

      expect(row.height, 54);
      expect(row.height, greaterThanOrEqualTo(kMinInteractiveDimension));
      expect(radio.left - row.left, 20);
      expect(radio.top - row.top, 15);
      expect(tester.getTopLeft(find.text('gal')).dx - radio.right, 12);
      expect(row.right - tester.getTopRight(find.text('Gallon')).dx, 20);
    });

    testWidgets(
        'no description: null, empty or only spaces draws the label alone',
        (tester) async {
      for (final description in [null, '', '   ']) {
        await pumpRow(tester, optionRow(description: description));

        expect(find.text('gal'), findsOneWidget);
        expect(find.text('   '), findsNothing);
        expect(find.text(''), findsNothing);
        expect(tester.getSemantics(rowFinder).label, 'gal');
        expect(tester.getSize(rowFinder).height, 54);
      }
    });

    testWidgets('long texts at 320 dp and 2.0 text wrap without overflow',
        (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildTestApp(
            SizedBox(
              width: 320,
              child: optionRow(
                label: 'Cubic yard, loose measure',
                description: 'Bulk volume before compaction',
              ),
            ),
            theme: theme,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CoreIconWidget)), const Size(24, 24));
      expect(tester.getSize(rowFinder).height, greaterThan(54));
      expect(
        tester.getRect(find.text('Bulk volume before compaction')).right,
        lessThanOrEqualTo(tester.getRect(rowFinder).right - 20),
      );
    });

    Future<void> pumpLargeText(WidgetTester tester, CoreOptionRow row) {
      return tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildTestApp(SizedBox(width: 320, child: row), theme: theme),
        ),
      );
    }

    testWidgets(
        'a short label leaves the rest of the row to the description '
        'at 320 dp and 2.0 text', (tester) async {
      await pumpLargeText(
        tester,
        optionRow(label: 'yd³', description: 'Cubic yard'),
      );
      final row = tester.getRect(rowFinder);
      final textArea = row.width - 20 - 24 - 12 - 20;

      expect(
        tester.getSize(find.text('Cubic yard')).width,
        greaterThan(textArea / 2),
      );
    });

    testWidgets('a long label wraps at half the space after the radio',
        (tester) async {
      await pumpLargeText(
        tester,
        optionRow(label: 'Board foot of lumber', description: 'bf'),
      );
      final row = tester.getRect(rowFinder);
      final textArea = row.width - 20 - 24 - 12 - 20;
      final label = tester.getRect(find.text('Board foot of lumber'));

      expect(label.width, lessThanOrEqualTo(textArea / 2));
      expect(label.height, greaterThan(48));
    });

    testWidgets('disabled draws both texts in textDisable and the radio at 50%',
        (tester) async {
      await pumpRow(tester, optionRow(enabled: false));

      expect(
        tester.widget<Text>(find.text('gal')).style,
        typography.bodyLargeRegular.copyWith(color: colors.textDisable),
      );
      expect(
        tester.widget<Text>(find.text('Gallon')).style,
        typography.bodyMediumRegular.copyWith(color: colors.textDisable),
      );
      final radio = tester.getRect(find.byType(CoreIconWidget));
      expect(
        await pixel(tester, Offset(radio.left + 3, radio.center.dy)),
        0xFFE7E9ED,
        reason: 'the ring is lineMid #D0D5DD at 50% on white, '
            'as in Figma 66471:305625',
      );
    });

    testWidgets(
        'disabled and selected: the filled radio in textLink at 50%, '
        'the label bold in textDisable, read as checked and disabled',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, optionRow(selected: true, enabled: false));

      expect(
        tester.widget<Text>(find.text('gal')).style,
        typography.bodyLargeSemiBold.copyWith(color: colors.textDisable),
      );
      final radio = tester.widget<CoreIconWidget>(find.byType(CoreIconWidget));
      expect(radio.icon, CoreIcons.radioChecked);
      final radioRect = tester.getRect(find.byType(CoreIconWidget));
      expect(
        await pixel(tester, Offset(radioRect.left + 3, radioRect.center.dy)),
        0xFF7FACBC,
        reason: 'the ring is textLink #015B7C at 50% on white',
      );
      expect(
        tester.getSemantics(rowFinder),
        matchesSemantics(
          label: 'gal, Gallon',
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });
  });

  group('CoreOptionRow – taps', () {
    for (final selected in [false, true]) {
      testWidgets(
          'two taps call onSelected twice, '
          '${selected ? 'selected' : 'not selected'}', (tester) async {
        var calls = 0;
        await pumpRow(
          tester,
          optionRow(selected: selected, onSelected: () => calls++),
        );

        await tester.tap(rowFinder);
        await tester.tap(rowFinder);
        await tester.pump();

        expect(calls, 2);
      });
    }

    testWidgets('disabled ignores taps', (tester) async {
      var calls = 0;
      await pumpRow(
        tester,
        optionRow(enabled: false, onSelected: () => calls++),
      );

      await tester.tap(rowFinder, warnIfMissed: false);
      await tester.tap(rowFinder, warnIfMissed: false);
      await tester.pump();

      expect(calls, 0);
    });

    testWidgets('a tap 1 dp either side of the shared edge picks the right row',
        (tester) async {
      final picks = <String>[];
      await tester.pumpWidget(
        buildTestApp(
          SizedBox(
            width: 412,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoreOptionRow(
                  key: const Key('first'),
                  label: 'gal',
                  selected: false,
                  onSelected: () => picks.add('gal'),
                ),
                CoreOptionRow(
                  key: const Key('second'),
                  label: 'qt',
                  selected: false,
                  onSelected: () => picks.add('qt'),
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      final edge = tester.getRect(find.byKey(const Key('first'))).bottom;
      final x = tester.getCenter(find.byKey(const Key('first'))).dx;

      await tester.tapAt(Offset(x, edge - 1));
      await tester.tapAt(Offset(x, edge + 1));
      await tester.pump();

      expect(picks, ['gal', 'qt']);
    });

    testWidgets(
        'popping the route from onSelected while focused throws nothing',
        (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          theme: theme,
          home: const Scaffold(body: Text('page')),
        ),
      );
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            body: optionRow(onSelected: () => Navigator.of(context).pop()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(rowFinder, findsNothing);
      expect(find.text('page'), findsOneWidget);
    });
  });

  group('CoreOptionRow – pressed', () {
    for (final parent in [
      colors.pageBackground,
      colors.backgroundOrangeLight
    ]) {
      testWidgets(
          'fills Background Grey Mid while pressed, '
          '${parent == colors.pageBackground ? 'on the page' : 'inside a coloured parent'}',
          (tester) async {
        await pumpRow(tester, optionRow(), parent: parent);
        final row = tester.getRect(rowFinder);
        // Between the label and the description, where only the fill shows.
        final probe = Offset(row.center.dx, row.top + 4);

        final gesture = await tester.startGesture(row.center);
        await tester.pumpAndSettle();
        expect(await pixel(tester, probe), colors.backgroundGrayMid.toARGB32());
        expect(colors.backgroundGrayMid, isNot(parent));

        await gesture.up();
        await tester.pumpAndSettle();
        expect(await pixel(tester, probe), parent.toARGB32());
      });
    }

    testWidgets('a press fills the row evenly, with no ripple under the finger',
        (tester) async {
      await pumpRow(tester, optionRow());
      final row = tester.getRect(rowFinder);
      final gesture = await tester.startGesture(row.center);
      // The tap-down lands after kPressTimeout (100 ms); then read the fill
      // half way in, while a ripple would still be growing from the finger.
      await tester.pump(kPressTimeout);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      final underFinger =
          await pixel(tester, Offset(row.center.dx + 8, row.center.dy));
      final farEnd = await pixel(tester, Offset(row.right - 4, row.top + 4));
      expect(underFinger, isNot(colors.pageBackground.toARGB32()),
          reason: 'the fill has started');
      expect(underFinger, farEnd);

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a mouse hover adds no tint', (tester) async {
      await pumpRow(tester, optionRow());
      final row = tester.getRect(rowFinder);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(row.center);
      await tester.pumpAndSettle();

      expect(
        await pixel(tester, Offset(row.center.dx, row.top + 4)),
        colors.pageBackground.toARGB32(),
      );
    });

    testWidgets(
        'disabling the row while it is held clears the fill, the release '
        'calls nothing, and a tap works again once enabled', (tester) async {
      var calls = 0;
      var enabled = true;
      late StateSetter setOuter;
      await tester.pumpWidget(
        buildTestApp(
          RepaintBoundary(
            key: boundaryKey,
            child: Container(
              width: 412,
              color: colors.pageBackground,
              child: StatefulBuilder(
                builder: (context, setState) {
                  setOuter = setState;
                  return optionRow(enabled: enabled, onSelected: () => calls++);
                },
              ),
            ),
          ),
          theme: theme,
        ),
      );
      final row = tester.getRect(rowFinder);
      final probe = Offset(row.center.dx, row.top + 4);
      final gesture = await tester.startGesture(row.center);
      await tester.pumpAndSettle();
      expect(await pixel(tester, probe), colors.backgroundGrayMid.toARGB32());

      setOuter(() => enabled = false);
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(await pixel(tester, probe), colors.pageBackground.toARGB32());
      expect(calls, 0);

      setOuter(() => enabled = true);
      await tester.pumpAndSettle();
      await tester.tap(rowFinder);
      await tester.pump();

      expect(calls, 1);
    });
  });

  group('CoreOptionRow – keyboard focus', () {
    Future<void> pumpOnOrange(WidgetTester tester, Widget row) =>
        pumpRow(tester, row, parent: colors.backgroundOrangeLight);

    testWidgets('Tab draws a 2 dp outlineFocus ring inside the row, no fill',
        (tester) async {
      await pumpOnOrange(tester, optionRow());
      expect(
        await ringPixel(tester),
        colors.backgroundOrangeLight.toARGB32(),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final row = tester.getRect(rowFinder);
      expect(await ringPixel(tester), colors.outlineFocus.toARGB32());
      expect(
        await pixel(tester, Offset(row.left + 2.5, row.center.dy)),
        colors.backgroundOrangeLight.toARGB32(),
        reason: 'the ring is 2 dp wide',
      );
      expect(
        await pixel(tester, Offset(row.center.dx, row.top + 6)),
        colors.backgroundOrangeLight.toARGB32(),
        reason: 'focus adds the ring only, no grey fill',
      );
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.keyLabel} selects the focused row, each press',
          (tester) async {
        var calls = 0;
        await pumpOnOrange(tester, optionRow(onSelected: () => calls++));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(key);
        await tester.sendKeyEvent(key);
        await tester.pump();

        expect(calls, 2);
      });
    }

    testWidgets('a touch tap after Tab clears the ring', (tester) async {
      await pumpOnOrange(tester, optionRow());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(await ringPixel(tester), colors.outlineFocus.toARGB32());

      await tester.tap(rowFinder);
      await tester.pumpAndSettle();

      expect(await ringPixel(tester), isNot(colors.outlineFocus.toARGB32()));
    });

    testWidgets('flipping selected while focused keeps the ring',
        (tester) async {
      var selected = false;
      late StateSetter setOuter;
      await tester.pumpWidget(
        buildTestApp(
          RepaintBoundary(
            key: boundaryKey,
            child: Container(
              width: 412,
              color: colors.backgroundOrangeLight,
              child: StatefulBuilder(
                builder: (context, setState) {
                  setOuter = setState;
                  return optionRow(selected: selected);
                },
              ),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      setOuter(() => selected = true);
      await tester.pumpAndSettle();

      expect(await ringPixel(tester), colors.outlineFocus.toARGB32());
      expect(
        tester.widget<CoreIconWidget>(find.byType(CoreIconWidget)).icon,
        CoreIcons.radioChecked,
      );
    });

    testWidgets(
        'disabling the focused row drops the ring and Enter, '
        'and Tab reaches it again once enabled', (tester) async {
      var calls = 0;
      var enabled = true;
      late StateSetter setOuter;
      await tester.pumpWidget(
        buildTestApp(
          RepaintBoundary(
            key: boundaryKey,
            child: Container(
              width: 412,
              color: colors.backgroundOrangeLight,
              child: StatefulBuilder(
                builder: (context, setState) {
                  setOuter = setState;
                  return optionRow(enabled: enabled, onSelected: () => calls++);
                },
              ),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(await ringPixel(tester), colors.outlineFocus.toARGB32());

      setOuter(() => enabled = false);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(
        await ringPixel(tester),
        colors.backgroundOrangeLight.toARGB32(),
      );
      expect(calls, 0);

      setOuter(() => enabled = true);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(await ringPixel(tester), colors.outlineFocus.toARGB32());
      expect(calls, 1);
    });

    testWidgets('disabled ignores taps and Tab skips it', (tester) async {
      var calls = 0;
      await pumpOnOrange(
        tester,
        optionRow(enabled: false, onSelected: () => calls++),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(
        await ringPixel(tester),
        colors.backgroundOrangeLight.toARGB32(),
      );
      expect(calls, 0);
    });
  });

  group('CoreOptionRow – screen reader', () {
    testWidgets(
        'reads one radio node: checked, in a group, focusable, not a button',
        (tester) async {
      final handle = tester.ensureSemantics();
      for (final selected in [false, true]) {
        await pumpRow(tester, optionRow(selected: selected));

        expect(
          tester.getSemantics(rowFinder),
          matchesSemantics(
            label: 'gal, Gallon',
            hasCheckedState: true,
            isChecked: selected,
            isInMutuallyExclusiveGroup: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('disabled reads as disabled, with no tap and no focus',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, optionRow(enabled: false));

      expect(
        tester.getSemantics(rowFinder),
        matchesSemantics(
          label: 'gal, Gallon',
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the texts are not read a second time', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, optionRow());

      expect(find.bySemanticsLabel('gal'), findsNothing);
      expect(find.bySemanticsLabel('Gallon'), findsNothing);
      expect(find.bySemanticsLabel('gal, Gallon'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('semanticLabel overrides the default label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, optionRow(semanticLabel: 'Gallon, gal'));

      expect(tester.getSemantics(rowFinder).label, 'Gallon, gal');
      handle.dispose();
    });

    for (final (name, text) in [
      ('an empty', ''),
      ('a whitespace-only', '   '),
    ]) {
      testWidgets('$name semanticLabel fails an assert', (tester) async {
        await pumpRow(tester, optionRow(semanticLabel: text));

        expect(tester.takeException(), isA<AssertionError>());
      });

      testWidgets('$name label fails an assert, also with a semanticLabel',
          (tester) async {
        for (final semanticLabel in [null, 'Gallon']) {
          await pumpRow(
            tester,
            optionRow(label: text, semanticLabel: semanticLabel),
          );

          expect(
            tester.takeException(),
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              'CoreOptionRow.label is empty or only whitespace',
            ),
            reason: 'semanticLabel: $semanticLabel',
          );
        }
      });
    }
  });
}
