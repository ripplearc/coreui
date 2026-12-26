import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';
import 'package:ripplearc_coreui/src/components/layouts/start_end_layout.dart';

import '../../utils/pixel_reader.dart';
import '../../utils/test_harness.dart';

const _boundaryKey = Key('document_row_test_boundary');

Future<void> _pumpRow(
  WidgetTester tester,
  Widget row, {
  double width = 388,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    buildTestApp(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: Directionality(
            textDirection: direction,
            child: RepaintBoundary(
              key: _boundaryKey,
              child: ColoredBox(
                color: AppColorsExtension.of(context).pageBackground,
                child: SizedBox(width: width, child: row),
              ),
            ),
          ),
        ),
      ),
      theme: CoreTheme.light(),
    ),
  );
}

Rect _rowRect(WidgetTester tester) =>
    tester.getRect(find.byType(CoreDocumentRow));

Rect _rectOf(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

TextStyle? _styleOf(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).style;

AppTypographyExtension _typography(WidgetTester tester) =>
    AppTypographyExtension.of(tester.element(find.byType(CoreDocumentRow)));

AppColorsExtension _colors(WidgetTester tester) =>
    AppColorsExtension.of(tester.element(find.byType(CoreDocumentRow)));

Color _lineColor(WidgetTester tester) {
  final line = find.byKey(CoreDocumentRow.lineKey);
  return tester.widget<CoreDivider>(line).resolvedColor(tester.element(line));
}

Future<void> _expectNoFillAt(WidgetTester tester, Offset point) async {
  final pixel = await pixelAt(tester, find.byKey(_boundaryKey), point);
  expect(pixel, _colors(tester).pageBackground.toARGB32());
}

void main() {
  group('CoreDocumentRow – geometry', () {
    testWidgets('summary row is 56 dp with a 1 dp line inside its foot',
        (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.summary(label: 'Materials', amount: r'$1,436.62'),
      );

      final row = _rowRect(tester);
      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      final line = _rectOf(tester, CoreDocumentRow.lineKey);
      expect(row.height, 56);
      expect(label.top - row.top, 16);
      expect(label.left - row.left, 20);
      expect(row.right - amount.right, 20);
      expect(amount.top, label.top);
      expect(line.height, CoreDivider.thickness);
      expect(line.bottom, row.bottom);
      expect(line.left, row.left);
      expect(line.right, row.right);
    });

    testWidgets(
        'line row is 40 dp, and 62 dp with the detail 2 dp under '
        'the name', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.line(label: '3" Seam Tape', amount: r'$27.00'),
      );

      var row = _rowRect(tester);
      var label = _rectOf(tester, CoreDocumentRow.labelKey);
      expect(row.height, 40);
      expect(label.top - row.top, 8);
      expect(label.left - row.left, 20);
      expect(find.byKey(CoreDocumentRow.lineKey), findsNothing);

      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: 'Flooring — floor area',
          amount: r'$1,026.68',
          detail: '410.67 ft²',
        ),
        // The test font draws each glyph 1 em wide; 600 dp keeps the name on
        // one line.
        width: 600,
      );

      row = _rowRect(tester);
      label = _rectOf(tester, CoreDocumentRow.labelKey);
      final detail = _rectOf(tester, CoreDocumentRow.detailKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(row.height, 62);
      expect(detail.top - label.bottom, 2);
      expect(detail.left, label.left);
      expect(row.bottom - detail.bottom, 8);
      expect(amount.top, label.top);
      expect(row.right - amount.right, 20);
    });

    testWidgets('category band is 44 dp with the label 20 dp down and no fill',
        (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.category(
          label: 'Materials',
          amount: r'$1,436.62',
        ),
      );

      final row = _rowRect(tester);
      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(row.height, 44);
      expect(label.top - row.top, 20);
      expect(row.bottom - label.bottom, 8);
      expect(label.left - row.left, 20);
      expect(row.right - amount.right, 20);
      expect(find.byKey(CoreDocumentRow.lineKey), findsNothing);
      await _expectNoFillAt(tester, row.topLeft + const Offset(4, 4));
      await _expectNoFillAt(tester, row.center);
    });

    testWidgets('subtotal row is 41 dp with a 1 dp line above the label',
        (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.subtotal(
          label: 'Subtotal',
          amount: r'$3,658.62',
        ),
      );

      final row = _rowRect(tester);
      final line = _rectOf(tester, CoreDocumentRow.lineKey);
      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(row.height, 41);
      expect(line.top, row.top);
      expect(line.height, CoreDivider.thickness);
      expect(line.width, row.width);
      expect(label.top - line.bottom, 12);
      expect(row.bottom - label.bottom, 8);
      expect(label.left - row.left, 20);
      expect(row.right - amount.right, 20);
    });

    testWidgets('markup row is 56 dp with no fill', (tester) async {
      // A line first, so the same layout is reused and turns to centring.
      await _pumpRow(
        tester,
        const CoreDocumentRow.line(label: 'Markup 15%', amount: r'$550.96'),
      );
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(label: 'Markup 15%', amount: r'$550.96'),
      );

      final row = _rowRect(tester);
      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(row.height, 56);
      expect(amount.top - row.top, 16);
      expect(row.bottom - amount.bottom, 16);
      expect(label.center.dy, amount.center.dy);
      expect(label.left - row.left, 20);
      expect(row.right - amount.right, 20);
      expect(find.byKey(CoreDocumentRow.lineKey), findsNothing);
      await _expectNoFillAt(tester, row.topLeft + const Offset(4, 4));
      await _expectNoFillAt(tester, Offset(row.center.dx, row.top + 8));
    });

    testWidgets(
        'markup rates go on their own line under the whole row, 4 dp '
        'below', (tester) async {
      // Two short rates fit on one line, which runs on under the amount.
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(
          label: 'Markup',
          amount: r'$553.80',
          rates: ['Materials 20%', 'Labor 10%'],
        ),
      );

      final row = _rowRect(tester);
      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      final rates = _rectOf(tester, CoreDocumentRow.ratesKey);
      expect(row.height, 16 + 24 + 4 + 16 + 16);
      expect(amount.top - row.top, 16);
      expect(label.center.dy, amount.center.dy);
      expect(rates.top - amount.bottom, 4);
      expect(rates.height, 16);
      expect(rates.left - row.left, 20);
      expect(row.right - rates.right, 20);
      expect(row.bottom - rates.bottom, 16);
      expect(
        tester.getRect(find.text('Labor 10%')).right,
        greaterThan(amount.left),
      );
    });
  });

  group('CoreDocumentRow – text styles', () {
    testWidgets('summary text uses the storyboard styles', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.summary(label: 'Labor', amount: r'$1,557.00'),
      );

      final typography = _typography(tester);
      final colors = _colors(tester);
      expect(
        _styleOf(tester, CoreDocumentRow.labelKey),
        typography.bodyLargeMedium.copyWith(color: colors.textDark),
      );
      expect(
        _styleOf(tester, CoreDocumentRow.amountKey),
        typography.bodyLargeSemiBold.copyWith(color: colors.textHeadline),
      );
      expect(_lineColor(tester), colors.lineLight);
    });

    testWidgets('line text uses the storyboard styles', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: 'Hang & finish — labor',
          amount: r'$832.00',
          detail: r'16 h at $52.00/h',
        ),
      );

      final typography = _typography(tester);
      final colors = _colors(tester);
      expect(
        _styleOf(tester, CoreDocumentRow.labelKey),
        typography.bodyLargeRegular.copyWith(color: colors.textDark),
      );
      expect(
        _styleOf(tester, CoreDocumentRow.amountKey),
        typography.bodyLargeSemiBold.copyWith(color: colors.textHeadline),
      );
      expect(
        _styleOf(tester, CoreDocumentRow.detailKey),
        typography.bodyMediumRegular.copyWith(color: colors.textBody),
      );
    });

    testWidgets('category text uses the storyboard styles', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.category(label: 'Labor', amount: r'$1,557.00'),
      );

      final typography = _typography(tester);
      final colors = _colors(tester);
      expect(
        _styleOf(tester, CoreDocumentRow.labelKey),
        typography.bodySmallSemiBold.copyWith(color: colors.textDark),
      );
      expect(
        _styleOf(tester, CoreDocumentRow.amountKey),
        typography.bodySmallSemiBold.copyWith(color: colors.textBody),
      );
    });

    testWidgets('subtotal text uses the storyboard styles', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.subtotal(
          label: 'Subtotal',
          amount: r'$3,658.62',
        ),
      );

      final typography = _typography(tester);
      final colors = _colors(tester);
      expect(
        _styleOf(tester, CoreDocumentRow.labelKey),
        typography.bodyMediumRegular.copyWith(color: colors.textDark),
      );
      expect(
        _styleOf(tester, CoreDocumentRow.amountKey),
        typography.bodyMediumSemiBold.copyWith(color: colors.textBody),
      );
      expect(_lineColor(tester), colors.lineLight);
    });

    testWidgets('markup text uses the storyboard styles', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(
          label: 'Markup · Per category',
          amount: r'$553.80',
          rates: ['Materials 20%', r'Labor +$199.98'],
        ),
      );

      final typography = _typography(tester);
      final colors = _colors(tester);
      expect(
        _styleOf(tester, CoreDocumentRow.labelKey),
        typography.bodyMediumMedium.copyWith(color: colors.textDark),
      );
      expect(
        _styleOf(tester, CoreDocumentRow.amountKey),
        typography.bodyLargeSemiBold.copyWith(color: colors.textDark),
      );
      expect(
        tester.widget<Text>(find.text('Materials 20% · ')).style,
        typography.bodySmallRegular.copyWith(color: colors.textBody),
      );
      expect(
        tester.widget<Text>(find.text(r'Labor +$199.98')).style,
        typography.bodySmallRegular.copyWith(color: colors.textBody),
      );
    });
  });

  group('CoreDocumentRow – optional text', () {
    testWidgets('a null or empty detail draws no second line', (tester) async {
      for (final detail in [null, '']) {
        await _pumpRow(
          tester,
          CoreDocumentRow.line(
            label: '3" Seam Tape',
            amount: r'$27.00',
            detail: detail,
          ),
        );

        expect(find.byKey(CoreDocumentRow.detailKey), findsNothing);
        expect(_rowRect(tester).height, 40);
      }
    });

    testWidgets('a category with no amount draws only the label',
        (tester) async {
      for (final amount in [null, '']) {
        await _pumpRow(
          tester,
          CoreDocumentRow.category(label: 'Materials', amount: amount),
        );

        expect(find.byKey(CoreDocumentRow.amountKey), findsNothing);
        expect(find.text('Materials'), findsOneWidget);
        expect(_rowRect(tester).height, 44);
      }
    });

    testWidgets('no rates or empty rates draw no rates line', (tester) async {
      for (final rates in [
        const <String>[],
        const [''],
        const ['', '']
      ]) {
        await _pumpRow(
          tester,
          CoreDocumentRow.markup(
            label: 'Markup 15%',
            amount: r'$550.96',
            rates: rates,
          ),
        );

        expect(find.byKey(CoreDocumentRow.ratesKey), findsNothing);
        expect(_rowRect(tester).height, 56);
      }
    });

    testWidgets(
        'a spaces-only detail, rates or category amount is treated '
        'as none', (tester) async {
      final semantics = tester.ensureSemantics();

      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: '3" Seam Tape',
          amount: r'$27.00',
          detail: '   ',
        ),
      );
      expect(find.byKey(CoreDocumentRow.detailKey), findsNothing);
      expect(_rowRect(tester).height, 40);
      expect(
        tester.getSemantics(find.byType(CoreDocumentRow)),
        matchesSemantics(label: '3" Seam Tape\n\$27.00'),
      );

      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(
          label: 'Markup 15%',
          amount: r'$550.96',
          rates: [' \t ', '  '],
        ),
      );
      expect(find.byKey(CoreDocumentRow.ratesKey), findsNothing);
      expect(_rowRect(tester).height, 56);
      expect(
        tester.getSemantics(find.byType(CoreDocumentRow)),
        matchesSemantics(label: 'Markup 15%\n\$550.96'),
      );

      await _pumpRow(
        tester,
        const CoreDocumentRow.category(label: 'Materials', amount: '  '),
      );
      expect(find.byKey(CoreDocumentRow.amountKey), findsNothing);
      expect(
        tester.getSemantics(find.byType(CoreDocumentRow)),
        matchesSemantics(label: 'Materials', isHeader: true),
      );

      semantics.dispose();
    });

    for (final (name, amount) in [
      ('an empty', ''),
      ('a whitespace-only', ' \t '),
    ]) {
      testWidgets('$name amount fails an assert', (tester) async {
        for (final row in [
          CoreDocumentRow.summary(label: 'Materials', amount: amount),
          CoreDocumentRow.line(label: 'Flooring', amount: amount),
          CoreDocumentRow.subtotal(label: 'Subtotal', amount: amount),
          CoreDocumentRow.markup(label: 'Markup', amount: amount),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await _pumpRow(tester, row);

          expect(
            tester.takeException(),
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              'CoreDocumentRow.amount is empty or only whitespace',
            ),
          );
        }
      });
    }

    testWidgets('answers a dry baseline question', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.summary(label: 'Materials', amount: r'$1,436.62'),
      );

      final layout =
          tester.renderObject<RenderBox>(find.byType(StartEndLayout));
      expect(
        layout.getDryBaseline(layout.constraints, TextBaseline.alphabetic),
        isNull,
      );
    });

    testWidgets('an amount with spaces is measured whole', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.summary(label: 'Tax', amount: '1 026 680,00 €'),
      );

      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.bottom);
      expect(amount.height, 24);
      expect(_rowRect(tester).right - amount.right, 20);
    });

    testWidgets(
        'removing the detail on rebuild drops the line and the row '
        'goes back to 40 dp', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: 'Hang & finish — labor',
          amount: r'$832.00',
          detail: r'16 h at $52.00/h',
        ),
        width: 600,
      );
      var row = _rowRect(tester);
      final labelBefore =
          _rectOf(tester, CoreDocumentRow.labelKey).topLeft - row.topLeft;
      final amountBefore =
          _rectOf(tester, CoreDocumentRow.amountKey).topRight - row.topRight;
      expect(row.height, 62);

      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: 'Hang & finish — labor',
          amount: r'$832.00',
        ),
        width: 600,
      );

      row = _rowRect(tester);
      expect(find.byKey(CoreDocumentRow.detailKey), findsNothing);
      expect(row.height, 40);
      expect(
        _rectOf(tester, CoreDocumentRow.labelKey).topLeft - row.topLeft,
        labelBefore,
      );
      expect(
        _rectOf(tester, CoreDocumentRow.amountKey).topRight - row.topRight,
        amountBefore,
      );
    });

    testWidgets(
        'removing the rates on rebuild drops their line and the row goes '
        'back to 56 dp', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(
          label: 'Markup',
          amount: r'$553.80',
          rates: ['Materials 20%'],
        ),
      );
      var row = _rowRect(tester);
      final amountBefore =
          _rectOf(tester, CoreDocumentRow.amountKey).topRight - row.topRight;
      expect(row.height, 16 + 24 + 4 + 16 + 16);

      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(label: 'Markup', amount: r'$553.80'),
      );

      row = _rowRect(tester);
      expect(find.byKey(CoreDocumentRow.ratesKey), findsNothing);
      expect(row.height, 56);
      expect(
        _rectOf(tester, CoreDocumentRow.amountKey).topRight - row.topRight,
        amountBefore,
      );
    });

    for (final (name, text) in [
      ('an empty', ''),
      ('a whitespace-only', '   '),
    ]) {
      testWidgets('$name label fails an assert', (tester) async {
        for (final row in [
          CoreDocumentRow.category(label: text),
          CoreDocumentRow.line(label: text, amount: r'$27.00'),
        ]) {
          await _pumpRow(tester, row);

          expect(
            tester.takeException(),
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              'CoreDocumentRow.label is empty or only whitespace',
            ),
          );
        }
      });
    }
  });

  group('CoreDocumentRow – long text', () {
    testWidgets('a long name wraps and the amount stays on one line beside it',
        (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: 'Closet shelving, solid maple, two shelves and one long rail',
          amount: r'$725.00',
        ),
      );

      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(label.height, greaterThan(24));
      expect(amount.height, 24);
      expect(amount.top, label.top);
      expect(amount.left - label.right, 16);
    });

    testWidgets(
        'an amount wider than half the row moves under the label at '
        'the end', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.summary(label: 'Materials', amount: r'$436.62'),
        width: 320,
        textScale: 2,
      );

      final row = _rowRect(tester);
      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.bottom);
      expect(row.right - amount.right, 20);
      expect(label.left - row.left, 20);
      expect(label.right, row.right - 20);
      expect(amount.height, 48);
      expect(row.bottom - amount.bottom, 16);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'a markup amount wider than half the row moves under the label at '
        'the end', (tester) async {
      // The markup row centres its label on the amount when the two sit side
      // by side; moved under, the label starts at the top of the row.
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(label: 'Markup 15%', amount: r'$550.96'),
        width: 320,
        textScale: 2,
      );

      final row = _rowRect(tester);
      final label = _rectOf(tester, CoreDocumentRow.labelKey);
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(label.top - row.top, 16);
      expect(amount.top, label.bottom);
      expect(row.right - amount.right, 20);
      expect(row.bottom - amount.bottom, 16);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'an amount of exactly half the row stays beside the label, '
        '1 dp more moves under', (tester) async {
      const row = CoreDocumentRow.line(label: 'Floor', amount: r'$1,026.68');
      await _pumpRow(tester, row);
      final amountWidth = _rectOf(tester, CoreDocumentRow.amountKey).width;

      await _pumpRow(tester, row, width: 2 * amountWidth + 40);
      var label = _rectOf(tester, CoreDocumentRow.labelKey);
      var amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.top);
      expect(amount.left - label.right, 16);

      await _pumpRow(tester, row, width: 2 * amountWidth + 38);
      label = _rectOf(tester, CoreDocumentRow.labelKey);
      amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.bottom);
    });

    testWidgets(
        'a word that does not fit beside the amount moves the amount under '
        'the label', (tester) async {
      const row = CoreDocumentRow.summary(
        label: 'Equipment',
        amount: r'$665.00',
      );
      // The test font draws each glyph 1 em wide, plus the styles' letter
      // spacing: the word is 146.25 dp and the amount 113.75 dp, under half
      // of the row in both widths below.
      await _pumpRow(tester, row, width: 330);
      var label = _rectOf(tester, CoreDocumentRow.labelKey);
      var amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.top);
      expect(label.height, 24);

      await _pumpRow(tester, row, width: 290);
      label = _rectOf(tester, CoreDocumentRow.labelKey);
      amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.bottom);
      expect(label.height, 24);
      expect(_rowRect(tester).right - amount.right, 20);

      // Room for exactly the word beside the amount and the 16 dp gap keeps
      // it beside; 1 dp less moves the amount under.
      final word = tester
          .renderObject<RenderParagraph>(find.byKey(CoreDocumentRow.labelKey))
          .getMinIntrinsicWidth(double.infinity);
      final amountWidth = tester
          .renderObject<RenderParagraph>(find.byKey(CoreDocumentRow.amountKey))
          .getMaxIntrinsicWidth(double.infinity);
      final exact = 20 + word + 16 + amountWidth + 20;
      await _pumpRow(tester, row, width: exact);
      label = _rectOf(tester, CoreDocumentRow.labelKey);
      amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.top);
      await _pumpRow(tester, row, width: exact - 1);
      label = _rectOf(tester, CoreDocumentRow.labelKey);
      amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.bottom);

      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: 'Rail',
          amount: r'$665.00',
          detail: r'4 days at $145.00/day',
        ),
        // "$145.00/" is the detail's longest part that cannot break (114 dp);
        // 108.25 dp are left beside the amount.
        width: 278,
      );
      final detail = _rectOf(tester, CoreDocumentRow.detailKey);
      amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, detail.bottom);
      // Two whole-word lines: "4 days at" and "$145.00/day".
      expect(detail.height, 40);
    });

    testWidgets('each rate stays whole and the rates wrap only between rates',
        (tester) async {
      final semantics = tester.ensureSemantics();
      // In the test font no two of these rates fit on one line at 388 dp.
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(
          label: 'Markup',
          amount: r'$553.80',
          rates: ['Materials 20%', r'Labor +$199.98', 'Equipment 10%'],
        ),
      );

      for (final rate in [
        'Materials 20% · ',
        r'Labor +$199.98 · ',
        'Equipment 10%',
      ]) {
        expect(tester.getSize(find.text(rate)).height, 16);
      }
      expect(_rectOf(tester, CoreDocumentRow.ratesKey).height, 3 * 16);
      expect(
        _rectOf(tester, CoreDocumentRow.amountKey).top - _rowRect(tester).top,
        16,
      );
      expect(
        tester.getSemantics(find.byType(CoreDocumentRow)),
        matchesSemantics(
          label: 'Markup\n\$553.80\nMaterials 20% · Labor +\$199.98 · '
              'Equipment 10%',
        ),
      );

      semantics.dispose();
    });

    testWidgets(
        'a rate wider than the whole row wraps inside itself and nothing is '
        'cut', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(
          label: 'Markup',
          amount: r'$553.80',
          rates: [r'Labor +$199.98'],
        ),
        width: 200,
      );

      expect(tester.takeException(), isNull);
      final rate =
          tester.renderObject<RenderParagraph>(find.text(r'Labor +$199.98'));
      expect(rate.size.width, lessThanOrEqualTo(200 - 40));
      expect(rate.size.height, 2 * 16);
      expect(_rectOf(tester, CoreDocumentRow.ratesKey).height, 2 * 16);
    });

    testWidgets(
        'a billion-dollar amount at 320 dp and text 2.0 shows whole on '
        'one line', (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.line(
          label: 'Mini excavator — 1.5 ton',
          amount: r'$1,234,567,890.12',
        ),
        width: 320,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      final row = _rowRect(tester);
      final paragraph = tester
          .renderObject<RenderParagraph>(find.byKey(CoreDocumentRow.amountKey));
      expect(paragraph.size.height, 48);
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(
          paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
        ),
      );
      final amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.left, greaterThanOrEqualTo(row.left + 20));
      expect(row.right - amount.right, moreOrLessEquals(20));
    });

    testWidgets(
        'at text 1.5 and 2.0 on a 320 dp row nothing overflows and '
        'every amount is whole', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final scale in [1.5, 2.0]) {
        await _pumpRow(
          tester,
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CoreDocumentRow.summary(label: 'Materials', amount: r'$1,436.62'),
              CoreDocumentRow.category(
                label: 'Equipment',
                amount: r'$665.00',
              ),
              CoreDocumentRow.line(
                label: 'Mini excavator — 1.5 ton',
                amount: r'$665.00',
                detail: r'4 days at $145.00/day + $85.00 delivery',
              ),
              CoreDocumentRow.subtotal(
                label: 'Subtotal',
                amount: r'$3,658.62',
              ),
              CoreDocumentRow.markup(
                label: 'Markup · Per category',
                amount: r'$553.80',
                rates: ['Materials 20%', r'Labor +$199.98', 'Equipment 10%'],
              ),
            ],
          ),
          width: 320,
          textScale: scale,
        );

        expect(tester.takeException(), isNull);
        final amounts = find.byKey(CoreDocumentRow.amountKey);
        expect(amounts, findsNWidgets(5));
        for (final element in amounts.evaluate()) {
          final paragraph = element.renderObject! as RenderParagraph;
          expect(paragraph.size.height, lessThanOrEqualTo(24 * scale));
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
            ),
          );
        }
      }
    });
  });

  group('CoreDocumentRow – intrinsic size', () {
    RenderBox rowBox(WidgetTester tester) =>
        tester.renderObject<RenderBox>(find.byType(CoreDocumentRow));

    testWidgets(
        'has the same height in IntrinsicHeight and in dry layout as it '
        'lays out at', (tester) async {
      final cases = <(Widget, double, double)>[
        (
          const CoreDocumentRow.line(
            label: 'Flooring floor area',
            amount: r'$1,026.68',
            detail: '410.67 ft²',
          ),
          388,
          1,
        ),
        (
          const CoreDocumentRow.summary(label: 'Materials', amount: r'$436.62'),
          320,
          2,
        ),
        // Side by side, the markup amount (a 24 dp line) is taller than its
        // label (20 dp).
        (
          const CoreDocumentRow.markup(label: 'Markup 15%', amount: r'$550.96'),
          388,
          1,
        ),
        (
          const CoreDocumentRow.markup(
            label: 'Markup',
            amount: r'$553.80',
            rates: ['Materials 20%', r'Labor +$199.98', 'Equipment 10%'],
          ),
          368,
          1,
        ),
      ];
      for (final (row, width, scale) in cases) {
        await _pumpRow(tester, row, width: width, textScale: scale);
        final laidOut = _rowRect(tester).size;
        final box = rowBox(tester);
        expect(box.getDryLayout(BoxConstraints(maxWidth: width)), laidOut);
        expect(box.getMinIntrinsicHeight(width), laidOut.height);
        expect(box.getMaxIntrinsicHeight(width), laidOut.height);

        await _pumpRow(
          tester,
          IntrinsicHeight(child: row),
          width: width,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(_rowRect(tester).size, laidOut);
      }
    });

    double minWidthOf(WidgetTester tester, Finder text) => tester
        .renderObject<RenderParagraph>(text)
        .getMinIntrinsicWidth(double.infinity);

    double maxWidthOf(WidgetTester tester, Finder text) => tester
        .renderObject<RenderParagraph>(text)
        .getMaxIntrinsicWidth(double.infinity);

    testWidgets('is as wide as its padding and its widest part when it stacks',
        (tester) async {
      final label = find.byKey(CoreDocumentRow.labelKey);
      final amount = find.byKey(CoreDocumentRow.amountKey);
      final cases = <(Widget, double Function())>[
        (
          const CoreDocumentRow.line(
            label: 'Excavator',
            amount: r'$9.00',
            detail: '4 days',
          ),
          () => minWidthOf(tester, label),
        ),
        (
          const CoreDocumentRow.summary(label: 'Tax', amount: r'$1,436.62'),
          () => maxWidthOf(tester, amount),
        ),
      ];
      for (final (row, widestPart) in cases) {
        await _pumpRow(tester, row);
        final minWidth = rowBox(tester).getMinIntrinsicWidth(double.infinity);
        expect(minWidth, 20 + widestPart() + 20);

        await _pumpRow(tester, row, width: minWidth);
        expect(tester.takeException(), isNull);
        expect(
          _rectOf(tester, CoreDocumentRow.amountKey).top,
          greaterThanOrEqualTo(
              _rectOf(tester, CoreDocumentRow.labelKey).bottom),
        );
      }
    });

    testWidgets('is as wide as its padding, label, gap and amount side by side',
        (tester) async {
      final label = find.byKey(CoreDocumentRow.labelKey);
      final amount = find.byKey(CoreDocumentRow.amountKey);
      const row =
          CoreDocumentRow.summary(label: 'Materials', amount: r'$1,436.62');
      await _pumpRow(tester, row);
      var maxWidth = rowBox(tester).getMaxIntrinsicWidth(double.infinity);
      expect(
        maxWidth,
        20 + maxWidthOf(tester, label) + 16 + maxWidthOf(tester, amount) + 20,
      );

      await _pumpRow(tester, row, width: maxWidth);
      expect(_rectOf(tester, CoreDocumentRow.amountKey).top,
          _rectOf(tester, CoreDocumentRow.labelKey).top);
      expect(_rectOf(tester, CoreDocumentRow.labelKey).height, 24);

      // An amount wider than the label and the gap needs twice its width to
      // stay beside the label.
      const wideAmount =
          CoreDocumentRow.summary(label: 'Tax', amount: r'$1,436.62');
      await _pumpRow(tester, wideAmount);
      maxWidth = rowBox(tester).getMaxIntrinsicWidth(double.infinity);
      expect(maxWidth, 20 + 2 * maxWidthOf(tester, amount) + 20);

      await _pumpRow(tester, wideAmount, width: maxWidth);
      expect(_rectOf(tester, CoreDocumentRow.amountKey).top,
          _rectOf(tester, CoreDocumentRow.labelKey).top);
    });

    testWidgets(
        'with rates it is as wide as its padding and its widest rate, and as '
        'wide as all its rates on one line', (tester) async {
      const row = CoreDocumentRow.markup(
        label: 'Markup',
        amount: r'$5.00',
        rates: [r'Labor +$199.98', 'Equipment 10%'],
      );
      final first = find.text(r'Labor +$199.98 · ');
      final second = find.text('Equipment 10%');
      await _pumpRow(tester, row);
      final minWidth = rowBox(tester).getMinIntrinsicWidth(double.infinity);
      final maxWidth = rowBox(tester).getMaxIntrinsicWidth(double.infinity);
      expect(minWidth, 20 + maxWidthOf(tester, first) + 20);
      expect(
        maxWidth,
        20 + maxWidthOf(tester, first) + maxWidthOf(tester, second) + 20,
      );

      await _pumpRow(tester, row, width: minWidth);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(first).height, 16);
      expect(tester.getSize(second).height, 16);

      await _pumpRow(tester, row, width: maxWidth);
      expect(_rectOf(tester, CoreDocumentRow.ratesKey).height, 16);
    });
  });

  group('CoreDocumentRow – parents', () {
    testWidgets('draws its text in the theme style with no Material above it',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Center(
            child: SizedBox(
              width: 388,
              child: CoreDocumentRow.summary(
                label: 'Materials',
                amount: r'$1,436.62',
              ),
            ),
          ),
        ),
      );

      for (final key in [CoreDocumentRow.labelKey, CoreDocumentRow.amountKey]) {
        final style = tester.renderObject<RenderParagraph>(find.byKey(key));
        expect(style.text.style!.decoration, isNot(TextDecoration.underline));
      }
    });

    testWidgets(
        'a row with no amount fills the width in a column that does not '
        'stretch', (tester) async {
      const heading = Key('document_row_test_heading');
      const blank = Key('document_row_test_blank');
      await _pumpRow(
        tester,
        const Column(
          children: [
            CoreDocumentRow.category(key: heading, label: 'Equipment'),
            CoreDocumentRow.category(key: blank, label: 'Labor', amount: ''),
          ],
        ),
      );

      for (final key in [heading, blank]) {
        final row = tester.getRect(find.byKey(key));
        final label = tester.getRect(find.descendant(
          of: find.byKey(key),
          matching: find.byKey(CoreDocumentRow.labelKey),
        ));
        expect(row.width, 388);
        expect(label.left - row.left, 20);
      }
    });
  });

  group('CoreDocumentRow – semantics and direction', () {
    testWidgets('each row is read as one node', (tester) async {
      final semantics = tester.ensureSemantics();
      final cases = <(Widget, String)>[
        (
          const CoreDocumentRow.summary(
            label: 'Materials',
            amount: r'$1,436.62',
          ),
          'Materials\n\$1,436.62',
        ),
        (
          const CoreDocumentRow.line(
            label: 'Flooring — floor area',
            amount: r'$1,026.68',
            detail: '410.67 ft²',
          ),
          'Flooring — floor area\n410.67 ft²\n\$1,026.68',
        ),
        (
          const CoreDocumentRow.subtotal(
            label: 'Subtotal',
            amount: r'$3,658.62',
          ),
          'Subtotal\n\$3,658.62',
        ),
        (
          const CoreDocumentRow.markup(
            label: 'Markup · Per category',
            amount: r'$553.80',
            rates: ['Materials 20%'],
          ),
          'Markup · Per category\n\$553.80\nMaterials 20%',
        ),
      ];

      for (final (row, label) in cases) {
        await _pumpRow(tester, row);
        expect(
          tester.getSemantics(find.byType(CoreDocumentRow)),
          matchesSemantics(label: label),
        );
      }

      semantics.dispose();
    });

    testWidgets('only the category band is read as a heading', (tester) async {
      final semantics = tester.ensureSemantics();

      await _pumpRow(
        tester,
        const CoreDocumentRow.category(
          label: 'Materials',
          amount: r'$1,436.62',
        ),
      );
      expect(
        tester.getSemantics(find.byType(CoreDocumentRow)),
        matchesSemantics(label: 'Materials\n\$1,436.62', isHeader: true),
      );

      for (final row in const [
        CoreDocumentRow.summary(label: 'Labor', amount: r'$1,557.00'),
        CoreDocumentRow.line(label: 'Flooring', amount: r'$1,026.68'),
        CoreDocumentRow.subtotal(label: 'Subtotal', amount: r'$3,658.62'),
        CoreDocumentRow.markup(label: 'Markup 15%', amount: r'$550.96'),
      ]) {
        await _pumpRow(tester, row);
        expect(
          tester.getSemantics(find.byType(CoreDocumentRow)),
          isSemantics(isHeader: false),
        );
      }

      semantics.dispose();
    });

    testWidgets('moves the amount when the direction changes on rebuild',
        (tester) async {
      const row = CoreDocumentRow.summary(
        label: 'Materials',
        amount: r'$1,436.62',
      );
      await _pumpRow(tester, row);
      var rowRect = _rowRect(tester);
      expect(
        _rectOf(tester, CoreDocumentRow.amountKey).right,
        rowRect.right - 20,
      );

      await _pumpRow(tester, row, direction: TextDirection.rtl);
      rowRect = _rowRect(tester);
      expect(
        _rectOf(tester, CoreDocumentRow.amountKey).left,
        rowRect.left + 20,
      );
      expect(
        _rectOf(tester, CoreDocumentRow.labelKey).right,
        rowRect.right - 20,
      );
    });

    testWidgets(
        'a tap on the label or the amount reaches a parent that listens for '
        'taps', (tester) async {
      var taps = 0;
      await _pumpRow(
        tester,
        GestureDetector(
          onTap: () => taps++,
          child: const CoreDocumentRow.markup(
            label: 'Markup 15%',
            amount: r'$550.96',
          ),
        ),
      );

      await tester.tap(find.byKey(CoreDocumentRow.labelKey));
      await tester.tap(find.byKey(CoreDocumentRow.amountKey));

      expect(taps, 2);
    });

    testWidgets('in right-to-left text the amount sits on the left',
        (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.summary(label: 'Materials', amount: r'$1,436.62'),
        direction: TextDirection.rtl,
      );

      var row = _rowRect(tester);
      var label = _rectOf(tester, CoreDocumentRow.labelKey);
      var amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(row.right - label.right, 20);
      expect(amount.left - row.left, 20);

      await _pumpRow(
        tester,
        const CoreDocumentRow.summary(label: 'Materials', amount: r'$436.62'),
        width: 320,
        textScale: 2,
        direction: TextDirection.rtl,
      );

      row = _rowRect(tester);
      label = _rectOf(tester, CoreDocumentRow.labelKey);
      amount = _rectOf(tester, CoreDocumentRow.amountKey);
      expect(amount.top, label.bottom);
      expect(amount.left - row.left, 20);
    });

    testWidgets('in right-to-left text the rates line starts on the right',
        (tester) async {
      await _pumpRow(
        tester,
        const CoreDocumentRow.markup(
          label: 'Markup',
          amount: r'$553.80',
          rates: ['Materials 20%'],
        ),
        direction: TextDirection.rtl,
      );

      final row = _rowRect(tester);
      expect(row.right - tester.getRect(find.text('Materials 20%')).right, 20);
      expect(_rectOf(tester, CoreDocumentRow.amountKey).left - row.left, 20);
    });
  });
}
