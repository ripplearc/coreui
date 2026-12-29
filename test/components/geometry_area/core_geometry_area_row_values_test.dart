import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

const _sizes = ['48in x 96in', '48in x 108in', '1219mm x 2438mm'];
const _counts = ['5.63', '5.00', '1,250.50'];

CoreSizesTableData _table({
  bool isReorderable = false,
  bool withThirdColumn = false,
}) =>
    CoreSizesTableData(
      id: 'sheets',
      title: 'Sheet quantities',
      columns: [
        const CoreSizesColumn(title: 'Size'),
        const CoreSizesColumn(title: 'Sheets'),
        if (withThirdColumn) const CoreSizesColumn(title: 'Cost'),
      ],
      rows: [
        for (final (index, size) in _sizes.indexed)
          CoreSizeCardData(
            id: size,
            values: [
              size,
              _counts[index],
              if (withThirdColumn) '\$${index + 1},284.50',
            ],
          ),
      ],
      dragHandleLabel: isReorderable ? 'Reorder' : null,
      onReordered: isReorderable ? (_, __) {} : null,
      editRowSemanticsLabelBuilder: (row) => 'Edit ${row.values.first}',
      deleteRowSemanticsLabelBuilder: (row) => 'Delete ${row.values.first}',
      onEdit: (_, __) {},
      onDeleted: (_) {},
    );

Future<void> _pump(
  WidgetTester tester,
  CoreSizesTableData table, {
  required double width,
  required double textScale,
  TextDirection textDirection = TextDirection.ltr,
  bool boldText = false,
  double? letterSpacing,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: CoreTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          boldText: boldText,
        ),
        child: MediaQuery.applyTextStyleOverrides(
          lineHeightScaleFactorOverride: null,
          letterSpacingOverride: letterSpacing,
          wordSpacingOverride: null,
          paragraphSpacingOverride: null,
          child: Directionality(textDirection: textDirection, child: child!),
        ),
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          // "Dimensions" and "Expand" do not fit beside each other on a
          // 320 dp screen at text size 2.0, with or without a table.
          child: CoreGeometryArea(expandLabel: 'More', tables: [table]),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

RenderParagraph _paragraph(WidgetTester tester, String value) =>
    tester.renderObject<RenderParagraph>(find.text(value));

List<String> _wordsBrokenInside(RenderParagraph paragraph, String value) => [
      for (final word in RegExp(r'\S+').allMatches(value))
        if (paragraph
                .getBoxesForSelection(
                  TextSelection(baseOffset: word.start, extentOffset: word.end),
                )
                .map((box) => box.top)
                .toSet()
                .length !=
            1)
          word[0]!,
    ];

double _shrinkOf(WidgetTester tester, String value) =>
    tester.getRect(find.text(value)).height /
    _paragraph(tester, value).size.height;

void _expectShownWhole(
  WidgetTester tester,
  CoreSizesTableData table, {
  required String at,
}) {
  for (final row in table.rows) {
    final pencil = tester.getRect(
      find.byKey(CoreGeometryArea.editRowKey(table.id, row.id)),
    );
    var previousEnd = double.negativeInfinity;
    for (final value in row.values) {
      final paragraph = _paragraph(tester, value);
      expect(paragraph.didExceedMaxLines, isFalse, reason: '$value is cut $at');
      expect(
        _wordsBrokenInside(paragraph, value),
        isEmpty,
        reason: '$value breaks inside a word $at',
      );
      final shown = tester.getRect(find.text(value));
      expect(
        shown.left,
        greaterThanOrEqualTo(previousEnd),
        reason: '$value starts after the value before it $at',
      );
      expect(
        shown.right,
        lessThanOrEqualTo(pencil.left + 0.01),
        reason: '$value ends before the pencil $at',
      );
      previousEnd = shown.right;
    }
  }
}

void main() {
  setUpAll(() async {
    // The widths are measured with the package font that CoreTheme asks for;
    // the test block font would wrap in other places.
    await loadPackageRoboto();
  });

  group('CoreGeometryArea – a row\'s values at large text', () {
    for (final width in [320.0, 360.0]) {
      for (final textScale in [1.0, 1.3, 2.0]) {
        for (final isReorderable in [false, true]) {
          final grip = isReorderable ? 'with' : 'without';
          testWidgets(
              'every value is shown whole beside the pencil and the trash, '
              '$grip the drag handle, on a $width dp screen at text size '
              '$textScale', (tester) async {
            final table = _table(isReorderable: isReorderable);
            await _pump(tester, table, width: width, textScale: textScale);

            _expectShownWhole(tester, table, at: 'at $width dp, $textScale');
          });
        }
      }
    }

    for (final textScale in [1.3, 2.0]) {
      testWidgets(
          'every value is shown whole in a table that scrolls sideways, at '
          'text size $textScale', (tester) async {
        final table = _table(withThirdColumn: true);
        await _pump(tester, table, width: 320, textScale: textScale);
        final sideways = tester.state<ScrollableState>(
          find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.right,
          ),
        );
        expect(sideways.position.maxScrollExtent, greaterThan(0));

        _expectShownWhole(tester, table, at: 'scrolled sideways, $textScale');
      });
    }

    testWidgets(
        'a value that fits wraps between its words at the full text size: '
        '48in x 108in takes two lines on a 360 dp screen at 1.3',
        (tester) async {
      await _pump(tester, _table(), width: 360, textScale: 1.3);

      final paragraph = _paragraph(tester, '48in x 108in');
      expect(
        paragraph.size.height,
        2 * paragraph.getMaxIntrinsicHeight(double.infinity),
      );
      expect(_shrinkOf(tester, '48in x 108in'), 1);
    });

    testWidgets(
        'only a value with a word wider than its column shrinks: 1219mm x '
        '2438mm does on a 320 dp screen at 2.0, and 48in x 96in beside it '
        'keeps the full text size', (tester) async {
      await _pump(tester, _table(), width: 320, textScale: 2);

      expect(_shrinkOf(tester, '1219mm x 2438mm'), lessThan(1));
      expect(_shrinkOf(tester, '1219mm x 2438mm'), greaterThan(0.6));
      expect(_shrinkOf(tester, '48in x 96in'), 1);
    });

    for (final (setting, boldText, letterSpacing, width, textScale) in [
      ('bold text', true, null, 400.0, 2.0),
      ('a wider letter spacing', false, 1.0, 324.0, 1.3),
    ]) {
      testWidgets(
          'a word that just fits its column shrinks, and does not break, when '
          'the phone asks for $setting: 1219mm on a $width dp screen at '
          '$textScale', (tester) async {
        final table = _table();
        await _pump(tester, table, width: width, textScale: textScale);
        expect(_shrinkOf(tester, '1219mm x 2438mm'), 1);

        await _pump(
          tester,
          table,
          width: width,
          textScale: textScale,
          boldText: boldText,
          letterSpacing: letterSpacing,
        );

        _expectShownWhole(tester, table, at: 'with $setting');
        expect(_shrinkOf(tester, '1219mm x 2438mm'), lessThan(1));
      });

      testWidgets(
          'a value that is already smaller stays whole with $setting, on a '
          '360 dp screen at text size 2.0', (tester) async {
        final table = _table();
        await _pump(
          tester,
          table,
          width: 360,
          textScale: 2,
          boldText: boldText,
          letterSpacing: letterSpacing,
        );

        _expectShownWhole(tester, table, at: 'with $setting');
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets(
          'a value that shrinks starts where the others of its column start '
          '(${direction.name})', (tester) async {
        await _pump(
          tester,
          _table(),
          width: 320,
          textScale: 2,
          textDirection: direction,
        );

        double start(String value) {
          final rect = tester.getRect(find.text(value));
          return direction == TextDirection.ltr ? rect.left : rect.right;
        }

        expect(start('1219mm x 2438mm'), closeTo(start('48in x 96in'), 0.01));
        expect(start('1,250.50'), closeTo(start('5.63'), 0.01));
      });
    }

    testWidgets(
        'a value that fits stays on one line at text size 1.0, in the dark '
        '14 px text of the table', (tester) async {
      await _pump(tester, _table(), width: 412, textScale: 1);

      for (final value in ['48in x 96in', '48in x 108in', '5.63']) {
        final paragraph = _paragraph(tester, value);
        expect(
          paragraph.size.height,
          paragraph.getMaxIntrinsicHeight(double.infinity),
          reason: value,
        );
        expect(_shrinkOf(tester, value), 1, reason: value);
        expect(
          tester.widget<Text>(find.text(value)).style,
          isA<TextStyle>()
              .having((style) => style.fontSize, 'font size', 14)
              .having(
                (style) => style.color,
                'color',
                CoreTheme.light().coreColors.textDark,
              ),
          reason: value,
        );
      }
    });
  });
}
