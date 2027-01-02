import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';
import 'package:ripplearc_coreui/src/components/buttons/parts/side_by_side_buttons.dart';

import '../../load_fonts.dart';

const _firstKey = Key('first');
const _secondKey = Key('second');
const _iconKey = Key('icon');

CoreButton _button(
  Key key,
  String label, {
  bool withIcon = false,
  VoidCallback? onPressed,
}) =>
    CoreButton(
      key: key,
      label: label,
      icon: withIcon
          ? const CoreIconWidget(key: _iconKey, icon: CoreIcons.add)
          : null,
      onPressed: onPressed ?? () {},
    );

CoreEstimateTotalBar _bar(
  CoreButton first,
  CoreButton second, {
  String amount = r'$3,658.62',
}) =>
    CoreEstimateTotalBar(
      label: 'Total',
      amount: amount,
      actions: (first, second),
    );

CoreEstimateTotalBar _addCostAndPreview({String amount = r'$3,658.62'}) => _bar(
      _button(_firstKey, 'Add cost', withIcon: true),
      _button(_secondKey, 'Preview'),
      amount: amount,
    );

class _LargeTextGrowsLess extends TextScaler {
  const _LargeTextGrowsLess();

  @override
  double scale(double fontSize) =>
      fontSize <= 16 ? fontSize * 2 : 32 + (fontSize - 16);

  @override
  double get textScaleFactor => 2;
}

void main() {
  setUpAll(loadFonts);

  Future<void> pumpBar(
    WidgetTester tester,
    Widget bar, {
    double width = 320,
    TextScaler textScaler = TextScaler.noScaling,
    bool boldText = false,
    double? letterSpacing,
    TextDirection textDirection = TextDirection.ltr,
  }) async {
    tester.view.physicalSize = Size(width, 917);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CoreTheme.light().copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 917),
            textScaler: textScaler,
            boldText: boldText,
            letterSpacingOverride: letterSpacing,
          ),
          child: Directionality(
            textDirection: textDirection,
            child: Scaffold(
              body: const SizedBox.expand(),
              bottomNavigationBar: bar,
            ),
          ),
        ),
      ),
    );
  }

  RenderParagraph paragraphOf(WidgetTester tester, String label) =>
      tester.renderObject<RenderParagraph>(find.text(label));

  double shrinkOf(WidgetTester tester, String label) =>
      tester.getRect(find.text(label)).width /
      paragraphOf(tester, label).size.width;

  double drawnBaselineOf(WidgetTester tester, String label) {
    final paragraph = paragraphOf(tester, label);
    final baseline = paragraph.getDryBaseline(
      paragraph.constraints,
      TextBaseline.alphabetic,
    );
    return tester.getTopLeft(find.text(label)).dy +
        (baseline ?? double.nan) * shrinkOf(tester, label);
  }

  double drawnFontSizeOf(WidgetTester tester, String label) {
    final paragraph = paragraphOf(tester, label);
    final fontSize = paragraph.text.style?.fontSize ?? 0;
    return paragraph.textScaler.scale(fontSize) * shrinkOf(tester, label);
  }

  bool splitsAWord(WidgetTester tester, String label) {
    final paragraph = paragraphOf(tester, label);
    return RegExp(r'\S+').allMatches(label).any((word) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      return boxes.map((box) => box.top).toSet().length != 1;
    });
  }

  void expectSideBySideWithWholeLabels(
    WidgetTester tester,
    Map<Key, String> labels,
  ) {
    expect(tester.takeException(), isNull);
    final first = tester.getRect(find.byKey(_firstKey));
    final second = tester.getRect(find.byKey(_secondKey));
    expect(second.left - first.right, closeTo(CoreSpacing.space3, 0.01));
    expect(second.size, first.size);
    expect(second.top, first.top);

    for (final MapEntry(key: key, value: label) in labels.entries) {
      final button = tester.getRect(find.byKey(key));
      final text = tester.getRect(find.text(label));
      final paragraph = paragraphOf(tester, label);
      expect(splitsAWord(tester, label), isFalse, reason: label);
      expect(
        paragraph.size.height,
        greaterThanOrEqualTo(
          paragraph.getMaxIntrinsicHeight(paragraph.size.width),
        ),
        reason: label,
      );
      expect(text.left - button.left, greaterThanOrEqualTo(8 - 0.05));
      expect(button.right - text.right, greaterThanOrEqualTo(8 - 0.05));
      expect(text.top, greaterThanOrEqualTo(button.top - 0.01));
      expect(text.bottom, lessThanOrEqualTo(button.bottom + 0.01));
      expect(
        drawnFontSizeOf(tester, label),
        greaterThanOrEqualTo(16 - 0.01),
      );
    }
  }

  group('CoreEstimateTotalBar actions', () {
    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 1.3, 1.5, 2.0, 2.5, 3.0]) {
        testWidgets(
            'at $width dp and text $scale both buttons show whole words '
            'side by side', (tester) async {
          await pumpBar(
            tester,
            _addCostAndPreview(),
            width: width,
            textScaler: TextScaler.linear(scale),
          );

          expectSideBySideWithWholeLabels(
            tester,
            {_firstKey: 'Add cost', _secondKey: 'Preview'},
          );
        });
      }
    }

    testWidgets('at text 1.0 the buttons are 48 dp tall on one line',
        (tester) async {
      await pumpBar(tester, _addCostAndPreview());

      expect(tester.getSize(find.byKey(_firstKey)), const Size(138, 48));
      expect(tester.getSize(find.byKey(_secondKey)), const Size(138, 48));
      expect(tester.getSize(find.text('Add cost')).height, 24);
    });

    testWidgets(
        'at 320 dp and text 2.0 Preview has 8 dp sides and full text size',
        (tester) async {
      await pumpBar(
        tester,
        _addCostAndPreview(),
        textScaler: const TextScaler.linear(2),
      );

      final button = tester.getRect(find.byKey(_secondKey));
      final text = tester.getRect(find.text('Preview'));
      final sides = (button.width - text.width) / 2;
      expect(sides, inInclusiveRange(8, 20 - 0.01));
      expect(drawnFontSizeOf(tester, 'Preview'), closeTo(32, 0.001));
      expect(tester.getSize(find.text('Add cost')).height, 96);
      expect(button.height, 96);
    });

    testWidgets(
        'uses 20 dp sides until a word does not fit, then 8 dp for both',
        (tester) async {
      // At one width this label fits on one line with 8 dp sides but not
      // with 20 dp, so its line count shows which padding both buttons use.
      const wrapping = 'aaaa aaaa';
      await pumpBar(
        tester,
        _bar(_button(_firstKey, wrapping), _button(_secondKey, 'Preview')),
        width: 800,
      );
      final lineWidth =
          paragraphOf(tester, wrapping).getMaxIntrinsicWidth(double.infinity);
      final wordWidth =
          paragraphOf(tester, 'Preview').getMinIntrinsicWidth(double.infinity);
      expect(lineWidth, inExclusiveRange(wordWidth + 1, wordWidth + 23));

      double barWidthFor(double content, double sidePadding) =>
          2 * (content + 2 * sidePadding) +
          CoreSpacing.space3 +
          2 * CoreSpacing.space4;
      Future<double> heightAt(double width) async {
        await pumpBar(
          tester,
          _bar(_button(_firstKey, wrapping), _button(_secondKey, 'Preview')),
          width: width,
        );
        return tester.getSize(find.text(wrapping)).height;
      }

      expect(await heightAt(barWidthFor(lineWidth, 20) + 1), 24);
      expect(await heightAt(barWidthFor(lineWidth, 20) - 1), 48);
      expect(await heightAt(barWidthFor(wordWidth, 20) + 1), 48);
      expect(await heightAt(barWidthFor(wordWidth, 20) - 1), 24);
      expect(shrinkOf(tester, 'Preview'), closeTo(1, 0.0001));
      expect(shrinkOf(tester, wrapping), closeTo(1, 0.0001));
    });

    for (final (name, first, second, labels) in [
      (
        'the icon button',
        _button(_firstKey, 'Preview', withIcon: true),
        _button(_secondKey, 'Add'),
        {_firstKey: 'Preview', _secondKey: 'Add'},
      ),
      (
        'the button beside it',
        _button(_firstKey, 'Add', withIcon: true),
        _button(_secondKey, 'Previewing'),
        {_firstKey: 'Add', _secondKey: 'Previewing'},
      ),
      (
        'the second button with the icon',
        _button(_firstKey, 'Add'),
        _button(_secondKey, 'Preview', withIcon: true),
        {_firstKey: 'Add', _secondKey: 'Preview'},
      ),
    ]) {
      testWidgets('both labels shrink together, only as needed, for $name',
          (tester) async {
        await pumpBar(
          tester,
          _bar(first, second),
          textScaler: const TextScaler.linear(2.5),
        );

        expectSideBySideWithWholeLabels(tester, labels);
        final shrinks = [
          for (final label in labels.values) shrinkOf(tester, label),
        ];
        expect(shrinks.first, lessThan(1));
        expect(shrinks.last, closeTo(shrinks.first, 0.0001));

        final tightestSide = labels.entries.map((entry) {
          final button = tester.getRect(find.byKey(entry.key));
          return button.right - tester.getRect(find.text(entry.value)).right;
        }).reduce(math.min);
        expect(tightestSide, closeTo(8, 0.1));
      });
    }

    testWidgets('buttons with fullWidth false still fill half of the row each',
        (tester) async {
      await pumpBar(
        tester,
        _bar(
          const CoreButton(key: _firstKey, label: 'Add cost', fullWidth: false),
          const CoreButton(key: _secondKey, label: 'Preview', fullWidth: false),
        ),
        textScaler: const TextScaler.linear(2),
      );

      expectSideBySideWithWholeLabels(
        tester,
        {_firstKey: 'Add cost', _secondKey: 'Preview'},
      );
      expect(tester.getRect(find.byKey(_firstKey)).left, CoreSpacing.space4);
      expect(
        tester.getRect(find.byKey(_secondKey)).right,
        320 - CoreSpacing.space4,
      );
    });

    testWidgets('a button is as tall as its shrunk label', (tester) async {
      await pumpBar(
        tester,
        _addCostAndPreview(),
        textScaler: const TextScaler.linear(3),
      );

      expect(shrinkOf(tester, 'Add cost'), lessThan(1));
      expect(
        tester.getSize(find.byKey(_firstKey)).height,
        closeTo(tester.getRect(find.text('Add cost')).height, 0.01),
      );
    });

    testWidgets('a kept button fits again when only the other one changes',
        (tester) async {
      const scaler = TextScaler.linear(2.5);
      final kept = _button(_firstKey, 'Add');
      await pumpBar(
        tester,
        _bar(kept, _button(_secondKey, 'View')),
        textScaler: scaler,
      );
      expect(shrinkOf(tester, 'Add'), closeTo(1, 0.0001));

      await pumpBar(
        tester,
        _bar(kept, _button(_secondKey, 'Previewing')),
        textScaler: scaler,
      );
      expect(
        shrinkOf(tester, 'Add'),
        closeTo(shrinkOf(tester, 'Previewing'), 0.0001),
      );
      expect(shrinkOf(tester, 'Add'), lessThan(1));
    });

    testWidgets('keeps the icon at its own size when the labels shrink',
        (tester) async {
      await pumpBar(tester, _addCostAndPreview());
      final iconSize = tester.getSize(find.byKey(_iconKey));

      await pumpBar(
        tester,
        _addCostAndPreview(),
        textScaler: const TextScaler.linear(3),
      );

      expect(shrinkOf(tester, 'Preview'), lessThan(1));
      expect(tester.getRect(find.byKey(_iconKey)).size, iconSize);
    });

    testWidgets('text stops shrinking at 16 dp', (tester) async {
      const longWord = 'Kostenvoranschlagspositionen';
      await pumpBar(
        tester,
        _bar(_button(_firstKey, longWord), _button(_secondKey, 'Preview')),
        textScaler: const TextScaler.linear(2),
      );

      expect(tester.takeException(), isNull);
      expect(drawnFontSizeOf(tester, longWord), closeTo(16, 0.01));
      expect(drawnFontSizeOf(tester, 'Preview'), closeTo(16, 0.01));
      expect(
        tester.getTopLeft(find.byKey(_secondKey)).dy,
        tester.getTopLeft(find.byKey(_firstKey)).dy,
      );
    });

    testWidgets('text already smaller than 16 dp is not enlarged',
        (tester) async {
      await pumpBar(
        tester,
        _addCostAndPreview(),
        textScaler: const TextScaler.linear(0.8),
      );

      expect(drawnFontSizeOf(tester, 'Preview'), closeTo(12.8, 0.01));
      expect(tester.takeException(), isNull);
    });

    for (final (name, scaler, bold, letterSpacing) in [
      ('bold text', const TextScaler.linear(2), true, null),
      ('bold text at 3.0', const TextScaler.linear(3), true, null),
      ('wide letter spacing', const TextScaler.linear(2), false, 4.0),
      ('a non-linear text scaler', const _LargeTextGrowsLess(), false, null),
    ]) {
      testWidgets('words stay whole with $name', (tester) async {
        await pumpBar(
          tester,
          _addCostAndPreview(),
          textScaler: scaler,
          boldText: bold,
          letterSpacing: letterSpacing,
        );

        expectSideBySideWithWholeLabels(
          tester,
          {_firstKey: 'Add cost', _secondKey: 'Preview'},
        );
      });
    }

    testWidgets('fits again when a label changes on rebuild', (tester) async {
      const scaler = TextScaler.linear(2.5);
      await pumpBar(
        tester,
        _bar(_button(_firstKey, 'Add'), _button(_secondKey, 'View')),
        textScaler: scaler,
      );
      expect(shrinkOf(tester, 'Add'), closeTo(1, 0.0001));

      await pumpBar(
        tester,
        _bar(_button(_firstKey, 'Add'), _button(_secondKey, 'Previewing')),
        textScaler: scaler,
      );
      expect(shrinkOf(tester, 'Add'), lessThan(1));
      expect(
        shrinkOf(tester, 'Add'),
        closeTo(shrinkOf(tester, 'Previewing'), 0.0001),
      );

      await pumpBar(
        tester,
        _bar(_button(_firstKey, 'Add'), _button(_secondKey, 'View')),
        textScaler: scaler,
      );
      expect(shrinkOf(tester, 'Add'), closeTo(1, 0.0001));
    });

    for (final scale in [1.0, 2.0, 3.0]) {
      testWidgets('gives the same height inside IntrinsicHeight at $scale',
          (tester) async {
        final scaler = TextScaler.linear(scale);
        final bar = _addCostAndPreview(amount: r'$36.62');
        await pumpBar(tester, bar, textScaler: scaler);
        final barFinder = find.byKey(CoreEstimateTotalBar.barKey);
        final height = tester.getSize(barFinder).height;
        final box = tester.renderObject<RenderBox>(barFinder);
        expect(
          box.getDryLayout(const BoxConstraints(maxWidth: 320)).height,
          height,
        );

        await pumpBar(
          tester,
          IntrinsicHeight(child: bar),
          textScaler: scaler,
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(barFinder).height, height);
      });
    }

    for (final scale in [1.0, 3.0]) {
      testWidgets(
          'at its narrowest and widest own width no word splits at $scale',
          (tester) async {
        final pair = SideBySideButtons(
          first: _button(_firstKey, 'Add cost', withIcon: true),
          second: _button(_secondKey, 'Preview'),
        );
        Future<void> pumpPair([double? width]) => pumpBar(
              tester,
              Align(
                alignment: Alignment.bottomLeft,
                heightFactor: 1,
                child: width == null
                    ? IntrinsicWidth(child: pair)
                    : SizedBox(width: width, child: pair),
              ),
              width: 1000,
              textScaler: TextScaler.linear(scale),
            );

        await pumpPair();
        expect(shrinkOf(tester, 'Add cost'), closeTo(1, 0.0001));
        final oneLine = paragraphOf(tester, 'Add cost');
        expect(
          oneLine.size.height,
          oneLine.getMaxIntrinsicHeight(double.infinity),
        );

        final narrowest = tester
            .renderObject<RenderBox>(find.byType(SideBySideButtons))
            .getMinIntrinsicWidth(double.infinity);
        await pumpPair(narrowest);
        expectSideBySideWithWholeLabels(
          tester,
          {_firstKey: 'Add cost', _secondKey: 'Preview'},
        );
        expect(drawnFontSizeOf(tester, 'Preview'), closeTo(16, 0.05));
      });
    }

    testWidgets('lines up with text beside it on the drawn baseline',
        (tester) async {
      const rowKey = Key('row');
      await pumpBar(
        tester,
        Row(
          key: rowKey,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            const Text('Total'),
            SizedBox(
              width: 288,
              child: SideBySideButtons(
                first: _button(_firstKey, 'Preview'),
                second: _button(_secondKey, 'Preview it'),
              ),
            ),
          ],
        ),
        width: 600,
        textScaler: const TextScaler.linear(3),
      );

      expect(shrinkOf(tester, 'Preview'), lessThan(1));
      final buttonBaselines = [
        drawnBaselineOf(tester, 'Preview'),
        drawnBaselineOf(tester, 'Preview it'),
      ];
      expect(
        drawnBaselineOf(tester, 'Total'),
        closeTo(buttonBaselines.reduce(math.min), 0.01),
      );
      final row = tester.renderObject<RenderBox>(find.byKey(rowKey));
      expect(row.getDryLayout(row.constraints), row.size);
    });

    testWidgets('the first button is on the right in right-to-left text',
        (tester) async {
      await pumpBar(
        tester,
        _addCostAndPreview(),
        textScaler: const TextScaler.linear(3),
        textDirection: TextDirection.rtl,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(_firstKey)).left,
        greaterThan(tester.getRect(find.byKey(_secondKey)).right),
      );
    });

    for (final scale in [1.0, 3.0]) {
      testWidgets('a tap on each button reaches only that button at $scale',
          (tester) async {
        final taps = <String>[];
        await pumpBar(
          tester,
          _bar(
            _button(
              _firstKey,
              'Add cost',
              withIcon: true,
              onPressed: () => taps.add('add'),
            ),
            _button(
              _secondKey,
              'Preview',
              onPressed: () => taps.add('preview'),
            ),
          ),
          textScaler: TextScaler.linear(scale),
        );

        final first = tester.getRect(find.byKey(_firstKey));
        await tester.tap(find.text('Add cost'));
        await tester.tapAt(first.centerRight - const Offset(2, 0));
        await tester.tapAt(first.centerRight + const Offset(2, 0));
        await tester.tap(find.text('Preview'));

        expect(taps, ['add', 'add', 'preview']);
      });
    }

    for (final (name, wrong) in [
      (
        'a child',
        const CoreButton(semanticsLabel: 'Add', child: SizedBox.shrink()),
      ),
      (
        'a medium size',
        const CoreButton(label: 'Add', size: CoreButtonSize.medium),
      ),
      (
        'the social variant',
        const CoreButton(label: 'Add', variant: CoreButtonVariant.social),
      ),
      ('spaceOut', const CoreButton(label: 'Add', spaceOut: true)),
    ]) {
      testWidgets('a button with $name fails an assert', (tester) async {
        await pumpBar(tester, _bar(wrong, _button(_secondKey, 'Preview')));
        expect(tester.takeException(), isAssertionError);

        await pumpBar(tester, _bar(_button(_firstKey, 'Add'), wrong));
        expect(tester.takeException(), isAssertionError);
      });
    }
  });
}
