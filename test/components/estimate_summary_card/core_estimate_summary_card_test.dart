import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/test_harness.dart';

ThemeData _withRoboto(ThemeData base) {
  return base.copyWith(
    textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
  );
}

void main() {
  setUpAll(() async {
    // Roboto, as on a phone and in the goldens: the totals row picks its
    // layout from the text widths, and in the test font every letter is a
    // full square, so the row would stack at text size 1.0.
    await loadFonts();
  });

  const cardKey = Key('card');

  CoreEstimateSummaryCard totalsCard({
    CoreEstimateSummaryCharge? extraCharge,
    String estimateName = 'Bedroom 2',
  }) {
    return CoreEstimateSummaryCard(
      key: cardKey,
      title: 'Adds to this estimate',
      lineTotal: r'$520.00',
      extraCharge: extraCharge,
      estimateName: estimateName,
      totalBeforeSuffix: r' total  $2,993.62 →',
      totalAfter: r'$3,513.62',
    );
  }

  const emptyCard = CoreEstimateSummaryCard.empty(
    key: cardKey,
    title: 'Adds to this estimate',
    note: 'Needs a rate before it can total',
  );

  // The global rect carries a FittedBox's scale and the render box's own size
  // does not, so the ratio is 1 only for text drawn at its full size.
  double drawnScale(WidgetTester tester, Finder text) =>
      tester.getRect(text).width / tester.getSize(text).width;

  Future<void> pump(
    WidgetTester tester,
    Widget card, {
    required ThemeData theme,
  }) {
    return tester.pumpWidget(
      buildTestApp(
        SizedBox(width: 372, child: card),
        theme: _withRoboto(theme),
      ),
    );
  }

  group('CoreEstimateSummaryCard – totals', () {
    testWidgets('shows the line total, the estimate and its total after',
        (tester) async {
      await pump(tester, totalsCard(), theme: CoreTheme.light());

      expect(find.text('Adds to this estimate'), findsOneWidget);
      expect(find.text(r'$520.00'), findsOneWidget);
      expect(find.text('Bedroom 2'), findsOneWidget);
      expect(find.text(r' total  $2,993.62 →'), findsOneWidget);
      expect(find.text(r'$3,513.62'), findsOneWidget);
      expect(find.text(CoreEstimateSummaryCard.emptyAmount), findsNothing);
    });

    testWidgets('is 125 tall without an extra charge, as in Figma',
        (tester) async {
      await pump(tester, totalsCard(), theme: CoreTheme.light());

      expect(tester.getSize(find.byKey(cardKey)).height, 125);
    });

    testWidgets('shows the extra charge in its own row under the amount',
        (tester) async {
      await pump(
        tester,
        totalsCard(
          extraCharge: const CoreEstimateSummaryCharge(
            label: 'incl. delivery',
            amount: r'+$85.00',
          ),
        ),
        theme: CoreTheme.light(),
      );

      expect(find.text('incl. delivery'), findsOneWidget);
      expect(find.text(r'+$85.00'), findsOneWidget);
      expect(tester.getSize(find.byKey(cardKey)).height, 125 + 1 + 18);
      expect(
        tester.getTopLeft(find.text('incl. delivery')).dy,
        greaterThan(tester.getBottomLeft(find.text(r'$520.00')).dy),
      );
    });

    testWidgets(
        'with a charge is 144 dp, the divider 99 dp and the charge text 73 dp '
        'from the top, as in the storyboard Verify frame', (tester) async {
      await pump(
        tester,
        totalsCard(
          extraCharge: const CoreEstimateSummaryCharge(
            label: 'incl. 10% waste',
            amount: r'+$15.60',
          ),
        ),
        theme: CoreTheme.light(),
      );

      final cardTop = tester.getTopLeft(find.byKey(cardKey)).dy;
      expect(tester.getSize(find.byKey(cardKey)).height, 144);
      expect(tester.getTopLeft(find.byType(CoreDivider)).dy - cardTop, 99);
      expect(
        tester.getTopLeft(find.text('incl. 10% waste')).dy - cardTop,
        73,
      );
      expect(
        tester.getTopLeft(find.byType(CoreDivider)).dy -
            tester.getBottomLeft(find.text('incl. 10% waste')).dy,
        10,
      );
    });

    for (final textScale in [0.8, 2.0]) {
      testWidgets(
          'at text size $textScale the charge text keeps 3 dp above it and '
          '10 dp to the divider, and the totals row at least 24 dp',
          (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
              child: SizedBox(
                width: 372,
                child: totalsCard(
                  extraCharge: const CoreEstimateSummaryCharge(
                    label: 'incl. delivery',
                    amount: r'+$85.00',
                  ),
                ),
              ),
            ),
            theme: CoreTheme.light(),
          ),
        );

        final chargeRect = tester.getRect(find.text('incl. delivery'));
        final dividerRect = tester.getRect(find.byType(CoreDivider));
        final cardBottom = tester.getBottomLeft(find.byKey(cardKey)).dy;
        final titleRect = tester.getRect(find.text('Adds to this estimate'));
        final amountRect = tester.getRect(find.text(r'$520.00'));
        final amountSlotBottom = titleRect.bottom +
            1 +
            (amountRect.height > 40 ? amountRect.height : 40);
        // Each row sits under the card's 1 dp gap; the charge row adds 2 dp.
        expect(chargeRect.top - amountSlotBottom, 1 + 2);
        expect(dividerRect.top - chargeRect.bottom, 1 + 9);
        expect(
          cardBottom - dividerRect.bottom,
          greaterThanOrEqualTo(7 + 1 + 24 + 12),
        );
        expect(
          chargeRect.height,
          tester
              .renderObject<RenderParagraph>(find.text('incl. delivery'))
              .getMaxIntrinsicHeight(chargeRect.width),
        );
      });
    }

    testWidgets(
        'a long charge label wraps onto a second line, with its amount on the '
        'first, as in the storyboard Verify card', (tester) async {
      const label =
          'incl. delivery to the north site, a crane for two hours and a skip';
      await pump(
        tester,
        totalsCard(
          extraCharge: const CoreEstimateSummaryCharge(
            label: label,
            amount: r'+$85.00',
          ),
        ),
        theme: CoreTheme.light(),
      );

      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      final labelRect = tester.getRect(find.text(label));
      final amountRect = tester.getRect(find.text(r'+$85.00'));
      // So the test needs a wrap: on one line the label is wider than its room.
      expect(
        paragraph.getMaxIntrinsicWidth(double.infinity),
        greaterThan(labelRect.width),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(labelRect.height, greaterThanOrEqualTo(2 * 16));
      expect(amountRect.top, labelRect.top);
      expect(tester.getTopRight(find.byKey(cardKey)).dx - amountRect.right, 15);
    });

    for (final textScale in [1.5, 2.0]) {
      testWidgets(
          'at text size $textScale "incl. 10% waste" wraps instead of being '
          'cut, with its amount on the first line', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
              child: SizedBox(
                width: 372,
                child: totalsCard(
                  extraCharge: const CoreEstimateSummaryCharge(
                    label: 'incl. 10% waste',
                    amount: r'+$15.60',
                  ),
                ),
              ),
            ),
            theme: CoreTheme.light(),
          ),
        );

        final labelRect = tester.getRect(find.text('incl. 10% waste'));
        expect(
          tester
              .renderObject<RenderParagraph>(find.text('incl. 10% waste'))
              .didExceedMaxLines,
          isFalse,
        );
        expect(labelRect.height, greaterThanOrEqualTo(2 * 16 * textScale));
        expect(tester.getTopLeft(find.text(r'+$15.60')).dy, labelRect.top);
      });
    }

    testWidgets('puts the new total at the right edge, inside the padding',
        (tester) async {
      await pump(tester, totalsCard(), theme: CoreTheme.light());

      expect(
        tester.getTopRight(find.text(r'$3,513.62')).dx,
        tester.getTopRight(find.byKey(cardKey)).dx - 15,
      );
    });

    testWidgets('ellipsises a long estimate name and keeps both totals whole',
        (tester) async {
      const name = 'Primary bedroom and walk-in closet suite';
      const suffix = r' total  $2,993.62 →';
      Size suffixSize() => tester.getSize(
            find.ancestor(
              of: find.text(suffix),
              matching: find.byType(FittedBox),
            ),
          );
      await pump(tester, totalsCard(), theme: CoreTheme.light());
      final shortNameSuffixWidth = suffixSize().width;
      await pump(
        tester,
        totalsCard(estimateName: name),
        theme: CoreTheme.light(),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.widget<Text>(find.text(name)).overflow,
        TextOverflow.ellipsis,
      );
      final cardRight = tester.getTopRight(find.byKey(cardKey)).dx - 15;
      expect(
        tester.getTopRight(find.text(r' total  $2,993.62 →')).dx,
        lessThan(tester.getTopLeft(find.text(r'$3,513.62')).dx),
      );
      expect(tester.getTopRight(find.text(r'$3,513.62')).dx, cardRight);
      expect(suffixSize().width, shortNameSuffixWidth);
      expect(
        suffixSize().width,
        greaterThan(tester.getSize(find.text(suffix)).width / 2),
      );
    });

    testWidgets(
        'on a narrow card the amount shrinks to one line and the totals '
        'stack at full size', (tester) async {
      // Pumped directly: pump() would force the card back to 372 wide.
      await tester.pumpWidget(
        buildTestApp(
          const SizedBox(
            width: 200,
            child: CoreEstimateSummaryCard(
              key: cardKey,
              title: 'Adds to this estimate',
              lineTotal: r'$1,234,567.89',
              estimateName: 'Bedroom 2',
              totalBeforeSuffix: r' total  $9,876,543.21 →',
              totalAfter: r'$11,111,111.10',
            ),
          ),
          theme: _withRoboto(CoreTheme.light()),
        ),
      );

      expect(tester.getSize(find.byKey(cardKey)).width, 200);
      expect(tester.takeException(), isNull);
      final contentRight = tester.getTopRight(find.byKey(cardKey)).dx - 15;
      final amount = tester.getRect(find.text(r'$1,234,567.89'));
      // Scaled down to one line; a wrapped amount would fill its 40 dp slot.
      expect(amount.height, lessThan(40));
      expect(amount.right, lessThanOrEqualTo(contentRight));
      final before = find.text(r'Bedroom 2 total  $9,876,543.21 →');
      final after = find.text(r'$11,111,111.10');
      expect(drawnScale(tester, before), closeTo(1, 0.001));
      expect(drawnScale(tester, after), closeTo(1, 0.001));
      expect(tester.getTopRight(after).dx, closeTo(contentRight, 0.01));
      expect(
        tester.getTopLeft(after).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(before).dy),
      );
    });

    testWidgets('draws the amount at 32/40 with -0.32 letter spacing',
        (tester) async {
      await pump(tester, totalsCard(), theme: CoreTheme.light());

      final style = tester.widget<Text>(find.text(r'$520.00')).style!;
      expect(style.fontSize, 32);
      expect(style.letterSpacing, -0.32);
    });

    testWidgets('gives every text its full height at 200 % text size',
        (tester) async {
      await pump(
        tester,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: totalsCard(
            extraCharge: const CoreEstimateSummaryCharge(
              label: 'incl. delivery',
              amount: r'+$85.00',
            ),
          ),
        ),
        theme: CoreTheme.light(),
      );

      final paragraphs = tester.renderObjectList<RenderParagraph>(
        find.descendant(of: find.byKey(cardKey), matching: find.byType(Text)),
      );
      expect(paragraphs, isNotEmpty);
      for (final paragraph in paragraphs) {
        expect(
          paragraph.size.height,
          greaterThanOrEqualTo(
            paragraph.getMaxIntrinsicHeight(paragraph.size.width),
          ),
          reason: paragraph.text.toPlainText(),
        );
      }
    });
  });

  group('CoreEstimateSummaryCard.empty', () {
    testWidgets('shows a dash and the note in place of the numbers',
        (tester) async {
      await pump(tester, emptyCard, theme: CoreTheme.light());

      expect(find.text(CoreEstimateSummaryCard.emptyAmount), findsOneWidget);
      expect(find.text('Needs a rate before it can total'), findsOneWidget);
      expect(find.text(r' total  $2,993.62 →'), findsNothing);
      expect(find.byType(CoreDivider), findsOneWidget);
    });

    testWidgets('centres the dash in the 40 px amount space', (tester) async {
      await pump(tester, emptyCard, theme: CoreTheme.light());

      final dashCentre =
          tester.getCenter(find.text(CoreEstimateSummaryCard.emptyAmount)).dy;
      expect(
        dashCentre - tester.getTopLeft(find.byKey(cardKey)).dy,
        closeTo(50, 1),
      );
    });

    testWidgets('is as tall as the storyboard frame: four parts, no totals row',
        (tester) async {
      // Short enough to stay on one line in the test font.
      await pump(
        tester,
        const CoreEstimateSummaryCard.empty(
          key: cardKey,
          title: 'Adds to',
          note: 'Needs a rate',
        ),
        theme: CoreTheme.light(),
      );

      // 13 + 16 + 1 + 40 + 1 + 17 + 1 + 16 + 12: the note is one 16 dp line.
      expect(tester.getSize(find.byKey(cardKey)).height, 117);
    });
  });

  group('CoreEstimateSummaryCard – theme', () {
    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets('$name: blue fill, lineBlue rule, textBody before row',
          (tester) async {
        await pump(tester, totalsCard(), theme: theme);
        final colors = theme.coreColors;

        final box = tester.widget<DecoratedBox>(
          find.ancestor(
            of: find.text('Adds to this estimate'),
            matching: find.byType(DecoratedBox),
          ),
        );
        final decoration = box.decoration as BoxDecoration;
        expect(decoration.color, colors.backgroundBlueLight);
        expect(decoration.borderRadius, BorderRadius.circular(14));
        expect(
          tester.widget<CoreDivider>(find.byType(CoreDivider)).color,
          colors.lineBlue,
        );
        expect(
          tester.widget<Text>(find.text('Bedroom 2')).style!.color,
          colors.textBody,
        );
      });
    }

    for (final (name, card) in [
      (
        'totals card',
        totalsCard(
          extraCharge: const CoreEstimateSummaryCharge(
            label: 'incl. 10% waste',
            amount: r'+$15.60',
          ),
        ),
      ),
      ('empty card', emptyCard),
    ]) {
      testWidgets(
          'with no Material above it, every text on the $name draws as it '
          'does on a Scaffold, not in the fallback style', (tester) async {
        final theme = CoreTheme.light();
        Map<String, TextStyle> drawnStyles() => {
              for (final text in tester.widgetList<RichText>(
                find.descendant(
                  of: find.byKey(cardKey),
                  matching: find.byType(RichText),
                ),
              ))
                text.text.toPlainText(): text.text.style!,
            };

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Center(child: SizedBox(width: 372, child: card)),
          ),
        );
        final withoutMaterial = drawnStyles();
        await tester.pumpWidget(
          buildTestApp(SizedBox(width: 372, child: card), theme: theme),
        );
        final onScaffold = drawnStyles();

        expect(withoutMaterial, isNotEmpty);
        expect(
          withoutMaterial.values.map((style) => style.decorationStyle),
          everyElement(isNot(TextDecorationStyle.double)),
        );
        expect(withoutMaterial, onScaffold);
      });
    }
  });

  group('CoreEstimateSummaryCard – large text', () {
    const name = 'Bedroom 2';
    const longName = 'Primary bedroom with the walk-in closet, the ensuite '
        'bathroom and the upstairs hall';
    String suffixFor(String totalBefore) => ' total  $totalBefore →';

    // The card as a cost sheet shows it: the phone's width less the sheet's
    // 20 dp page margins, at the phone's own text size.
    Future<void> pumpOnPhone(
      WidgetTester tester, {
      required double textSize,
      double phoneWidth = 320,
      String estimateName = name,
      String totalBefore = r'$1,238.02',
      String totalAfter = r'$1,606.77',
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      tester.view.physicalSize = Size(phoneWidth * 2, 1800);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = textSize;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        buildTestApp(
          Directionality(
            textDirection: textDirection,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CoreSpacing.space5,
              ),
              child: CoreEstimateSummaryCard(
                key: cardKey,
                title: 'Adds to this estimate',
                lineTotal: r'$368.75',
                estimateName: estimateName,
                totalBeforeSuffix: suffixFor(totalBefore),
                totalAfter: totalAfter,
              ),
            ),
          ),
          theme: _withRoboto(CoreTheme.light()),
        ),
      );
    }

    Future<void> pumpAtContentWidth(
      WidgetTester tester,
      double contentWidth, {
      required String totalBeforeSuffix,
      required String totalAfter,
    }) {
      return tester.pumpWidget(
        buildTestApp(
          SizedBox(
            width: contentWidth + 30,
            child: CoreEstimateSummaryCard(
              key: cardKey,
              title: 'Adds to this estimate',
              lineTotal: r'$1.00',
              estimateName: name,
              totalBeforeSuffix: totalBeforeSuffix,
              totalAfter: totalAfter,
            ),
          ),
          theme: _withRoboto(CoreTheme.light()),
        ),
      );
    }

    double firstFourLettersWidth(WidgetTester tester, Finder nameText) {
      final paragraph = tester.renderObject<RenderParagraph>(nameText);
      final shown = paragraph.text.toPlainText();
      return TextPainter.computeMaxIntrinsicWidth(
        text: TextSpan(
          text: '${shown.substring(0, 4)}…',
          style: paragraph.text.style,
        ),
        textDirection: paragraph.textDirection,
        textScaler: paragraph.textScaler,
      );
    }

    void expectReadableTotals(
      WidgetTester tester, {
      required String estimateName,
      required String totalBefore,
      required String totalAfter,
      required String reason,
    }) {
      expect(tester.takeException(), isNull, reason: reason);
      final suffix = suffixFor(totalBefore);
      final stacked = find.text('$estimateName$suffix');
      if (stacked.evaluate().isNotEmpty) {
        final paragraph = tester.renderObject<RenderParagraph>(stacked);
        expect(paragraph.didExceedMaxLines, isFalse, reason: reason);
        expect(drawnScale(tester, stacked), closeTo(1, 0.001), reason: reason);
      } else {
        final nameText = find.text(estimateName);
        expect(nameText, findsOneWidget, reason: reason);
        expect(
          drawnScale(tester, find.text(suffix)),
          closeTo(1, 0.001),
          reason: reason,
        );
        if (tester.renderObject<RenderParagraph>(nameText).didExceedMaxLines) {
          expect(
            tester.getSize(nameText).width,
            greaterThanOrEqualTo(firstFourLettersWidth(tester, nameText)),
            reason: reason,
          );
        }
      }
      final after = find.text(totalAfter);
      final contentWidth = tester.getSize(find.byKey(cardKey)).width - 30;
      if (tester.getSize(after).width <= contentWidth) {
        expect(drawnScale(tester, after), closeTo(1, 0.001), reason: reason);
      } else {
        expect(
          tester.getRect(after).width,
          closeTo(contentWidth, 0.01),
          reason: reason,
        );
      }
    }

    testWidgets(
        'at text size 2.0 on a 320 dp phone the name and the total before '
        'wrap above the new total', (tester) async {
      await pumpOnPhone(tester, textSize: 2);

      final card = tester.getRect(find.byKey(cardKey));
      final before = find.text(r'Bedroom 2 total  $1,238.02 →');
      final after = find.text(r'$1,606.77');
      expect(before, findsOneWidget);
      expect(find.text(name), findsNothing);
      final paragraph = tester.renderObject<RenderParagraph>(before);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.textScaler.scale(12), 24);
      expect(
          tester.renderObject<RenderParagraph>(after).textScaler.scale(16), 32);
      expect(drawnScale(tester, before), closeTo(1, 0.001));
      expect(drawnScale(tester, after), closeTo(1, 0.001));
      expect(tester.getRect(before).left, closeTo(card.left + 15, 0.01));
      expect(tester.getRect(after).right, closeTo(card.right - 15, 0.01));
      expect(
        tester.getRect(after).top,
        greaterThanOrEqualTo(tester.getRect(before).bottom),
      );
    });

    testWidgets(
        'at text size 1.0 the totals stay on one line on a 320 and a 412 dp '
        'phone', (tester) async {
      for (final phoneWidth in [320.0, 412.0]) {
        await pumpOnPhone(tester, textSize: 1, phoneWidth: phoneWidth);

        final nameText = find.text(name);
        final before = find.text(suffixFor(r'$1,238.02'));
        final after = find.text(r'$1,606.77');
        expect(nameText, findsOneWidget, reason: '$phoneWidth dp');
        expect(
          tester.renderObject<RenderParagraph>(nameText).didExceedMaxLines,
          isFalse,
          reason: '$phoneWidth dp',
        );
        expect(drawnScale(tester, before), closeTo(1, 0.001));
        expect(drawnScale(tester, after), closeTo(1, 0.001));
        final middle = tester.getCenter(after).dy;
        expect(tester.getCenter(nameText).dy, closeTo(middle, 0.5));
        expect(tester.getCenter(before).dy, closeTo(middle, 0.5));
        expect(tester.getSize(find.byKey(cardKey)).height, 125);
      }
    });

    testWidgets(
        'every total keeps its full size unless it is wider than the row, '
        'and the name shows whole or its first 4 letters, at every width and '
        'text size', (tester) async {
      const totals = [
        (r'$1,238.02', r'$1,606.77'),
        (r'$12,345.67', r'$12,714.42'),
        (r'$123,456.78', r'$123,825.53'),
        (r'$1,234,567.89', r'$1,234,936.64'),
        (r'$0.00', r'$123,456,789.01'),
        ('—', '—'),
      ];
      var stackedCases = 0;
      var oneLineCases = 0;
      for (final phoneWidth in [320.0, 360.0, 393.0, 412.0]) {
        for (final textSize in [1.0, 1.3, 1.5, 2.0]) {
          for (final estimateName in [name, longName, '']) {
            for (final (totalBefore, totalAfter) in totals) {
              await pumpOnPhone(
                tester,
                textSize: textSize,
                phoneWidth: phoneWidth,
                estimateName: estimateName,
                totalBefore: totalBefore,
                totalAfter: totalAfter,
              );
              expectReadableTotals(
                tester,
                estimateName: estimateName,
                totalBefore: totalBefore,
                totalAfter: totalAfter,
                reason: '$phoneWidth dp, text $textSize, "$estimateName", '
                    '$totalBefore to $totalAfter',
              );
              if (find
                  .text('$estimateName${suffixFor(totalBefore)}')
                  .evaluate()
                  .isNotEmpty) {
                stackedCases++;
              } else {
                oneLineCases++;
              }
            }
          }
        }
      }
      expect(stackedCases, greaterThan(0));
      expect(oneLineCases, greaterThan(0));
    });

    testWidgets(
        'the row stays on one line while the new total fits in half of it, '
        'and stacks once it does not', (tester) async {
      const suffix = ' total  — →';
      const after = r'$123,456,789.01';
      await pumpAtContentWidth(
        tester,
        1000,
        totalBeforeSuffix: suffix,
        totalAfter: after,
      );
      final halfRow = tester.getSize(find.text(after)).width;

      await pumpAtContentWidth(
        tester,
        2 * halfRow,
        totalBeforeSuffix: suffix,
        totalAfter: after,
      );
      expect(find.text(name), findsOneWidget);
      expect(drawnScale(tester, find.text(after)), closeTo(1, 0.001));

      await pumpAtContentWidth(
        tester,
        2 * halfRow - 1,
        totalBeforeSuffix: suffix,
        totalAfter: after,
      );
      expect(find.text('$name$suffix'), findsOneWidget);
      expect(drawnScale(tester, find.text(after)), closeTo(1, 0.001));
    });

    testWidgets(
        'the row stays on one line while " total … →" fits in 70% of what '
        'the new total leaves, and stacks once it does not', (tester) async {
      final suffix = suffixFor(r'$1,238.02');
      const after = r'$1,606.77';
      await pumpAtContentWidth(
        tester,
        1000,
        totalBeforeSuffix: suffix,
        totalAfter: after,
      );
      final fitsWidth = tester.getSize(find.text(suffix)).width / 0.7 +
          CoreSpacing.space2 +
          tester.getSize(find.text(after)).width;

      await pumpAtContentWidth(
        tester,
        fitsWidth + 0.01,
        totalBeforeSuffix: suffix,
        totalAfter: after,
      );
      expect(find.text(name), findsOneWidget);
      expect(drawnScale(tester, find.text(suffix)), closeTo(1, 0.001));

      await pumpAtContentWidth(
        tester,
        fitsWidth - 1,
        totalBeforeSuffix: suffix,
        totalAfter: after,
      );
      expect(find.text('$name$suffix'), findsOneWidget);
      expect(drawnScale(tester, find.text('$name$suffix')), closeTo(1, 0.001));
    });

    testWidgets(
        'a " total … →" of exactly 70% of what the new total leaves stays on '
        'one line at full size', (tester) async {
      // Only exact equality tells "at most 70%" from "under 70%", so walk the
      // card widths next to the limit until (row - 8 - new total) * 0.7 is
      // the suffix width to the last bit.
      double? exactCardWidth(double suffixWidth, double afterWidth) {
        final bits = ByteData(8);
        final guess = suffixWidth / 0.7 + CoreSpacing.space2 + afterWidth + 30;
        for (var i = 0; i < 400000; i++) {
          bits.setFloat64(0, guess);
          bits.setInt64(
              0, bits.getInt64(0) + (i.isEven ? i ~/ 2 : -(i ~/ 2) - 1));
          final cardWidth = bits.getFloat64(0);
          final rest = cardWidth - 30 - CoreSpacing.space2 - afterWidth;
          if (rest * 0.7 == suffixWidth) return cardWidth;
        }
        return null;
      }

      const after = r'$1,606.77';
      for (final totalBefore in [r'$1,238.02', r'$1,238.0', r'$123.45']) {
        final suffix = suffixFor(totalBefore);
        await pumpAtContentWidth(
          tester,
          1000,
          totalBeforeSuffix: suffix,
          totalAfter: after,
        );
        final cardWidth = exactCardWidth(
          tester.getSize(find.text(suffix)).width,
          tester.getSize(find.text(after)).width,
        );
        if (cardWidth == null) continue;

        await tester.pumpWidget(
          buildTestApp(
            SizedBox(
              width: cardWidth,
              child: CoreEstimateSummaryCard(
                key: cardKey,
                title: 'Adds to this estimate',
                lineTotal: r'$1.00',
                estimateName: name,
                totalBeforeSuffix: suffix,
                totalAfter: after,
              ),
            ),
            theme: _withRoboto(CoreTheme.light()),
          ),
        );
        expect(find.text(name), findsOneWidget, reason: suffix);
        expect(drawnScale(tester, find.text(suffix)), 1, reason: suffix);
        return;
      }
      fail('no card width puts the suffix at exactly 70% of the rest');
    });

    testWidgets(
        'a font that changes while the card is open stacks the row instead '
        'of shrinking a total', (tester) async {
      const suffix = ' total  — →';
      const after = r'$123,456,789.01';
      final theme = CoreTheme.light().copyWith(
        textTheme:
            ThemeData.light().textTheme.apply(fontFamily: 'CardLateFace'),
      );
      Future<void> pumpAt(double contentWidth) => tester.pumpWidget(
            buildTestApp(
              SizedBox(
                width: contentWidth + 30,
                child: const CoreEstimateSummaryCard(
                  key: cardKey,
                  title: 'Adds to this estimate',
                  lineTotal: r'$1.00',
                  estimateName: name,
                  totalBeforeSuffix: suffix,
                  totalAfter: after,
                ),
              ),
              theme: theme,
            ),
          );
      Future<void> addFace(String file) => tester.runAsync(() async {
            final bytes = await rootBundle.load('test/assets/fonts/$file');
            await (FontLoader('CardLateFace')..addFont(Future.value(bytes)))
                .load();
          });

      await addFace('Roboto-Regular.ttf');
      await pumpAt(1000);
      final contentWidth = 2 * tester.getSize(find.text(after)).width + 0.5;
      await pumpAt(contentWidth);
      expect(find.text(name), findsOneWidget);

      // The bold face matches the new total's w600 better than the regular
      // one, so the total grows past half the row without a rebuild.
      await addFace('Roboto-Bold.ttf');
      await tester.pump();

      expect(
        tester.getSize(find.text(after)).width,
        greaterThan(contentWidth / 2),
      );
      expect(find.text('$name$suffix'), findsOneWidget);
      expect(drawnScale(tester, find.text(after)), closeTo(1, 0.001));
    });

    testWidgets(
        'the stacked line wraps whole under an ancestor DefaultTextStyle with '
        'maxLines 1 or softWrap false', (tester) async {
      for (final (setting, maxLines, softWrap) in [
        ('maxLines 1', 1, null),
        ('softWrap false', null, false),
      ]) {
        tester.view.physicalSize = const Size(640, 1800);
        tester.view.devicePixelRatio = 2;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(
          buildTestApp(
            DefaultTextStyle.merge(
              maxLines: maxLines,
              softWrap: softWrap,
              overflow: TextOverflow.ellipsis,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CoreSpacing.space5,
                ),
                child: CoreEstimateSummaryCard(
                  key: cardKey,
                  title: 'Adds to this estimate',
                  lineTotal: r'$368.75',
                  estimateName: name,
                  totalBeforeSuffix: suffixFor(r'$1,238.02'),
                  totalAfter: r'$1,606.77',
                ),
              ),
            ),
            theme: _withRoboto(CoreTheme.light()),
          ),
        );

        final stacked = find.text(r'Bedroom 2 total  $1,238.02 →');
        final paragraph = tester.renderObject<RenderParagraph>(stacked);
        expect(paragraph.didExceedMaxLines, isFalse, reason: setting);
        expect(
          paragraph.size.height,
          greaterThan(paragraph.textScaler.scale(16) * 1.5),
          reason: '$setting: more than one line',
        );
        expect(
          paragraph
              .getBoxesForSelection(
                TextSelection(
                  baseOffset: 0,
                  extentOffset: paragraph.text.toPlainText().length,
                ),
              )
              .map((box) => box.top)
              .toSet()
              .length,
          greaterThanOrEqualTo(2),
          reason: '$setting: the line wraps',
        );
      }
    });

    testWidgets(
        'the title and the note wrap whole under an ancestor DefaultTextStyle '
        'with maxLines 1 or softWrap false', (tester) async {
      const title = 'Adds to this estimate before tax and delivery';
      const note = 'Needs a duration before it can total';
      int lineCount(RenderParagraph paragraph) => paragraph
          .getBoxesForSelection(
            TextSelection(
              baseOffset: 0,
              extentOffset: paragraph.text.toPlainText().length,
            ),
          )
          .map((box) => box.top)
          .toSet()
          .length;

      for (final (setting, maxLines, softWrap) in [
        ('maxLines 1', 1, null),
        ('softWrap false', null, false),
      ]) {
        tester.view.physicalSize = const Size(640, 1800);
        tester.view.devicePixelRatio = 2;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(
          buildTestApp(
            DefaultTextStyle.merge(
              maxLines: maxLines,
              softWrap: softWrap,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: CoreSpacing.space5),
                child: CoreEstimateSummaryCard.empty(
                  key: cardKey,
                  title: title,
                  note: note,
                ),
              ),
            ),
            theme: _withRoboto(CoreTheme.light()),
          ),
        );

        for (final text in [title, note]) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(text),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: setting);
          expect(
            lineCount(paragraph),
            greaterThanOrEqualTo(2),
            reason: '$setting: "$text" wraps',
          );
        }
      }
    });

    testWidgets(
        'a long charge label wraps whole under an ancestor DefaultTextStyle '
        'with maxLines 1 and an ellipsis', (tester) async {
      const label =
          'incl. delivery to the north site, a crane for two hours and a skip';
      await pump(
        tester,
        DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: totalsCard(
            extraCharge: const CoreEstimateSummaryCharge(
              label: label,
              amount: r'+$85.00',
            ),
          ),
        ),
        theme: CoreTheme.light(),
      );

      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(
        tester.getSize(find.text(label)).height,
        greaterThanOrEqualTo(2 * 16),
      );
    });

    testWidgets(
        'with bold text, wider letter spacing or wider word spacing no total '
        'shrinks', (tester) async {
      final suffix = suffixFor(r'$1,238.02');
      const after = r'$1,606.77';
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpAtContentWidth(
        tester,
        1000,
        totalBeforeSuffix: suffix,
        totalAfter: after,
      );
      final fitsWidth = tester.getSize(find.text(suffix)).width / 0.7 +
          CoreSpacing.space2 +
          tester.getSize(find.text(after)).width +
          0.01;

      for (final (setting, turnOn) in [
        (
          'bold text',
          () => tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(boldText: true),
        ),
        (
          'letter spacing',
          () => tester.platformDispatcher.letterSpacingOverrideTestValue = 1,
        ),
        (
          'word spacing',
          () => tester.platformDispatcher.wordSpacingOverrideTestValue = 4,
        ),
      ]) {
        tester.platformDispatcher.clearAllTestValues();
        await pumpAtContentWidth(
          tester,
          fitsWidth,
          totalBeforeSuffix: suffix,
          totalAfter: after,
        );
        expect(find.text(name), findsOneWidget, reason: 'without $setting');

        turnOn();
        await pumpAtContentWidth(
          tester,
          fitsWidth,
          totalBeforeSuffix: suffix,
          totalAfter: after,
        );
        expect(find.text('$name$suffix'), findsOneWidget, reason: setting);
        expectReadableTotals(
          tester,
          estimateName: name,
          totalBefore: r'$1,238.02',
          totalAfter: after,
          reason: setting,
        );
      }
    });

    testWidgets('an empty estimate name still shows both totals at 1.0 and 2.0',
        (tester) async {
      for (final textSize in [1.0, 2.0]) {
        await pumpOnPhone(tester, textSize: textSize, estimateName: '');

        expect(find.text(suffixFor(r'$1,238.02')), findsOneWidget);
        expect(find.text(r'$1,606.77'), findsOneWidget);
        expectReadableTotals(
          tester,
          estimateName: '',
          totalBefore: r'$1,238.02',
          totalAfter: r'$1,606.77',
          reason: 'text $textSize',
        );
      }
    });

    testWidgets(
        'while the estimate total is unknown, the dashes stay on one line '
        'with a readable name at 2.0', (tester) async {
      await pumpOnPhone(
        tester,
        textSize: 2,
        totalBefore: CoreEstimateSummaryCard.emptyAmount,
        totalAfter: CoreEstimateSummaryCard.emptyAmount,
      );

      expect(find.text(name), findsOneWidget);
      expectReadableTotals(
        tester,
        estimateName: name,
        totalBefore: CoreEstimateSummaryCard.emptyAmount,
        totalAfter: CoreEstimateSummaryCard.emptyAmount,
        reason: 'dashes at 2.0',
      );
    });

    testWidgets('at text size 3.0 on a 320 dp phone nothing overflows',
        (tester) async {
      await pumpOnPhone(
        tester,
        textSize: 3,
        estimateName: longName,
        totalBefore: r'$1,234,567.89',
        totalAfter: r'$1,234,936.64',
      );

      expectReadableTotals(
        tester,
        estimateName: longName,
        totalBefore: r'$1,234,567.89',
        totalAfter: r'$1,234,936.64',
        reason: 'text 3.0',
      );
      final contentWidth = tester.getSize(find.byKey(cardKey)).width - 30;
      expect(
        tester.getSize(find.text(r'$1,234,936.64')).width,
        greaterThan(contentWidth),
        reason: 'the new total is wider than the row, so it is fitted',
      );
    });

    testWidgets(
        'totals that grow while the card is open stack the row, and it goes '
        'back to one line when they fit', (tester) async {
      await pumpOnPhone(tester, textSize: 1);
      expect(find.text(name), findsOneWidget);

      await pumpOnPhone(
        tester,
        textSize: 1,
        totalBefore: r'$123,456.78',
        totalAfter: r'$123,825.53',
      );
      expect(find.text(name), findsNothing);
      expect(find.text(r'Bedroom 2 total  $123,456.78 →'), findsOneWidget);

      await pumpOnPhone(tester, textSize: 1);
      expect(find.text(name), findsOneWidget);
      expect(find.text(r'Bedroom 2 total  $1,238.02 →'), findsNothing);
    });

    testWidgets('in right-to-left the stacked new total sits at the left edge',
        (tester) async {
      await pumpOnPhone(
        tester,
        textSize: 2,
        textDirection: TextDirection.rtl,
      );

      final card = tester.getRect(find.byKey(cardKey));
      final before = find.text(r'Bedroom 2 total  $1,238.02 →');
      final after = tester.getRect(find.text(r'$1,606.77'));
      expect(before, findsOneWidget);
      expect(after.left, closeTo(card.left + 15, 0.01));
      expect(after.top, greaterThanOrEqualTo(tester.getRect(before).bottom));
    });
  });
}
