import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  final themes = {'light': CoreTheme.light(), 'dark': CoreTheme.dark()};

  BoxDecoration decorationOf(WidgetTester tester, Key key) {
    final box = tester.widget<Container>(find.byKey(key));
    return box.decoration! as BoxDecoration;
  }

  group('CoreDragHandle', () {
    for (final MapEntry(key: name, value: theme) in themes.entries) {
      testWidgets('draws a 32 x 4 iconGrayLight bar, radius 2 - $name',
          (tester) async {
        await tester.pumpWidget(
          buildTestApp(const CoreDragHandle(), theme: theme),
        );

        final colors = theme.extension<AppColorsExtension>()!;
        final decoration = decorationOf(tester, CoreDragHandle.barKey);
        expect(tester.getSize(find.byKey(CoreDragHandle.barKey)),
            const Size(32, 4));
        expect(decoration.color, colors.iconGrayLight);
        expect(decoration.borderRadius, BorderRadius.circular(2));
      });
    }

    testWidgets('leaves 8 dp above and 8 dp below the bar', (tester) async {
      await tester.pumpWidget(buildTestApp(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [CoreDragHandle()],
        ),
        theme: CoreTheme.light(),
      ));

      final handle = tester.getRect(find.byType(CoreDragHandle));
      final bar = tester.getRect(find.byKey(CoreDragHandle.barKey));
      expect(bar.top - handle.top, 8);
      expect(handle.bottom - bar.bottom, 8);
      expect(handle.height, CoreDragHandle.height);
    });

    testWidgets('draws no focus ring until focused', (tester) async {
      await tester.pumpWidget(
        buildTestApp(const CoreDragHandle(), theme: CoreTheme.light()),
      );

      expect(find.byKey(CoreDragHandle.focusRingKey), findsNothing);
    });

    for (final MapEntry(key: name, value: theme) in themes.entries) {
      testWidgets(
          'draws an outlineFocus ring around the bar when focused '
          '- $name', (tester) async {
        await tester.pumpWidget(
          buildTestApp(const CoreDragHandle(focused: true), theme: theme),
        );

        final colors = theme.extension<AppColorsExtension>()!;
        final ring = tester.widget<DecoratedBox>(find.descendant(
          of: find.byKey(CoreDragHandle.focusRingKey),
          matching: find.byType(DecoratedBox),
        ));
        final border = (ring.decoration as BoxDecoration).border! as Border;
        expect(border.top.color, colors.outlineFocus);
        expect(border.top.width, CoreButton.focusRingWidth);
        expect(
          tester.getRect(find.byKey(CoreDragHandle.focusRingKey)),
          tester
              .getRect(find.byKey(CoreDragHandle.barKey))
              .inflate(CoreButton.focusRingOffset),
        );
      });
    }
  });

  group('CoreDragHandleArea', () {
    const buttonKey = Key('button_under_the_handle');
    const contentKey = Key('content_under_the_handle');

    Future<void> pumpArea(
      WidgetTester tester, {
      VoidCallback? onTap,
      VoidCallback? onButton,
      GestureDragEndCallback? onDragEnd,
      double tapAreaWidth = CoreDragHandleArea.minTapTargetSize,
      double contentHeight = 200,
    }) async {
      await tester.pumpWidget(buildTestApp(
        SizedBox(
          width: 300,
          child: CoreDragHandleArea(
            onTap: onTap,
            onVerticalDragEnd: onDragEnd,
            tapAreaWidth: tapAreaWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoreDragHandle(),
                SizedBox(
                  key: contentKey,
                  height: contentHeight,
                  child: onButton == null
                      ? null
                      : Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: 300,
                            height: 40,
                            child: TextButton(
                              key: buttonKey,
                              onPressed: onButton,
                              child: const Text('Under the handle'),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        theme: CoreTheme.light(),
      ));
    }

    Offset areaPoint(WidgetTester tester, double dx, double dy) =>
        tester.getTopLeft(find.byType(CoreDragHandleArea)) + Offset(dx, dy);

    testWidgets('a tap 47 dp below the top, under the handle, calls onTap',
        (tester) async {
      var taps = 0;
      await pumpArea(tester, onTap: () => taps++);

      await tester.tapAt(areaPoint(tester, 150, 47));

      expect(taps, 1);
    });

    testWidgets('a tap 49 dp below the top does not call onTap',
        (tester) async {
      var taps = 0;
      await pumpArea(tester, onTap: () => taps++);

      await tester.tapAt(areaPoint(tester, 150, 49));

      expect(taps, 0);
    });

    testWidgets('a tap outside the centred 48 dp does not call onTap',
        (tester) async {
      var taps = 0;
      await pumpArea(tester, onTap: () => taps++);

      await tester.tapAt(areaPoint(tester, 150 - 25, 30));
      await tester.tapAt(areaPoint(tester, 150 + 25, 30));
      await tester.tapAt(areaPoint(tester, 150 - 23, 30));

      expect(taps, 1);
    });

    testWidgets('with an infinite width the whole top 48 dp calls onTap',
        (tester) async {
      var taps = 0;
      await pumpArea(
        tester,
        onTap: () => taps++,
        tapAreaWidth: double.infinity,
      );

      await tester.tapAt(areaPoint(tester, 2, 40));
      await tester.tapAt(areaPoint(tester, 298, 40));

      expect(taps, 2);
    });

    testWidgets('a button under the area keeps its tap', (tester) async {
      var handleTaps = 0;
      var buttonTaps = 0;
      await pumpArea(
        tester,
        onTap: () => handleTaps++,
        onButton: () => buttonTaps++,
      );

      await tester.tapAt(areaPoint(tester, 150, 40));

      expect(buttonTaps, 1);
      expect(handleTaps, 0);
    });

    testWidgets('a vertical drag in the area calls onVerticalDragEnd',
        (tester) async {
      var drags = 0;
      await pumpArea(tester, onDragEnd: (_) => drags++);

      await tester.dragFrom(areaPoint(tester, 150, 40), const Offset(0, 80));

      expect(drags, 1);
    });

    testWidgets('a short child still gets a 48 dp high tap area',
        (tester) async {
      var taps = 0;
      await pumpArea(tester, onTap: () => taps++, contentHeight: 0);

      expect(tester.getSize(find.byType(CoreDragHandleArea)).height,
          CoreDragHandleArea.minTapTargetSize);
      await tester.tapAt(areaPoint(tester, 150, 47));
      expect(taps, 1);
    });
  });
}
