import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  const message = 'Not your own rates. Anything you pick is tagged Sample '
      'rate until you save it as your default.';

  Future<void> pumpNote(
    WidgetTester tester, {
    ThemeData? theme,
    double width = 372,
    double textScale = 1,
  }) {
    return tester.pumpWidget(
      buildTestApp(
        MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: SizedBox(
            width: width,
            child: const CoreAlertNote(message: message),
          ),
        ),
        theme: theme ?? CoreTheme.light(),
      ),
    );
  }

  BoxDecoration decorationOf(WidgetTester tester) =>
      tester.widget<DecoratedBox>(find.byKey(CoreAlertNote.boxKey)).decoration
          as BoxDecoration;

  group('CoreAlertNote', () {
    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets(
          'warning draws the orange fill, border and dark text in $name',
          (tester) async {
        await pumpNote(tester, theme: theme);
        final colors = theme.coreColors;

        final decoration = decorationOf(tester);
        expect(decoration.color, colors.backgroundOrangeLight);
        expect(decoration.border, Border.all(color: colors.lineOrange));
        expect(
          decoration.borderRadius,
          BorderRadius.circular(CoreRadius.radius12),
        );
        expect(
          tester.widget<Text>(find.text(message)).style!.color,
          colors.textDark,
        );
      });
    }

    testWidgets('sets the message in bodySmallRegular', (tester) async {
      await pumpNote(tester);
      final style = tester.widget<Text>(find.text(message)).style!;
      final bodySmall = CoreTheme.light().coreTypography.bodySmallRegular;

      expect(style.fontSize, bodySmall.fontSize);
      expect(style.height, bodySmall.height);
      expect(style.fontWeight, bodySmall.fontWeight);
    });

    testWidgets(
        'insets the message 16 dp at the sides and 12 dp top and '
        'bottom', (tester) async {
      await pumpNote(tester);
      final box = tester.getRect(find.byKey(CoreAlertNote.boxKey));
      final text = tester.getRect(find.text(message));

      expect(text.left - box.left, CoreSpacing.space4);
      expect(box.right - text.right, greaterThanOrEqualTo(CoreSpacing.space4));
      expect(text.top - box.top, CoreSpacing.space3);
      expect(box.bottom - text.bottom, CoreSpacing.space3);
    });

    testWidgets('fills the width its parent allows, even for a short message',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const SizedBox(
            width: 300,
            child: Column(
              children: [CoreAlertNote(message: 'One short line.')],
            ),
          ),
          theme: CoreTheme.light(),
        ),
      );

      expect(tester.getSize(find.byKey(CoreAlertNote.boxKey)).width, 300);
    });

    testWidgets('in a Row without Expanded it reports the unbounded width',
        (tester) async {
      final errors = <String>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError =
          (details) => errors.add(details.exceptionAsString());
      try {
        await tester.pumpWidget(
          buildTestApp(
            const Row(children: [CoreAlertNote(message: message)]),
            theme: CoreTheme.light(),
          ),
        );
      } finally {
        FlutterError.onError = previousOnError;
      }

      expect(errors, contains(contains('infinite width')));
    });

    testWidgets('in a Row inside Expanded it fills the rest of the row',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const SizedBox(
            width: 300,
            child: Row(
              children: [
                SizedBox(width: 100),
                Expanded(child: CoreAlertNote(message: 'One short line.')),
              ],
            ),
          ),
          theme: CoreTheme.light(),
        ),
      );

      expect(tester.getSize(find.byKey(CoreAlertNote.boxKey)).width, 200);
    });

    testWidgets('wraps and grows at 200 % text on 320 dp without overflow',
        (tester) async {
      await pumpNote(tester, width: 320);
      final oneScaleHeight =
          tester.getSize(find.byKey(CoreAlertNote.boxKey)).height;

      await pumpNote(tester, width: 320, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(CoreAlertNote.boxKey)).height,
        greaterThan(oneScaleHeight),
      );
    });

    testWidgets('is read in order as text, not a live region or a button',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpNote(tester);

      expect(
        tester.getSemantics(find.byType(CoreAlertNote)),
        matchesSemantics(label: message),
      );
      handle.dispose();
    });
  });
}
