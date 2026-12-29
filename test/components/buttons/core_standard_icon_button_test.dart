import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  const buttonKey = Key('history_button');
  final light = CoreTheme.light().coreColors;

  final pressedLayer = find.byKey(CoreStandardIconButton.pressedLayerKey);

  Widget buildButton({
    VoidCallback? onTap,
    FocusNode? focusNode,
    ThemeData? theme,
  }) {
    return buildTestApp(
      CoreStandardIconButton(
        key: buttonKey,
        icon: CoreIcons.history,
        onTap: onTap,
        semanticLabel: 'History',
        focusNode: focusNode,
      ),
      theme: theme ?? CoreTheme.light(),
    );
  }

  CoreIconWidget iconOf(WidgetTester tester) =>
      tester.widget<CoreIconWidget>(find.byType(CoreIconWidget));

  group('CoreStandardIconButton', () {
    testWidgets('draws the icon at 24 dp in iconDark', (tester) async {
      await tester.pumpWidget(buildButton(onTap: () {}));

      expect(iconOf(tester).icon, CoreIcons.history);
      expect(iconOf(tester).size, CoreIconSize.size24);
      expect(iconOf(tester).color, light.iconDark);
      expect(find.byKey(CoreStandardIconButton.focusRingKey), findsNothing);
      expect(pressedLayer, findsNothing);
    });

    testWidgets('is a 48 dp square, and a tap in its corner counts',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(buildButton(onTap: () => taps++));

      expect(tester.getSize(find.byKey(buttonKey)), const Size.square(48));
      final topLeft = tester.getTopLeft(find.byKey(buttonKey));
      await tester.tapAt(topLeft + const Offset(1, 1));
      expect(taps, 1);

      await tester.tapAt(topLeft - const Offset(1, 1));
      expect(taps, 1);
    });

    for (final (theme, layerColor) in [
      (CoreTheme.light(), light.backgroundDarkGray),
      (CoreTheme.dark(), CoreTheme.dark().coreColors.textHeadline),
    ]) {
      testWidgets(
          'a press lays a round 8% layer behind an iconDark icon until it '
          'ends, ${theme.brightness.name}', (tester) async {
        var taps = 0;
        await tester.pumpWidget(buildButton(onTap: () => taps++, theme: theme));

        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(buttonKey)),
        );
        await tester.pump(kPressTimeout);
        expect(iconOf(tester).color, theme.coreColors.iconDark);
        expect(
          tester.getRect(pressedLayer),
          tester.getRect(find.byKey(buttonKey)),
        );
        expect(
          tester
              .widget<DecoratedBox>(
                find.descendant(
                  of: pressedLayer,
                  matching: find.byType(DecoratedBox),
                ),
              )
              .decoration,
          BoxDecoration(
            shape: BoxShape.circle,
            color: layerColor.withValues(alpha: 0.08),
          ),
        );

        await gesture.up();
        await tester.pump();
        expect(pressedLayer, findsNothing);
        expect(taps, 1);
      });
    }

    testWidgets('a press that slides away is not a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(buildButton(onTap: () => taps++));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(buttonKey)),
      );
      await tester.pump(kPressTimeout);
      await gesture.moveBy(const Offset(0, 200));
      await gesture.up();
      await tester.pump();

      expect(taps, 0);
      expect(pressedLayer, findsNothing);
    });

    testWidgets(
        'with no onTap it is textDisable, takes no focus and reads '
        'as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(buildButton(focusNode: focusNode));

      expect(iconOf(tester).color, light.textDisable);
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      expect(
        tester.getSemantics(find.bySemanticsLabel('History')),
        isSemantics(
          label: 'History',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets(
        'disabled in the middle of a press, it is not pressed when it '
        'comes back', (tester) async {
      await tester.pumpWidget(buildButton(onTap: () {}));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(buttonKey)),
      );
      await tester.pump(kPressTimeout);

      await tester.pumpWidget(buildButton());
      expect(iconOf(tester).color, light.textDisable);
      expect(pressedLayer, findsNothing);
      await tester.pumpWidget(buildButton(onTap: () {}));
      expect(iconOf(tester).color, light.iconDark);
      expect(pressedLayer, findsNothing);
      await gesture.up();
    });

    testWidgets(
        'keyboard focus draws the ring inside the square and Enter '
        'taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(buildButton(onTap: () => taps++));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(
        tester.getRect(find.byKey(CoreStandardIconButton.focusRingKey)),
        tester.getRect(find.byKey(buttonKey)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 1);
    });

    testWidgets('Enter in a browser taps too', (tester) async {
      var taps = 0;
      await tester.pumpWidget(buildButton(onTap: () => taps++));

      Actions.invoke(
        tester.element(find.byType(CoreIconWidget)),
        const ButtonActivateIntent(),
      );

      expect(taps, 1);
    });

    testWidgets('focus moved to it after a touch draws no ring',
        (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(buildButton(onTap: () {}, focusNode: focusNode));
      await tester.tap(find.byKey(buttonKey));

      focusNode.requestFocus();
      await tester.pump();

      expect(focusNode.hasFocus, isTrue);
      expect(find.byKey(CoreStandardIconButton.focusRingKey), findsNothing);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('a long press and a mouse over it show the name',
        (tester) async {
      await tester.pumpWidget(buildButton(onTap: () {}));
      expect(find.text('History'), findsNothing);

      await tester.longPress(find.byKey(buttonKey));
      expect(find.text('History'), findsOneWidget);

      Tooltip.dismissAllToolTips();
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byKey(buttonKey)));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('reads as one enabled button named by semanticLabel',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildButton(onTap: () {}));

      expect(find.bySemanticsLabel('History'), findsOneWidget);
      expect(
        find.semantics.byPredicate((node) => node.tooltip == 'History'),
        findsNothing,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('History')),
        isSemantics(
          label: 'History',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    test('an empty name is refused', () {
      expect(
        () => CoreStandardIconButton(
          icon: CoreIcons.history,
          onTap: () {},
          semanticLabel: '',
        ),
        throwsAssertionError,
      );
    });
  });
}
