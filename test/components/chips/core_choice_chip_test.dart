import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';
import 'package:ripplearc_coreui/src/components/chips/parts/word_fit.dart';

import '../../load_fonts.dart';
import '../../painted_pixels.dart' hide pixelAt;
import '../../utils/pixel_reader.dart';
import '../../utils/test_harness.dart';

const _boundaryKey = Key('boundary');

ThemeData _theme({bool dark = false}) =>
    (dark ? CoreTheme.dark() : CoreTheme.light()).copyWith(
      textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
    );

Widget _cell(Widget chip, {double width = 121, double textScale = 1}) =>
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: SizedBox(width: width, child: chip),
      ),
    );

Finder _pill([Finder? chip]) => chip == null
    ? find.byKey(CoreChoiceChip.pillKey)
    : find.descendant(of: chip, matching: find.byKey(CoreChoiceChip.pillKey));

BoxDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_pill()).decoration as BoxDecoration;

Border _border(WidgetTester tester) => _decoration(tester).border as Border;

TextStyle _style(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

Future<int> _paintedAround(
  WidgetTester tester,
  Rect pill,
  Color page,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundaryKey),
  );
  final origin = tester.getTopLeft(find.byKey(_boundaryKey));
  final shape = RRect.fromRectAndRadius(
    pill,
    Radius.circular(pill.height / 2),
  ).inflate(1);
  final counted = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    var count = 0;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        if (shape.contains(origin + Offset(x + 0.5, y + 0.5))) continue;
        final i = (y * image.width + x) * 4;
        final argb = data!.getUint8(i + 3) << 24 |
            data.getUint8(i) << 16 |
            data.getUint8(i + 1) << 8 |
            data.getUint8(i + 2);
        if (argb != page.toARGB32()) count++;
      }
    }
    image.dispose();
    return count;
  });
  return counted!;
}

const _longWord = 'Überstundenzuschlag';

double _drawnScale(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .getTransformTo(
      tester.renderObject(find.ancestor(
        of: find.text(text),
        matching: find.byType(WordFit),
      )),
    )
    .storage[0];

Future<void> _pumpNarrow(
  WidgetTester tester,
  String label, {
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    buildTestApp(
      Directionality(
        textDirection: direction,
        child: RepaintBoundary(
          key: _boundaryKey,
          child: ColoredBox(
            color: AppColorsExtension.create().pageBackground,
            child: _cell(
              CoreChoiceChip(label: label, selected: false, onTap: () {}),
              width: 91,
              textScale: textScale,
            ),
          ),
        ),
      ),
      theme: _theme(),
    ),
  );
}

Future<({double darkest, double left, double right})> _ink(
  WidgetTester tester,
  Rect area,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundaryKey),
  );
  final local = area.shift(-tester.getTopLeft(find.byKey(_boundaryKey)));
  final read = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    var darkest = 255.0, left = double.infinity, right = 0.0;
    for (var y = local.top.ceil(); y < local.bottom.floor(); y++) {
      for (var x = local.left.ceil(); x < local.right.floor(); x++) {
        final red = data!.getUint8((y * image.width + x) * 4).toDouble();
        if (red < darkest) darkest = red;
        if (red > 200) continue;
        if (x < left) left = x.toDouble();
        if (x > right) right = x.toDouble();
      }
    }
    image.dispose();
    return (darkest: darkest, left: left, right: right);
  });
  return read!;
}

void main() {
  setUpAll(loadFonts);

  group('CoreChoiceChip content', () {
    testWidgets('a blank detail draws the one-line chip', (tester) async {
      for (final detail in [null, '', '   ']) {
        await tester.pumpWidget(
          buildTestApp(
            _cell(
              CoreChoiceChip(
                label: '10%',
                detail: detail,
                selected: false,
                onTap: () {},
              ),
            ),
            theme: _theme(),
          ),
        );

        expect(tester.getSize(_pill()).height, 44, reason: 'detail: "$detail"');
      }
    });

    testWidgets('a 0% detail is shown', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(
              label: 'Labor',
              detail: '0%',
              selected: true,
              onTap: () {},
            ),
          ),
          theme: _theme(),
        ),
      );

      expect(find.text('0%'), findsOneWidget);
      expect(tester.getSize(_pill()).height, 52);
    });

    testWidgets('draws the name over the rate, centred', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(
              label: 'Materials',
              detail: '20%',
              selected: true,
              onTap: () {},
            ),
          ),
          theme: _theme(),
        ),
      );

      final pill = tester.getRect(_pill());
      final name = tester.getRect(find.text('Materials'));
      final rate = tester.getRect(find.text('20%'));
      expect(rate.top, name.bottom);
      expect(name.top - pill.top, 4);
      expect(pill.bottom - rate.bottom, 4);
      expect(name.center.dx, moreOrLessEquals(pill.center.dx, epsilon: 0.01));
      expect(rate.center.dx, moreOrLessEquals(pill.center.dx, epsilon: 0.01));
      expect(tester.getSize(find.byType(CoreChoiceChip)).height, 52);
    });

    for (final label in ['', '   ']) {
      testWidgets('a blank label fails an assert ("$label")', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreChoiceChip(label: label, selected: false, onTap: () {}),
            theme: _theme(),
          ),
        );

        expect(tester.takeException(), isAssertionError);
      });

      testWidgets('a blank semanticLabel fails an assert ("$label")', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreChoiceChip(
              label: '10%',
              semanticLabel: label,
              selected: false,
              onTap: () {},
            ),
            theme: _theme(),
          ),
        );

        expect(tester.takeException(), isAssertionError);
      });
    }
  });

  group('CoreChoiceChip size and tap', () {
    testWidgets('a one-line chip is a 44 dp pill in a 48 dp box', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(label: '10%', selected: false, onTap: () {}),
          ),
          theme: _theme(),
        ),
      );

      expect(tester.getSize(find.byType(CoreChoiceChip)), const Size(121, 48));
      expect(tester.getSize(_pill()), const Size(121, 44));
      expect(
        tester.getCenter(_pill()),
        tester.getCenter(find.byType(CoreChoiceChip)),
      );
    });

    testWidgets('the 48 dp tap box reaches 2 dp above and below the 44 dp pill',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(label: '10%', selected: false, onTap: () => taps++),
          ),
          theme: _theme(),
        ),
      );
      final pill = tester.getRect(_pill());

      await tester.tapAt(Offset(pill.center.dx, pill.top - 1.5));
      await tester.tapAt(Offset(pill.center.dx, pill.bottom + 1.5));
      await tester.tapAt(Offset(pill.left + 1, pill.center.dy));
      await tester.tapAt(Offset(pill.right - 1, pill.center.dy));
      expect(taps, 4);

      await tester.tapAt(Offset(pill.center.dx, pill.top - 2.5));
      await tester.tapAt(Offset(pill.center.dx, pill.bottom + 2.5));
      await tester.tapAt(Offset(pill.left - 1, pill.center.dy));
      await tester.tapAt(Offset(pill.right + 1, pill.center.dy));
      expect(taps, 4);
    });

    testWidgets('three chips fill a 3-column grid with 8 dp gaps', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const cell = (412 - 2 * 16 - 2 * 8) / 3;
      final labels = ['0%', '10%', '15%', '20%', r'$ amount', 'Other %'];

      await tester.pumpWidget(
        buildTestApp(
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CoreSpacing.space4,
            ),
            child: Wrap(
              spacing: CoreSpacing.space2,
              runSpacing: CoreSpacing.space1,
              children: [
                for (final label in labels)
                  SizedBox(
                    width: cell,
                    child: CoreChoiceChip(
                      key: ValueKey(label),
                      label: label,
                      selected: label == '0%',
                      onTap: () {},
                    ),
                  ),
              ],
            ),
          ),
          theme: _theme(),
        ),
      );

      Rect pillOf(String label) =>
          tester.getRect(_pill(find.byKey(ValueKey(label))));
      for (final label in labels) {
        expect(pillOf(label).width, moreOrLessEquals(cell, epsilon: 0.01));
      }
      expect(pillOf('10%').left - pillOf('0%').right,
          moreOrLessEquals(8, epsilon: 0.01));
      expect(pillOf('20%').top - pillOf('0%').bottom,
          moreOrLessEquals(8, epsilon: 0.01));
      expect(pillOf('15%').right, moreOrLessEquals(412 - 16, epsilon: 0.01));
    });

    testWidgets('calls onTap once per tap, also when it is already selected', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(
              label: r'$ amount',
              selected: true,
              onTap: () => taps++,
            ),
          ),
          theme: _theme(),
        ),
      );

      await tester.tap(find.text(r'$ amount'));
      expect(taps, 1);
      await tester.tap(find.text(r'$ amount'));
      expect(taps, 2);
    });

    testWidgets('a tap that removes the chip throws nothing', (tester) async {
      var isShown = true;
      await tester.pumpWidget(
        buildTestApp(
          StatefulBuilder(
            builder: (context, setState) => isShown
                ? CoreChoiceChip(
                    label: 'Other %',
                    selected: false,
                    onTap: () => setState(() => isShown = false),
                  )
                : const Text('form'),
          ),
          theme: _theme(),
        ),
      );

      await tester.tap(find.text('Other %'));
      await tester.pumpAndSettle();

      expect(find.text('form'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a chip in a Row keeps a 48 dp tap box', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CoreChoiceChip(label: '1', selected: false, onTap: () {}),
            ],
          ),
          theme: _theme(),
        ),
      );

      final size = tester.getSize(find.byType(CoreChoiceChip));
      expect(tester.takeException(), isNull);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, 48);
      expect(tester.getSize(_pill()).height, 44);
    });

    testWidgets('a key press that removes the chip throws nothing', (
      tester,
    ) async {
      var isShown = true;
      await tester.pumpWidget(
        buildTestApp(
          StatefulBuilder(
            builder: (context, setState) => isShown
                ? CoreChoiceChip(
                    label: 'Other %',
                    selected: false,
                    onTap: () => setState(() => isShown = false),
                  )
                : const Text('form'),
          ),
          theme: _theme(),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('form'), findsOneWidget);
      expect(tester.takeException(), isNull);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(() => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('removing a held chip throws nothing', (tester) async {
      final isShown = ValueNotifier<bool>(true);
      addTearDown(isShown.dispose);
      await tester.pumpWidget(
        buildTestApp(
          ValueListenableBuilder<bool>(
            valueListenable: isShown,
            builder: (context, shown, _) => shown
                ? CoreChoiceChip(label: '10%', selected: false, onTap: () {})
                : const Text('form'),
          ),
          theme: _theme(),
        ),
      );

      final gesture = await tester.startGesture(tester.getCenter(_pill()));
      await tester.pump(const Duration(milliseconds: 200));
      isShown.value = false;
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('form'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('CoreChoiceChip large text', () {
    // One line of 14/20 is 30 dp at 150 % and 40 dp at 200 %, plus 8 dp above
    // and below. 14/20 over 16/24 is 66 dp and 88 dp, plus 4 dp.
    for (final (scale, oneLine, twoLines) in [(1.5, 46, 74), (2.0, 56, 96)]) {
      testWidgets('grows at ${scale}x text without overflow', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _cell(
                  CoreChoiceChip(
                    key: const ValueKey('one'),
                    label: '20%',
                    selected: false,
                    onTap: () {},
                  ),
                  textScale: scale,
                ),
                _cell(
                  CoreChoiceChip(
                    key: const ValueKey('two'),
                    label: 'Labor',
                    detail: '20%',
                    selected: true,
                    onTap: () {},
                  ),
                  textScale: scale,
                ),
              ],
            ),
            theme: _theme(),
          ),
        );

        double heightOf(String key) =>
            tester.getSize(_pill(find.byKey(ValueKey(key)))).height;
        expect(tester.takeException(), isNull);
        expect(heightOf('one'), oneLine);
        expect(heightOf('two'), twoLines);
      });
    }

    for (final (label, detail) in [
      (r'$1,654,321.00', null),
      (r'+ $1,654,321.00', null),
      ('Labor', r'$1,654,321.00'),
      ('Equipment', '10%'),
      ('Rental equipment', null),
    ]) {
      final long =
          detail == null || detail.length < label.length ? label : detail;
      testWidgets('"$long" shrinks at 200% text and splits no word', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(
            _cell(
              CoreChoiceChip(
                label: label,
                detail: detail,
                selected: true,
                onTap: () {},
              ),
              textScale: 2,
            ),
            theme: _theme(),
          ),
        );

        final paragraph = tester.renderObject<RenderParagraph>(find.text(long));
        var start = 0;
        for (final word in long.split(' ')) {
          final boxes = paragraph.getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: start + word.length),
          );
          expect(
            boxes.map((box) => box.top).toSet(),
            hasLength(1),
            reason: word,
          );
          start += word.length + 1;
        }
        final pill = tester.getRect(_pill());
        final text = tester.getRect(find.text(long));
        expect(text.width, lessThan(paragraph.size.width));
        expect(text.left, greaterThanOrEqualTo(pill.left));
        expect(text.right, lessThanOrEqualTo(pill.right));
      });
    }

    testWidgets('words wrap between them at 200% text', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(
              label: r'$ amount',
              selected: true,
              onTap: () {},
            ),
            textScale: 2,
          ),
          theme: _theme(),
        ),
      );

      final paragraph =
          tester.renderObject<RenderParagraph>(find.text(r'$ amount'));
      final word = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 2, extentOffset: 8),
      );
      final dollar = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          )
          .single;
      expect(paragraph.size.height, 80);
      expect(
        (dollar.left + dollar.right) / 2,
        moreOrLessEquals(paragraph.size.width / 2, epsilon: 0.5),
      );
      expect(word.map((box) => box.top).toSet(), hasLength(1));
    });

    testWidgets('a shrunk line paints inside the pill', (tester) async {
      final colors = AppColorsExtension.create();
      await tester.pumpWidget(
        buildTestApp(
          RepaintBoundary(
            key: _boundaryKey,
            child: ColoredBox(
              color: colors.pageBackground,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: _cell(
                  CoreChoiceChip(
                    label: 'Rental equipment',
                    selected: false,
                    onTap: () {},
                  ),
                  textScale: 2,
                ),
              ),
            ),
          ),
          theme: _theme(),
        ),
      );

      final pill = tester.getRect(_pill());
      final text = tester.getRect(find.text('Rental equipment'));
      final boundary = find.byKey(_boundaryKey);
      for (var x = pill.right + 1; x < pill.right + 24; x += 2) {
        for (var y = text.top; y < pill.bottom; y += 4) {
          final point = Offset(x, y);
          expect(
            await pixelAt(tester, boundary, point),
            colors.pageBackground.toARGB32(),
            reason: '$point',
          );
        }
      }
    });

    testWidgets('a child of no size gets a finite paint transform', (
      tester,
    ) async {
      const childKey = Key('empty_child');
      await tester.pumpWidget(
        const Center(child: WordFit(child: SizedBox.shrink(key: childKey))),
      );

      final child = tester.renderObject(find.byKey(childKey));
      final transform = child.getTransformTo(null).storage;

      expect(tester.takeException(), isNull);
      expect(transform.every((value) => value.isFinite), isTrue);
    });

    testWidgets('answers every layout question with the size it draws', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(
              label: 'Rental equipment',
              selected: false,
              onTap: () {},
            ),
            textScale: 2,
          ),
          theme: _theme(),
        ),
      );

      final chip = tester.renderObject<RenderBox>(find.byType(CoreChoiceChip));
      const cell = BoxConstraints.tightFor(width: 121);
      expect(chip.getDryLayout(cell), chip.size);
      expect(chip.getMinIntrinsicHeight(121), chip.size.height);
      expect(chip.getMaxIntrinsicHeight(121), chip.size.height);

      final text = find.text('Rental equipment');
      final fit = tester.renderObject<RenderBox>(
        find.ancestor(of: text, matching: find.byType(WordFit)),
      );
      final paragraph = tester.renderObject<RenderParagraph>(text);
      final scale = tester.getRect(text).width / paragraph.size.width;
      final baseline = paragraph.getDryBaseline(
        BoxConstraints(maxWidth: paragraph.size.width),
        TextBaseline.alphabetic,
      )!;
      // The cell less the pill's 8 dp of padding on each side.
      const line = BoxConstraints(maxWidth: 105);
      expect(scale, lessThan(1));
      expect(
        fit.size.height,
        moreOrLessEquals(tester.getRect(text).height, epsilon: 0.001),
      );
      expect(fit.getDryLayout(line), fit.size);
      expect(
        fit.getDryBaseline(line, TextBaseline.alphabetic),
        moreOrLessEquals(baseline * scale, epsilon: 0.01),
      );
    });

    testWidgets('sits in an IntrinsicHeight row with a shorter chip', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          Center(
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final label in ['Rental equipment', '10%'])
                    _cell(
                      CoreChoiceChip(
                        key: ValueKey(label),
                        label: label,
                        selected: false,
                        onTap: () {},
                      ),
                      textScale: 2,
                    ),
                ],
              ),
            ),
          ),
          theme: _theme(),
        ),
      );

      double heightOf(String label) =>
          tester.getSize(find.byKey(ValueKey(label))).height;
      expect(tester.takeException(), isNull);
      expect(heightOf('10%'), heightOf('Rental equipment'));
      expect(heightOf('Rental equipment'), greaterThan(56));
    });

    testWidgets('lines up on its baseline with a shrunk line', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              _cell(
                CoreChoiceChip(
                  label: 'Rental equipment',
                  selected: false,
                  onTap: () {},
                ),
                textScale: 2,
              ),
              const Text('Ref'),
            ],
          ),
          theme: _theme(),
        ),
      );

      double baselineOf(String text) {
        final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
        final rect = tester.getRect(find.text(text));
        final baseline = paragraph.getDryBaseline(
          BoxConstraints(maxWidth: paragraph.size.width),
          TextBaseline.alphabetic,
        )!;
        return rect.top + baseline * rect.height / paragraph.size.height;
      }

      expect(
        baselineOf('Rental equipment'),
        moreOrLessEquals(baselineOf('Ref'), epsilon: 0.5),
      );
    });
  });

  group('CoreChoiceChip looks', () {
    testWidgets('a chip that is not selected is white with a thin grey border',
        (
      tester,
    ) async {
      final colors = AppColorsExtension.create();
      final typography = AppTypographyExtension.create();
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(label: '10%', selected: false, onTap: () {}),
          ),
          theme: _theme(),
        ),
      );

      expect(_decoration(tester).color, colors.pageBackground);
      expect(_border(tester).top.color, colors.lineMid);
      expect(_border(tester).top.width, 1);
      expect(_decoration(tester).borderRadius, BorderRadius.circular(22));
      expect(_style(tester, '10%').color, colors.textDark);
      expect(_style(tester, '10%').fontWeight,
          typography.bodyMediumRegular.fontWeight);
    });

    testWidgets('a selected chip is blue with a 2 dp teal border', (
      tester,
    ) async {
      final colors = AppColorsExtension.create();
      final typography = AppTypographyExtension.create();
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(label: '10%', selected: true, onTap: () {}),
          ),
          theme: _theme(),
        ),
      );

      expect(_decoration(tester).color, colors.chipBlue);
      expect(_border(tester).top.color, colors.textLink);
      expect(_border(tester).top.width, 2);
      expect(_style(tester, '10%').color, colors.textLink);
      expect(_style(tester, '10%').fontWeight,
          typography.bodyMediumSemiBold.fontWeight);
    });

    testWidgets('a category chip draws a 14 dp name over a 16 dp bold rate', (
      tester,
    ) async {
      final colors = AppColorsExtension.create();
      final typography = AppTypographyExtension.create();
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(
              label: 'Materials',
              detail: '20%',
              selected: false,
              onTap: () {},
            ),
          ),
          theme: _theme(),
        ),
      );

      expect(_decoration(tester).borderRadius, BorderRadius.circular(26));
      expect(_style(tester, 'Materials').fontSize,
          typography.bodyMediumRegular.fontSize);
      expect(_style(tester, 'Materials').fontWeight,
          typography.bodyMediumRegular.fontWeight);
      expect(_style(tester, '20%').fontSize,
          typography.bodyLargeSemiBold.fontSize);
      expect(_style(tester, '20%').fontWeight,
          typography.bodyLargeSemiBold.fontWeight);
      expect(_style(tester, 'Materials').color, colors.textDark);
      expect(_style(tester, '20%').color, colors.textDark);
    });

    testWidgets('a selected category chip keeps its weights and turns teal', (
      tester,
    ) async {
      final colors = AppColorsExtension.create();
      final typography = AppTypographyExtension.create();
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(
              label: 'Materials',
              detail: '20%',
              selected: true,
              onTap: () {},
            ),
          ),
          theme: _theme(),
        ),
      );

      expect(_style(tester, 'Materials').color, colors.textLink);
      expect(_style(tester, 'Materials').fontWeight,
          typography.bodyMediumRegular.fontWeight);
      expect(_style(tester, '20%').color, colors.textLink);
      expect(_style(tester, '20%').fontWeight,
          typography.bodyLargeSemiBold.fontWeight);
    });

    testWidgets('selected text and border meet contrast in both themes', (
      tester,
    ) async {
      for (final dark in [false, true]) {
        final colors = dark
            ? AppColorsExtension.createDark()
            : AppColorsExtension.create();
        await tester.pumpWidget(
          buildTestApp(
            _cell(
              CoreChoiceChip(label: '10%', selected: true, onTap: () {}),
            ),
            theme: _theme(dark: dark),
          ),
        );
        await tester.pumpAndSettle();

        final fill = _decoration(tester).color!;
        expect(fill, colors.chipBlue);
        expect(_style(tester, '10%').color, colors.textLink);
        expect(_border(tester).top.color, colors.textLink);
        expect(contrast(_style(tester, '10%').color!, fill),
            greaterThanOrEqualTo(4.5));
        expect(contrast(_border(tester).top.color, colors.pageBackground),
            greaterThanOrEqualTo(3));
        expect(
            contrast(_border(tester).top.color, fill), greaterThanOrEqualTo(3));
      }
    });

    testWidgets('a disabled chip draws the library Disable look', (
      tester,
    ) async {
      final colors = AppColorsExtension.create();
      for (final selected in [false, true]) {
        await tester.pumpWidget(
          buildTestApp(
            _cell(
              CoreChoiceChip(label: '10%', selected: selected, onTap: null),
            ),
            theme: _theme(),
          ),
        );

        expect(_border(tester).top.color, colors.lineLight);
        expect(_border(tester).top.width, selected ? 2 : 1);
        expect(
          _decoration(tester).color,
          selected ? colors.chipBlue : colors.pageBackground,
        );
        expect(_style(tester, '10%').color, colors.textDisable);
      }
    });

    testWidgets('redraws when the selection or detail changes', (tester) async {
      final colors = AppColorsExtension.create();
      Future<void> pump({required bool selected, String? detail}) =>
          tester.pumpWidget(
            buildTestApp(
              _cell(
                CoreChoiceChip(
                  label: 'Labor',
                  detail: detail,
                  selected: selected,
                  onTap: () {},
                ),
              ),
              theme: _theme(),
            ),
          );

      await pump(selected: false);
      expect(tester.getSize(_pill()).height, 44);

      await pump(selected: true, detail: r'$200');
      expect(tester.getSize(_pill()).height, 52);
      expect(find.text(r'$200'), findsOneWidget);
      expect(_border(tester).top.color, colors.textLink);

      await pump(selected: true);
      expect(tester.getSize(_pill()).height, 44);
      expect(find.text(r'$200'), findsNothing);
    });
  });

  group('CoreChoiceChip press', () {
    for (final (selected, dark) in [
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    ]) {
      final state = '${selected ? 'selected ' : ''}'
          '${dark ? 'dark' : 'light'}';
      testWidgets('a press tints the $state pill, not the box around it', (
        tester,
      ) async {
        final colors = dark
            ? AppColorsExtension.createDark()
            : AppColorsExtension.create();
        final rest = selected ? colors.chipBlue : colors.pageBackground;
        final pressed = colors.backgroundGrayMid;
        // Unlike any fill of the chip, so paint outside the pill shows.
        final surround = colors.textError;
        await tester.pumpWidget(
          buildTestApp(
            RepaintBoundary(
              key: _boundaryKey,
              child: ColoredBox(
                color: surround,
                child: _cell(
                  CoreChoiceChip(
                    label: '10%',
                    selected: selected,
                    onTap: () {},
                  ),
                ),
              ),
            ),
            theme: _theme(dark: dark),
          ),
        );
        await tester.pumpAndSettle();
        final pill = tester.getRect(_pill());
        final inPill = Offset(pill.left + 8, pill.center.dy);
        // Inside the 48 dp tap box but outside the round pill.
        final outside = [
          Offset(pill.center.dx, pill.top - 1),
          Offset(pill.center.dx, pill.bottom + 1),
          Offset(pill.left + 1, pill.top + 1),
          Offset(pill.right - 2, pill.bottom - 2),
        ];
        final boundary = find.byKey(_boundaryKey);

        final gesture = await tester.startGesture(pill.center);
        // Three frames: the first frame of an animated ink draws nothing yet.
        for (var frame = 0; frame < 3; frame++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        expect(await pixelAt(tester, boundary, inPill), pressed.toARGB32());
        for (final point in outside) {
          expect(
            await pixelAt(tester, boundary, point),
            surround.toARGB32(),
            reason: '$point',
          );
        }

        await gesture.up();
        await tester.pumpAndSettle();
        expect(await pixelAt(tester, boundary, inPill), rest.toARGB32());
      });
    }

    testWidgets('a press sparkles nowhere around the pill', (tester) async {
      // Material 3's default splash draws white sparkles whatever colour it is
      // given. Loading its shader here makes it draw in the test.
      await tester.runAsync(
        () => ui.FragmentProgram.fromAsset('shaders/ink_sparkle.frag'),
      );
      final colors = AppColorsExtension.createDark();
      await tester.pumpWidget(
        buildTestApp(
          RepaintBoundary(
            key: _boundaryKey,
            child: ColoredBox(
              color: colors.pageBackground,
              child: _cell(
                CoreChoiceChip(label: '10%', selected: false, onTap: () {}),
              ),
            ),
          ),
          theme: _theme(dark: true).copyWith(
            splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final pill = tester.getRect(_pill());

      final gesture = await tester.startGesture(pill.center);
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          await _paintedAround(tester, pill, colors.pageBackground),
          0,
          reason: 'frame $frame',
        );
      }
      await gesture.up();
    });

    testWidgets('a cancelled press leaves no press look', (tester) async {
      final colors = AppColorsExtension.create();
      await tester.pumpWidget(
        buildTestApp(
          _cell(
            CoreChoiceChip(label: '10%', selected: false, onTap: () {}),
          ),
          theme: _theme(),
        ),
      );

      final gesture = await tester.startGesture(tester.getCenter(_pill()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_decoration(tester).color, isNot(colors.pageBackground));
      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(_decoration(tester).color, colors.pageBackground);
    });

    testWidgets('disabling a held chip throws nothing and drops the press look',
        (tester) async {
      final colors = AppColorsExtension.create();
      final isEnabled = ValueNotifier<bool>(true);
      addTearDown(isEnabled.dispose);
      await tester.pumpWidget(
        buildTestApp(
          ValueListenableBuilder<bool>(
            valueListenable: isEnabled,
            builder: (context, enabled, _) => _cell(
              CoreChoiceChip(
                label: '10%',
                selected: false,
                onTap: enabled ? () {} : null,
              ),
            ),
          ),
          theme: _theme(),
        ),
      );

      final gesture = await tester.startGesture(tester.getCenter(_pill()));
      await tester.pump(const Duration(milliseconds: 200));
      isEnabled.value = false;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_decoration(tester).color, colors.pageBackground);
      await gesture.up();
      await tester.pumpAndSettle();

      isEnabled.value = true;
      await tester.pumpAndSettle();
      expect(_decoration(tester).color, colors.pageBackground);
    });
  });

  group('CoreChoiceChip smallest size', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a long word is drawn at 10 dp at ${scale}x text', (
        tester,
      ) async {
        await _pumpNarrow(tester, _longWord, textScale: scale);

        expect(14 * scale * _drawnScale(tester, _longWord), closeTo(10, 0.01));
      });
    }

    testWidgets('the smallest size follows a text size change', (tester) async {
      await _pumpNarrow(tester, _longWord);
      await _pumpNarrow(tester, _longWord, textScale: 2);

      expect(28 * _drawnScale(tester, _longWord), closeTo(10, 0.01));
    });

    testWidgets('text already under 10 dp is not scaled up', (tester) async {
      await _pumpNarrow(tester, _longWord, textScale: 0.5);

      expect(_drawnScale(tester, _longWord), 1);
    });

    testWidgets('an amount keeps shrinking under 10 dp and stays whole', (
      tester,
    ) async {
      const amount = r'$1,654,321,000,000.00';
      await _pumpNarrow(tester, amount);

      expect(14 * _drawnScale(tester, amount), lessThan(10));
      final pill = tester.getRect(_pill());
      final text = tester.getRect(find.text(amount));
      expect(text.left, greaterThanOrEqualTo(pill.left));
      expect(text.right, lessThanOrEqualTo(pill.right));
    });

    for (final direction in TextDirection.values) {
      testWidgets('a cut word fades at its end only (${direction.name})', (
        tester,
      ) async {
        final other = direction == TextDirection.ltr
            ? TextDirection.rtl
            : TextDirection.ltr;
        await _pumpNarrow(tester, _longWord, direction: other);
        await _pumpNarrow(tester, _longWord, direction: direction);

        final line = tester.getRect(find.byType(WordFit));
        final leftEdge = await _ink(
          tester,
          Rect.fromLTWH(line.left, line.top, 6, line.height),
        );
        final rightEdge = await _ink(
          tester,
          Rect.fromLTWH(line.right - 4, line.top, 4, line.height),
        );
        final isLeftToRight = direction == TextDirection.ltr;
        final start = isLeftToRight ? leftEdge : rightEdge;
        final end = isLeftToRight ? rightEdge : leftEdge;
        expect(start.darkest, lessThan(120));
        expect(end.darkest, greaterThan(170));
      });
    }

    testWidgets('a short line stays centred beside a cut word', (tester) async {
      await _pumpNarrow(tester, 'Rental $_longWord');

      final line = tester.getRect(find.byType(WordFit));
      final first = await _ink(
        tester,
        Rect.fromLTWH(line.left, line.top, line.width, line.height / 2),
      );
      final center = (first.left + first.right) / 2;
      expect(
        center + tester.getTopLeft(find.byKey(_boundaryKey)).dx,
        closeTo(line.center.dx, 2),
      );
    });

    testWidgets('a cut word keeps the height of its 10 dp line', (
      tester,
    ) async {
      await _pumpNarrow(tester, _longWord);

      final fit = tester.getSize(find.byType(WordFit));
      final line = tester.getSize(find.text(_longWord));
      expect(
        fit.height,
        closeTo(line.height * _drawnScale(tester, _longWord), 0.01),
      );
    });

    testWidgets('a cut word answers a dry layout with the size it draws', (
      tester,
    ) async {
      await _pumpNarrow(tester, _longWord);

      final fit = tester.renderObject<RenderBox>(find.byType(WordFit));
      expect(fit.getDryLayout(fit.constraints), fit.size);
    });
  });

  group('CoreChoiceChip keyboard focus', () {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';
      testWidgets('Tab draws a ring 2 dp clear of the pill ($theme)', (
        tester,
      ) async {
        final colors = dark
            ? AppColorsExtension.createDark()
            : AppColorsExtension.create();
        await tester.pumpWidget(
          buildTestApp(
            RepaintBoundary(
              key: _boundaryKey,
              child: ColoredBox(
                color: colors.pageBackground,
                child: Padding(
                  padding: const EdgeInsets.all(CoreSpacing.space2),
                  child: _cell(
                    CoreChoiceChip(
                      label: '10%',
                      selected: true,
                      onTap: () {},
                    ),
                  ),
                ),
              ),
            ),
            theme: _theme(dark: dark),
          ),
        );
        await tester.pumpAndSettle();
        final pill = tester.getRect(_pill());
        final boundary = find.byKey(_boundaryKey);
        final ring = Offset(pill.left - 3, pill.center.dy);
        final gap = Offset(pill.left - 1, pill.center.dy);
        expect(await pixelAt(tester, boundary, ring),
            colors.pageBackground.toARGB32());

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(find.byKey(CoreChoiceChip.focusRingKey), findsOneWidget);
        expect(await pixelAt(tester, boundary, ring),
            colors.outlineFocus.toARGB32());
        expect(await pixelAt(tester, boundary, gap),
            colors.pageBackground.toARGB32());
        expect(
          await pixelAt(tester, boundary, Offset(pill.center.dx, pill.top - 1)),
          colors.pageBackground.toARGB32(),
        );
        expect(tester.getRect(_pill()), pill);
      });
    }

    testWidgets('focus moved on a touch phone draws no ring', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(() => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic);
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        buildTestApp(
          CoreChoiceChip(
            label: '10%',
            selected: false,
            onTap: () {},
            focusNode: focusNode,
          ),
          theme: _theme(),
        ),
      );

      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      expect(find.byKey(CoreChoiceChip.focusRingKey), findsNothing);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await tester.pumpAndSettle();
      expect(find.byKey(CoreChoiceChip.focusRingKey), findsOneWidget);
    });

    testWidgets('a touch tap draws no ring', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          CoreChoiceChip(label: '10%', selected: false, onTap: () {}),
          theme: _theme(),
        ),
      );

      await tester.tap(find.text('10%'));
      await tester.pumpAndSettle();

      expect(find.byKey(CoreChoiceChip.focusRingKey), findsNothing);
    });

    testWidgets('the ring moves with Tab and a screen can ask for focus', (
      tester,
    ) async {
      final secondFocus = FocusNode();
      addTearDown(secondFocus.dispose);
      await tester.pumpWidget(
        buildTestApp(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CoreChoiceChip(
                key: const ValueKey('first'),
                label: '10%',
                selected: false,
                onTap: () {},
              ),
              CoreChoiceChip(
                key: const ValueKey('second'),
                label: '20%',
                selected: false,
                onTap: () {},
                focusNode: secondFocus,
              ),
            ],
          ),
          theme: _theme(),
        ),
      );
      Finder ringIn(String key) => find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byKey(CoreChoiceChip.focusRingKey),
          );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(ringIn('first'), findsOneWidget);
      expect(ringIn('second'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(ringIn('first'), findsNothing);
      expect(ringIn('second'), findsOneWidget);

      secondFocus.unfocus();
      await tester.pumpAndSettle();
      expect(ringIn('second'), findsNothing);
      secondFocus.requestFocus();
      await tester.pumpAndSettle();
      expect(ringIn('second'), findsOneWidget);
    });

    for (final from in [0, 1]) {
      testWidgets(
          'the ring stays with focus when focusNode leaves chip $from for '
          'the other', (tester) async {
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(() => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic);
        final node = FocusNode();
        addTearDown(node.dispose);
        final taps = <int>[];
        Widget chips(int holder) => buildTestApp(
              Row(
                children: [
                  for (var i = 0; i < 2; i++)
                    _cell(
                      CoreChoiceChip(
                        key: ValueKey(i),
                        label: '$i',
                        selected: holder == i,
                        focusNode: holder == i ? node : null,
                        onTap: () => taps.add(i),
                      ),
                    ),
                ],
              ),
              theme: _theme(),
            );
        await tester.pumpWidget(chips(from));
        node.requestFocus();
        await tester.pumpAndSettle();

        await tester.pumpWidget(chips(1 - from));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        for (var i = 0; i < 2; i++) {
          expect(
            find.descendant(
              of: find.byKey(ValueKey(i)),
              matching: find.byKey(CoreChoiceChip.focusRingKey),
            ),
            taps.contains(i) ? findsOneWidget : findsNothing,
            reason: 'chip $i, Enter reached $taps',
          );
        }
      });
    }

    testWidgets('a new chip that takes a focused node draws the ring', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic);
      final node = FocusNode();
      addTearDown(node.dispose);
      Widget chip(String label) => buildTestApp(
            _cell(
              CoreChoiceChip(
                key: ValueKey(label),
                label: label,
                selected: false,
                focusNode: node,
                onTap: () {},
              ),
            ),
            theme: _theme(),
          );
      await tester.pumpWidget(chip('20%'));
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.byKey(CoreChoiceChip.focusRingKey), findsOneWidget);

      await tester.pumpWidget(chip('18%'));
      await tester.pumpAndSettle();

      expect(find.text('18%'), findsOneWidget);
      expect(node.hasPrimaryFocus, isTrue);
      expect(find.byKey(CoreChoiceChip.focusRingKey), findsOneWidget);
    });

    testWidgets('disabling a focused chip drops the focus ring', (
      tester,
    ) async {
      final isEnabled = ValueNotifier<bool>(true);
      addTearDown(isEnabled.dispose);
      await tester.pumpWidget(
        buildTestApp(
          ValueListenableBuilder<bool>(
            valueListenable: isEnabled,
            builder: (context, enabled, _) => CoreChoiceChip(
              label: '10%',
              selected: false,
              onTap: enabled ? () {} : null,
            ),
          ),
          theme: _theme(),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.byKey(CoreChoiceChip.focusRingKey), findsOneWidget);

      isEnabled.value = false;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(CoreChoiceChip.focusRingKey), findsNothing);
    });
  });

  testWidgets('keeps the theme text style with no Material above it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: CoreChoiceChip(label: '10%', selected: false, onTap: () {}),
      ),
    );

    final style = DefaultTextStyle.of(tester.element(find.text('10%'))).style;
    expect(style.fontFamily, 'Roboto');
    expect(style.decoration, TextDecoration.none);
  });
}
