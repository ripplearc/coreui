import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

class _Android14TextScalerAt200 extends TextScaler {
  const _Android14TextScalerAt200();

  @override
  double scale(double fontSize) => switch (fontSize) {
        14 => 26,
        20 => 34,
        _ => fontSize * 2,
      };

  @override
  double get textScaleFactor => 2;
}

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

  // The four notes of the Preview's Quantities level (storyboard CUJ 7,
  // Sub-flow E, screen 2).
  const percentNote = 'Judy gets no prices or markup here. Your 15% '
      'markup is still saved.';
  const amountNote = r'Judy gets no prices or markup here. Your $500.00 '
      'markup is still saved.';
  const noMarkupNote = 'Judy gets no prices here.';

  // The test font's letters are much wider than Roboto's, so a 600 dp box
  // keeps the shortest note on one line and a 664 dp box puts the % note on
  // two. Each test that uses them checks the line count first.
  const oneLineWidth = 600.0;
  const twoLineWidth = 664.0;

  Future<void> pumpInfo(
    WidgetTester tester, {
    String message = percentNote,
    ThemeData? theme,
    double width = 380,
    double textScale = 1,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return tester.pumpWidget(
      buildTestApp(
        Directionality(
          textDirection: textDirection,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: SizedBox(
              width: width,
              child: CoreAlertNote(
                message: message,
                variant: CoreAlertNoteVariant.info,
              ),
            ),
          ),
        ),
        theme: theme ?? CoreTheme.light(),
      ),
    );
  }

  Rect boxRect(WidgetTester tester) =>
      tester.getRect(find.byKey(CoreAlertNote.boxKey));

  Rect iconRect(WidgetTester tester) =>
      tester.getRect(find.byKey(CoreAlertNote.iconKey));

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

    testWidgets('warning draws no icon', (tester) async {
      await pumpNote(tester);

      expect(find.byKey(CoreAlertNote.iconKey), findsNothing);
    });
  });

  group('CoreAlertNote – info', () {
    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets(
          'draws the blue fill, no border, 8 dp corners and dark text '
          'in $name', (tester) async {
        await pumpInfo(tester, theme: theme);
        final colors = theme.coreColors;

        final decoration = decorationOf(tester);
        expect(decoration.color, colors.backgroundBlueLight);
        expect(decoration.border, isNull);
        expect(
          decoration.borderRadius,
          BorderRadius.circular(CoreRadius.radius8),
        );
        expect(
          tester.widget<Text>(find.text(percentNote)).style,
          isA<TextStyle>().having((s) => s.color, 'color', colors.textDark),
        );
      });

      testWidgets('draws the 20 dp info icon in iconDark in $name',
          (tester) async {
        await pumpInfo(tester, theme: theme);
        final icon = tester.widget<CoreIconWidget>(
          find.byKey(CoreAlertNote.iconKey),
        );

        expect(icon.icon, CoreIcons.info);
        expect(icon.size, CoreIconSize.size20);
        expect(icon.color, theme.coreColors.iconDark);
        expect(iconRect(tester).size, const Size.square(CoreIconSize.size20));
      });
    }

    testWidgets('sets the message in bodyMediumRegular', (tester) async {
      await pumpInfo(tester);
      final bodyMedium = CoreTheme.light().coreTypography.bodyMediumRegular;

      expect(
        tester.widget<Text>(find.text(percentNote)).style,
        isA<TextStyle>()
            .having((s) => s.fontSize, 'fontSize', bodyMedium.fontSize)
            .having((s) => s.height, 'height', bodyMedium.height)
            .having((s) => s.fontWeight, 'fontWeight', bodyMedium.fontWeight),
      );
    });

    testWidgets(
        'puts the icon 16 dp in and 12 dp down, and the message 12 dp '
        'after it with 12 dp above and below', (tester) async {
      await pumpInfo(tester);
      final box = boxRect(tester);
      final icon = iconRect(tester);
      final text = tester.getRect(find.text(percentNote));

      expect(icon.left - box.left, CoreSpacing.space4);
      expect(icon.top - box.top, CoreSpacing.space3);
      expect(text.left - icon.right, CoreSpacing.space3);
      expect(text.top - box.top, CoreSpacing.space3);
      expect(box.bottom - text.bottom, CoreSpacing.space3);
      expect(box.right - text.right, greaterThanOrEqualTo(CoreSpacing.space4));
    });

    testWidgets('a one-line note is 44 dp high at text size 1.0',
        (tester) async {
      await pumpInfo(tester, message: noMarkupNote, width: oneLineWidth);

      expect(
        tester.getSize(find.text(noMarkupNote)).height,
        moreOrLessEquals(20),
      );
      expect(boxRect(tester).height, moreOrLessEquals(44));
    });

    testWidgets(
        'a two-line note is 64 dp high at text size 1.0, as in frame '
        'cuj8-f6b', (tester) async {
      await pumpInfo(tester, width: twoLineWidth);

      expect(
        tester.getSize(find.text(percentNote)).height,
        moreOrLessEquals(40),
      );
      expect(boxRect(tester).height, moreOrLessEquals(64));
    });

    testWidgets('centres the icon on the first line at text size 2.0',
        (tester) async {
      await pumpInfo(tester, width: 320, textScale: 2);
      final icon = iconRect(tester);
      final text = tester.getRect(find.text(percentNote));

      expect(tester.takeException(), isNull);
      expect(icon.size, const Size.square(CoreIconSize.size20));
      expect(icon.center.dy, moreOrLessEquals(text.top + 20));
    });

    testWidgets('keeps a 20 dp icon at the top of the line at text size 0.85',
        (tester) async {
      await pumpInfo(tester, textScale: 0.85);
      final icon = iconRect(tester);
      final text = tester.getRect(find.text(percentNote));

      expect(tester.takeException(), isNull);
      expect(icon.size, const Size.square(CoreIconSize.size20));
      expect(icon.top, text.top);
    });

    testWidgets(
        'centres the icon on the first line when big text grows less than '
        'small text, as on Android 14', (tester) async {
      // Android 14 at 200 %: 14 sp is 26 dp and 20 sp is 34 dp
      // (FontScaleConverterFactory), so the line is 26 × 20/14 dp. A 760 dp
      // box keeps the shortest note on one line in the test font.
      await tester.pumpWidget(
        buildTestApp(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const _Android14TextScalerAt200()),
              child: const SizedBox(
                width: 760,
                child: CoreAlertNote(
                  message: noMarkupNote,
                  variant: CoreAlertNoteVariant.info,
                ),
              ),
            ),
          ),
          theme: CoreTheme.light(),
        ),
      );
      final text = tester.getRect(find.text(noMarkupNote));
      const firstLine = 26 * 20 / 14;

      expect(text.height, moreOrLessEquals(firstLine, epsilon: 0.5));
      expect(
        iconRect(tester).center.dy,
        moreOrLessEquals(text.top + firstLine / 2, epsilon: 0.5),
      );
    });

    testWidgets('wraps and grows at 200 % text on 320 dp without overflow',
        (tester) async {
      await pumpInfo(tester, width: 320);
      final oneScaleHeight = boxRect(tester).height;

      await pumpInfo(tester, width: 320, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(boxRect(tester).height, greaterThan(oneScaleHeight));
      expect(boxRect(tester).width, 320);
    });

    testWidgets('mirrors in right-to-left text', (tester) async {
      await pumpInfo(tester, textDirection: TextDirection.rtl);
      final box = boxRect(tester);
      final icon = iconRect(tester);
      final text = tester.getRect(find.text(percentNote));

      expect(box.right - icon.right, CoreSpacing.space4);
      expect(icon.left - text.right, CoreSpacing.space3);
    });

    testWidgets('is read as the message alone, not a button or a live region',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInfo(tester);

      expect(
        tester.getSemantics(find.byType(CoreAlertNote)),
        matchesSemantics(label: percentNote),
      );
      handle.dispose();
    });

    testWidgets(
        'shows the new message and height when the message '
        'changes', (tester) async {
      await pumpInfo(tester, message: noMarkupNote, width: oneLineWidth);
      expect(boxRect(tester).height, moreOrLessEquals(44));

      await pumpInfo(tester, message: amountNote, width: oneLineWidth);

      expect(find.text(noMarkupNote), findsNothing);
      expect(find.text(amountNote), findsOneWidget);
      expect(
        boxRect(tester).height,
        moreOrLessEquals(
          tester.getSize(find.text(amountNote)).height + 2 * CoreSpacing.space3,
        ),
      );
      expect(boxRect(tester).height, greaterThan(44));
    });
  });

  testWidgets('switching the variant redraws the icon and the border',
      (tester) async {
    Future<void> pumpVariant(CoreAlertNoteVariant variant) {
      return tester.pumpWidget(
        buildTestApp(
          SizedBox(
            width: 372,
            child: CoreAlertNote(message: message, variant: variant),
          ),
          theme: CoreTheme.light(),
        ),
      );
    }

    await pumpVariant(CoreAlertNoteVariant.warning);
    expect(find.byKey(CoreAlertNote.iconKey), findsNothing);
    expect(decorationOf(tester).border, isNotNull);

    await pumpVariant(CoreAlertNoteVariant.info);
    expect(find.byKey(CoreAlertNote.iconKey), findsOneWidget);
    expect(decorationOf(tester).border, isNull);

    await pumpVariant(CoreAlertNoteVariant.warning);
    expect(find.byKey(CoreAlertNote.iconKey), findsNothing);
    expect(decorationOf(tester).border, isNotNull);
  });

  for (final variant in CoreAlertNoteVariant.values) {
    testWidgets(
        '${variant.name} draws its message in the theme style with no '
        'Material above it', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Center(
            child: SizedBox(
              width: 372,
              child: CoreAlertNote(message: message, variant: variant),
            ),
          ),
        ),
      );

      expect(
        tester.renderObject<RenderParagraph>(find.text(message)).text.style,
        isA<TextStyle>()
            .having(
              (s) => s.decoration,
              'decoration',
              isNot(TextDecoration.underline),
            )
            .having(
              (s) => s.decorationStyle,
              'decorationStyle',
              isNot(TextDecorationStyle.double),
            ),
      );
    });
  }
}
