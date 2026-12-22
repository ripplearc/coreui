import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  const label = 'Save as my default';
  const linkKey = Key('save_as_default_link');
  final colors = CoreTheme.light().coreColors;

  Future<void> pumpLink(
    WidgetTester tester, {
    VoidCallback? onPressed,
    double textScale = 1,
    double? width,
    String text = label,
  }) {
    Widget link = CoreTextLink(key: linkKey, label: text, onPressed: onPressed);
    if (width != null) link = SizedBox(width: width, child: link);
    return tester.pumpWidget(
      buildTestApp(
        MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: link,
        ),
        theme: CoreTheme.light(),
      ),
    );
  }

  Color labelColor(WidgetTester tester) =>
      tester.widget<Text>(find.text(label)).style!.color!;

  group('CoreTextLink', () {
    testWidgets('shows the label in the link colour', (tester) async {
      await pumpLink(tester, onPressed: () {});

      expect(find.text(label), findsOneWidget);
      expect(labelColor(tester), colors.textLink);
    });

    testWidgets('tapping the link twice calls onPressed twice', (tester) async {
      var taps = 0;
      await pumpLink(tester, onPressed: () => taps++);

      await tester.tap(find.byKey(linkKey));
      await tester.pump();
      await tester.tap(find.byKey(linkKey));
      await tester.pump();

      expect(taps, 2);
    });

    testWidgets('the label turns buttonPress while pressed and back on release',
        (tester) async {
      await pumpLink(tester, onPressed: () {});

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(linkKey)),
      );
      await tester.pump(kPressTimeout);
      expect(labelColor(tester), colors.buttonPress);

      await gesture.up();
      await tester.pump();
      expect(labelColor(tester), colors.textLink);
    });

    testWidgets('a disabled link shows textDisable and ignores taps',
        (tester) async {
      await pumpLink(tester);

      await tester.tap(find.byKey(linkKey), warnIfMissed: false);
      await tester.pump();

      expect(labelColor(tester), colors.textDisable);
    });

    testWidgets('Tab skips a disabled link and reaches an enabled one',
        (tester) async {
      await pumpLink(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.byKey(CoreTextLink.focusRingKey), findsNothing);

      await pumpLink(tester, onPressed: () {});
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.byKey(CoreTextLink.focusRingKey), findsOneWidget);
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.keyLabel} on the focused link calls onPressed',
          (tester) async {
        var taps = 0;
        await pumpLink(tester, onPressed: () => taps++);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        await tester.sendKeyEvent(key);
        await tester.pump();

        expect(taps, 1);
      });
    }

    testWidgets('link turns disabled and enabled again when onPressed changes',
        (tester) async {
      var taps = 0;
      await pumpLink(tester, onPressed: () => taps++);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(linkKey)),
      );
      await tester.pump(kPressTimeout);
      await pumpLink(tester);
      expect(labelColor(tester), colors.textDisable);
      await gesture.up();
      await tester.pump();

      await pumpLink(tester, onPressed: () => taps++);
      expect(labelColor(tester), colors.textLink);
      await tester.tap(find.byKey(linkKey));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('link tap box is at least 48 by 48', (tester) async {
      await pumpLink(tester, onPressed: () {}, text: 'Go');

      final size = tester.getSize(find.byKey(linkKey));
      expect(size.width, greaterThanOrEqualTo(CoreSpacing.space12));
      expect(size.height, CoreSpacing.space12);
    });

    testWidgets('tap just inside the 48 dp box calls onPressed, outside not',
        (tester) async {
      var taps = 0;
      await pumpLink(tester, onPressed: () => taps++);
      final box = tester.getRect(find.byKey(linkKey));

      await tester.tapAt(Offset(box.center.dx, box.top + 1));
      await tester.pump();
      expect(taps, 1);

      await tester.tapAt(Offset(box.center.dx, box.top - 2));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('link grows with large text and keeps a 48 dp minimum',
        (tester) async {
      await pumpLink(tester, onPressed: () {}, textScale: 2, width: 120);

      final box = tester.getRect(find.byKey(linkKey));
      final text = tester.getRect(find.text(label));
      expect(box.height, greaterThan(CoreSpacing.space12));
      expect(box.top, lessThanOrEqualTo(text.top));
      expect(box.bottom, greaterThanOrEqualTo(text.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a screen reader reads it as a button, disabled when null',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpLink(tester, onPressed: () {});
      expect(
        tester.getSemantics(find.byKey(linkKey)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );

      await pumpLink(tester);
      expect(
        tester.getSemantics(find.byKey(linkKey)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasEnabledState: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    for (final (name, text) in [
      ('an empty', ''),
      ('a whitespace-only', '   '),
    ]) {
      testWidgets('$name label fails an assert', (tester) async {
        await pumpLink(tester, onPressed: () {}, text: text);

        expect(tester.takeException(), isA<AssertionError>());
      });

      testWidgets('$name semanticsLabel fails an assert', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreTextLink(
              key: linkKey,
              label: label,
              semanticsLabel: text,
              onPressed: () {},
            ),
            theme: CoreTheme.light(),
          ),
        );

        expect(tester.takeException(), isA<AssertionError>());
      });
    }

    testWidgets('semanticsLabel replaces the label for a screen reader',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestApp(
          CoreTextLink(
            key: linkKey,
            label: label,
            semanticsLabel: 'Save 52 dollars per gallon as my default',
            onPressed: () {},
          ),
          theme: CoreTheme.light(),
        ),
      );

      expect(
        find.bySemanticsLabel('Save 52 dollars per gallon as my default'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(label), findsNothing);
      handle.dispose();
    });
  });
}
