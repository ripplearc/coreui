import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';
import 'package:ripplearc_coreui/src/components/layouts/start_end_layout.dart';

import '../../load_fonts.dart';
import '../../utils/test_harness.dart';

const _total = r'$4,209.58';
const _note = r'Cost $3,658.62 · Markup $550.96';
const _addCostKey = Key('add_cost');
const _previewKey = Key('preview');

Widget _buttons() => Row(
      spacing: CoreSpacing.space3,
      children: [
        Expanded(
          child: CoreButton(
            key: _addCostKey,
            label: 'Add cost',
            variant: CoreButtonVariant.secondary,
            onPressed: () {},
          ),
        ),
        Expanded(
          child: CoreButton(
            key: _previewKey,
            label: 'Preview',
            onPressed: () {},
          ),
        ),
      ],
    );

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  /// Pumps [bar] where the app puts it: fixed at the bottom of a page, or
  /// for [CoreEstimateTotalBar.documentPreview] at the end of the scrolled
  /// document.
  Future<void> pumpBar(
    WidgetTester tester,
    Widget bar, {
    ThemeData? theme,
    Size size = const Size(412, 917),
    double textScale = 1,
    double bottomInset = 0,
    bool inDocument = false,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    tester.view.padding = FakeViewPadding(bottom: bottomInset * 2);
    addTearDown(tester.view.reset);
    final appTheme = (theme ?? CoreTheme.light()).copyWith(
      textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: inDocument
              ? Scaffold(
                  body: ListView(
                    children: [const SizedBox(height: 200), bar],
                  ),
                )
              : Scaffold(
                  body: const SizedBox.expand(),
                  bottomNavigationBar: bar,
                ),
        ),
      ),
    );
  }

  Rect rectOf(WidgetTester tester, Finder finder) => tester.getRect(finder);
  Rect barRect(WidgetTester tester) =>
      rectOf(tester, find.byKey(CoreEstimateTotalBar.barKey));
  Rect amountRect(WidgetTester tester) =>
      rectOf(tester, find.byKey(CoreEstimateTotalBar.amountKey));
  BoxDecoration decorationOf(WidgetTester tester) => tester
      .widget<DecoratedBox>(find.byKey(CoreEstimateTotalBar.barKey))
      .decoration as BoxDecoration;

  group('CoreEstimateTotalBar', () {
    testWidgets('shows the label and the amount', (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total),
      );

      expect(find.text('Total'), findsOneWidget);
      expect(find.text(_total), findsOneWidget);
      expect(find.byKey(CoreEstimateTotalBar.noteKey), findsNothing);
    });

    testWidgets('shows the note under the amount', (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total, note: _note),
      );

      final note = rectOf(tester, find.byKey(CoreEstimateTotalBar.noteKey));
      expect(find.text(_note), findsOneWidget);
      expect(note.top, amountRect(tester).bottom);
      expect(note.left, amountRect(tester).left);
    });

    for (final (name, note) in [('null', null), ('empty', '')]) {
      testWidgets('a null or empty note draws no note line ($name)',
          (tester) async {
        await pumpBar(
          tester,
          CoreEstimateTotalBar(label: 'Total', amount: _total, note: note),
        );
        final withNoNote = barRect(tester).height;

        await pumpBar(
          tester,
          const CoreEstimateTotalBar(label: 'Total', amount: _total),
        );

        expect(find.byKey(CoreEstimateTotalBar.noteKey), findsNothing);
        expect(withNoNote, barRect(tester).height);
      });
    }

    testWidgets('a whitespace-only note draws no line and is not read',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total, note: '   '),
      );
      final height = barRect(tester).height;

      expect(find.byKey(CoreEstimateTotalBar.noteKey), findsNothing);
      expect(
        tester.getSemantics(find.text(_total)).label,
        'Total\n$_total',
      );

      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total),
      );
      expect(barRect(tester).height, height);
      semantics.dispose();
    });

    testWidgets('reads the label, amount and note as one node', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total, note: _note),
      );

      expect(
        tester.getSemantics(find.text(_note)).label,
        'Total\n$_total\n$_note',
      );
      semantics.dispose();
    });

    testWidgets('the amount keeps its size with or without the note',
        (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total),
      );
      final withoutNote = amountRect(tester);
      final styleWithout =
          tester.widget<Text>(find.byKey(CoreEstimateTotalBar.amountKey)).style;

      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total, note: _note),
      );

      expect(amountRect(tester).size, withoutNote.size);
      expect(
        tester.widget<Text>(find.byKey(CoreEstimateTotalBar.amountKey)).style,
        styleWithout,
      );
    });

    testWidgets('removing the note on rebuild drops the line', (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total, note: _note),
      );
      final amountBefore = amountRect(tester);
      final barTopBefore = barRect(tester).top;

      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total),
      );

      expect(find.byKey(CoreEstimateTotalBar.noteKey), findsNothing);
      expect(amountRect(tester).size, amountBefore.size);
      // The bar is pinned to the bottom, so it gets 16 dp shorter from the top.
      expect(barRect(tester).top - barTopBefore, 16);
    });

    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets(
          'draws the theme fill, top line, sticky shadow and text colours in '
          '$name', (tester) async {
        await pumpBar(
          tester,
          const CoreEstimateTotalBar(
            label: 'Total',
            amount: _total,
            note: _note,
          ),
          theme: theme,
        );
        final colors = theme.coreColors;
        final typography = theme.coreTypography;

        final decoration = decorationOf(tester);
        expect(decoration.color, colors.pageBackground);
        expect(decoration.boxShadow, CoreShadows.sticky);
        expect(
          decoration.border,
          Border(top: BorderSide(color: colors.lineLight)),
        );
        final label = tester.widget<Text>(find.text('Total')).style!;
        final amount = tester.widget<Text>(find.text(_total)).style!;
        final note = tester.widget<Text>(find.text(_note)).style!;
        expect(label.color, colors.textBody);
        expect(label.fontSize, typography.bodyMediumRegular.fontSize);
        expect(label.fontWeight, typography.bodyMediumRegular.fontWeight);
        expect(amount.color, colors.textHeadline);
        expect(amount.fontSize, typography.headlineMediumSemiBold.fontSize);
        expect(amount.fontWeight, typography.headlineMediumSemiBold.fontWeight);
        expect(note.color, colors.textBody);
        expect(note.fontSize, typography.bodySmallRegular.fontSize);
        expect(note.fontWeight, typography.bodySmallRegular.fontWeight);
      });
    }

    testWidgets(
        'with no slots the bar holds only the total, 12 dp above, 16 dp at the sides, 8 dp under',
        (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(label: 'Total', amount: _total, note: _note),
      );
      final bar = barRect(tester);
      final label = rectOf(tester, find.text('Total'));
      final note = rectOf(tester, find.text(_note));

      expect(label.topLeft - bar.topLeft, const Offset(16, 12));
      expect(bar.right - note.left, greaterThan(16));
      expect(bar.bottom - note.bottom, 8);
      // 12 dp + 20 dp label + 32 dp amount + 16 dp note + 8 dp.
      expect(bar.height, 88);
    });

    testWidgets('actions sit 12 dp under the total across the full width',
        (tester) async {
      await pumpBar(
        tester,
        CoreEstimateTotalBar(
            label: 'Total', amount: _total, actions: _buttons()),
      );
      final bar = barRect(tester);
      final addCost = rectOf(tester, find.byKey(_addCostKey));
      final preview = rectOf(tester, find.byKey(_previewKey));

      expect(addCost.top - amountRect(tester).bottom, 12);
      expect(addCost.left - bar.left, 16);
      expect(bar.right - preview.right, 16);
      expect(bar.bottom - addCost.bottom, 8);
    });

    testWidgets('trailing sits right of the total, centred on it',
        (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(
          label: 'Total',
          amount: _total,
          trailing: CoreButton(
            key: _previewKey,
            label: 'Preview',
            fullWidth: false,
            onPressed: null,
          ),
        ),
      );
      final bar = barRect(tester);
      final preview = rectOf(tester, find.byKey(_previewKey));
      final label = rectOf(tester, find.text('Total'));
      final totalBlock = Rect.fromLTRB(
        label.left,
        label.top,
        label.right,
        amountRect(tester).bottom,
      );

      // The merged node is the whole total block, which fills the rest of
      // the row up to the 16 dp gap.
      final mergedTotal = rectOf(
        tester,
        find.ancestor(
          of: find.text('Total'),
          matching: find.byType(MergeSemantics),
        ),
      );

      expect(bar.right - preview.right, 16);
      expect(preview.left - mergedTotal.right, 16);
      expect(preview.center.dy, totalBlock.center.dy);
      expect(preview.width, lessThan((412 - 32) / 2));
      expect(amountRect(tester).left - bar.left, 16);
    });

    testWidgets('a full-width trailing button fills half of the row',
        (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar(
          label: 'Total',
          amount: _total,
          trailing: CoreButton(
            key: _previewKey,
            label: 'Preview',
            onPressed: null,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(rectOf(tester, find.byKey(_previewKey)).width, (412 - 32) / 2);
    });

    testWidgets('the bar keeps clear of the bottom inset', (tester) async {
      await pumpBar(
        tester,
        CoreEstimateTotalBar(
            label: 'Total', amount: _total, actions: _buttons()),
        bottomInset: 34,
      );

      final bar = barRect(tester);
      expect(bar.bottom, 917);
      expect(
          bar.bottom - rectOf(tester, find.byKey(_previewKey)).bottom, 8 + 34);
    });

    for (final textScale in [1.5, 2.0]) {
      testWidgets(
          'a long label and note wrap and a long amount shrinks to one line '
          'at 320 dp and text $textScale', (tester) async {
        const label = 'Total for the whole estimate, with every category';
        const amount = r'$1,234,567,890.12';
        const note = r'Cost $1,073,537,295.76 · Markup $161,030,594.36';
        await pumpBar(
          tester,
          CoreEstimateTotalBar(
            label: label,
            amount: amount,
            note: note,
            trailing: const CoreButton(
              label: 'Preview',
              fullWidth: false,
              onPressed: null,
            ),
            actions: _buttons(),
          ),
          size: const Size(320, 640),
          textScale: textScale,
        );

        expect(tester.takeException(), isNull);
        final bar = barRect(tester);
        final amountParagraph =
            tester.renderObject<RenderParagraph>(find.text(amount));
        expect(
          amountParagraph.size.height,
          amountParagraph.getMaxIntrinsicHeight(double.infinity),
        );
        expect(amountRect(tester).right, lessThanOrEqualTo(bar.right - 16));
        for (final text in [label, note]) {
          final paragraph =
              tester.renderObject<RenderParagraph>(find.text(text));
          final oneLine = paragraph.getMaxIntrinsicHeight(double.infinity);
          expect(paragraph.didExceedMaxLines, isFalse, reason: text);
          expect(paragraph.size.height, greaterThan(oneLine), reason: text);
          expect(rectOf(tester, find.text(text)).right,
              lessThanOrEqualTo(bar.right),
              reason: text);
        }
      });
    }

    for (final textScale in [1.0, 1.5, 2.0]) {
      for (final amount in [
        _total,
        r'$1,234,567,890.00',
        '1 026 680,00 €',
      ]) {
        testWidgets(
            '$amount stays on one line, inside the bar, at 320 dp and text '
            '$textScale', (tester) async {
          for (final bar in [
            CoreEstimateTotalBar(label: 'Total', amount: amount),
            CoreEstimateTotalBar(
              label: 'Total',
              amount: amount,
              trailing: const CoreButton(
                key: _previewKey,
                label: 'Preview',
                fullWidth: false,
                onPressed: null,
              ),
            ),
            CoreEstimateTotalBar.documentPreview(
              label: 'Total',
              amount: amount,
            ),
          ]) {
            await pumpBar(
              tester,
              bar,
              size: const Size(320, 640),
              textScale: textScale,
            );

            final paragraph =
                tester.renderObject<RenderParagraph>(find.text(amount));
            expect(
              paragraph.size.height,
              paragraph.getMaxIntrinsicHeight(double.infinity),
            );
            expect(
              amountRect(tester).right,
              lessThanOrEqualTo(barRect(tester).right - 16),
            );
            expect(tester.takeException(), isNull);
          }
        });
      }
    }

    testWidgets(
        'trailing moves under the total when the amount does not fit beside it',
        (tester) async {
      for (final amount in [r'$1,234,567.89', '1 026 680,00 €']) {
        await pumpBar(
          tester,
          CoreEstimateTotalBar(
            label: 'Total',
            amount: amount,
            trailing: const SizedBox(key: _previewKey, width: 120, height: 40),
          ),
          size: const Size(320, 640),
        );

        expect(
          rectOf(tester, find.byKey(_previewKey)).top,
          amountRect(tester).bottom + 12,
          reason: amount,
        );
      }
    });

    group('with trailing', () {
      const preview = CoreButton(
        key: _previewKey,
        label: 'Preview',
        fullWidth: false,
        onPressed: null,
      );

      for (final (name, trailing) in [
        ('a narrow button', preview),
        (
          'a full-width button',
          const CoreButton(key: _previewKey, label: 'Preview', onPressed: null)
        ),
        (
          'a box wider than half the row, under the total',
          const SizedBox(key: _previewKey, width: 250, height: 48)
        ),
      ]) {
        testWidgets(
            'has the same height in IntrinsicHeight and dry layout with '
            '$name', (tester) async {
          const bar = CoreEstimateTotalBar(
            label: 'Total',
            amount: _total,
            note: _note,
          );
          final withTrailing = CoreEstimateTotalBar(
            key: const Key('bar'),
            label: bar.label,
            amount: bar.amount,
            note: bar.note,
            trailing: trailing,
          );
          await pumpBar(tester, withTrailing);
          final laidOut = barRect(tester).size;
          final box =
              tester.renderObject<RenderBox>(find.byKey(const Key('bar')));
          expect(
            box.getDryLayout(BoxConstraints.tightFor(width: laidOut.width)),
            laidOut,
          );
          expect(box.getMaxIntrinsicHeight(laidOut.width), laidOut.height);
          expect(box.getMinIntrinsicHeight(laidOut.width), laidOut.height);
          final layout = tester.renderObject<RenderBox>(
            find.byType(StartEndLayout),
          );
          expect(
            layout.getDryBaseline(layout.constraints, TextBaseline.alphabetic),
            isNull,
          );

          await pumpBar(
            tester,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Expanded(child: withTrailing)],
              ),
            ),
            inDocument: true,
          );
          expect(tester.takeException(), isNull);
          expect(barRect(tester).size, laidOut);
        });
      }

      double minWidthOf(WidgetTester tester, Finder finder) => tester
          .renderObject<RenderBox>(finder)
          .getMinIntrinsicWidth(double.infinity);
      double maxWidthOf(WidgetTester tester, Finder finder) => tester
          .renderObject<RenderBox>(finder)
          .getMaxIntrinsicWidth(double.infinity);
      double widestText(WidgetTester tester, {required bool max}) =>
          ['Total', _total, _note]
              .map((text) => max
                  ? maxWidthOf(tester, find.text(text))
                  : minWidthOf(tester, find.text(text)))
              .reduce((a, b) => a > b ? a : b);

      testWidgets(
          'is as wide as the padding and the widest of text and button when '
          'it stacks', (tester) async {
        await pumpBar(
          tester,
          const CoreEstimateTotalBar(
            key: Key('bar'),
            label: 'Total',
            amount: _total,
            note: _note,
            trailing: preview,
          ),
        );
        final bar = find.byKey(const Key('bar'));
        final buttonMax = maxWidthOf(tester, find.byKey(_previewKey));
        final buttonMin = minWidthOf(tester, find.byKey(_previewKey));
        final textMin = widestText(tester, max: false);
        final stackedWidth = textMin > buttonMin ? textMin : buttonMin;
        expect(buttonMax, greaterThan(stackedWidth / 2));

        expect(
          maxWidthOf(tester, bar),
          moreOrLessEquals(
              16 + widestText(tester, max: true) + 16 + buttonMax + 16),
        );
        expect(
            minWidthOf(tester, bar), moreOrLessEquals(16 + stackedWidth + 16));
      });

      testWidgets(
          'is at its narrowest as wide as the text, where a small trailing box '
          'moves under, and at its widest holds both side by side',
          (tester) async {
        await pumpBar(
          tester,
          const CoreEstimateTotalBar(
            key: Key('bar'),
            label: 'Total',
            amount: _total,
            note: _note,
            trailing: SizedBox(key: _previewKey, width: 20, height: 20),
          ),
        );
        final bar = find.byKey(const Key('bar'));

        expect(
          minWidthOf(tester, bar),
          moreOrLessEquals(16 + widestText(tester, max: false) + 16),
        );
        expect(
          maxWidthOf(tester, bar),
          moreOrLessEquals(16 + widestText(tester, max: true) + 16 + 20 + 16),
        );
      });

      testWidgets(
          'is twice as wide as a trailing box wider than the total, so the '
          'box stays beside it in IntrinsicWidth', (tester) async {
        const boxWidth = 150.0;
        await pumpBar(
          tester,
          const Center(
            child: IntrinsicWidth(
              child: CoreEstimateTotalBar(
                key: Key('bar'),
                label: 'T',
                amount: r'$1',
                trailing:
                    SizedBox(key: _previewKey, width: boxWidth, height: 40),
              ),
            ),
          ),
          inDocument: true,
        );
        final bar = rectOf(tester, find.byKey(const Key('bar')));
        final box = rectOf(tester, find.byKey(_previewKey));

        expect(bar.width, 16 + 2 * boxWidth + 16);
        expect(box.width, boxWidth);
        expect(bar.right - box.right, 16);
        expect(box.top, lessThan(amountRect(tester).bottom));
      });

      for (final direction in TextDirection.values) {
        testWidgets(
            'trailing moves under the total when it needs more than half '
            'the row (${direction.name})', (tester) async {
          await pumpBar(
            tester,
            Directionality(
              textDirection: direction,
              child: const CoreEstimateTotalBar(
                label: 'Total',
                amount: _total,
                trailing: preview,
              ),
            ),
            size: const Size(320, 640),
            textScale: 2,
          );
          final bar = barRect(tester);
          final button = rectOf(tester, find.byKey(_previewKey));
          final buttonLabel = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.byKey(_previewKey),
              matching: find.text('Preview'),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(buttonLabel.didExceedMaxLines, isFalse);
          expect(button.top - amountRect(tester).bottom, 12);
          expect(button.width, lessThan(bar.width - 32));
          if (direction == TextDirection.ltr) {
            expect(bar.right - button.right, 16);
            expect(amountRect(tester).left - bar.left, 16);
          } else {
            expect(button.left - bar.left, 16);
            expect(bar.right - amountRect(tester).right, 16);
          }
          expect(
            tester
                .renderObject<RenderBox>(find.byType(StartEndLayout))
                .size
                .width,
            bar.width - 32,
          );
        });
      }

      testWidgets(
          'a trailing box of exactly half the row stays beside the total, '
          '1 dp more moves under', (tester) async {
        const half = (412 - 32) / 2;
        for (final (width, beside) in [(half, true), (half + 1, false)]) {
          await pumpBar(
            tester,
            CoreEstimateTotalBar(
              label: 'Total',
              amount: _total,
              trailing: SizedBox(key: _previewKey, width: width, height: 40),
            ),
          );
          final bar = barRect(tester);
          final box = rectOf(tester, find.byKey(_previewKey));

          expect(bar.right - box.right, 16, reason: '$width');
          expect(box.width, width, reason: '$width');
          if (beside) {
            expect(box.top - bar.top,
                lessThan(amountRect(tester).bottom - bar.top),
                reason: '$width');
          } else {
            expect(box.top - amountRect(tester).bottom, 12, reason: '$width');
          }
        }
      });

      testWidgets('centres the total on a trailing widget taller than it',
          (tester) async {
        const tallKey = Key('tall');
        await pumpBar(
          tester,
          const CoreEstimateTotalBar(
            label: 'Total',
            amount: _total,
            trailing: SizedBox(key: tallKey, width: 48, height: 120),
          ),
        );
        final tall = rectOf(tester, find.byKey(tallKey));
        final label = rectOf(tester, find.text('Total'));
        final totalBlock = Rect.fromLTRB(
          label.left,
          label.top,
          label.right,
          amountRect(tester).bottom,
        );

        expect(tall.top - barRect(tester).top, 12);
        expect(totalBlock.center.dy, tall.center.dy);
      });

      testWidgets('puts the total at the end and trailing at the start in RTL',
          (tester) async {
        await pumpBar(
          tester,
          const Directionality(
            textDirection: TextDirection.rtl,
            child: CoreEstimateTotalBar(
              label: 'Total',
              amount: _total,
              trailing: preview,
            ),
          ),
        );
        final bar = barRect(tester);

        expect(rectOf(tester, find.byKey(_previewKey)).left - bar.left, 16);
        expect(bar.right - rectOf(tester, find.text('Total')).right, 16);
      });

      testWidgets('moves the slots when the direction changes on rebuild',
          (tester) async {
        Widget barIn(TextDirection direction) => Directionality(
              textDirection: direction,
              child: const CoreEstimateTotalBar(
                label: 'Total',
                amount: _total,
                trailing: preview,
              ),
            );
        await pumpBar(tester, barIn(TextDirection.ltr));
        final ltrLeft = rectOf(tester, find.byKey(_previewKey)).left;

        await pumpBar(tester, barIn(TextDirection.rtl));

        expect(rectOf(tester, find.byKey(_previewKey)).left, lessThan(ltrLeft));
        expect(rectOf(tester, find.byKey(_previewKey)).left, 16);
      });

      testWidgets('a tap on the trailing button reaches it every time',
          (tester) async {
        var taps = 0;
        await pumpBar(
          tester,
          CoreEstimateTotalBar(
            label: 'Total',
            amount: _total,
            trailing: CoreButton(
              key: _previewKey,
              label: 'Preview',
              fullWidth: false,
              onPressed: () => taps++,
            ),
          ),
        );

        await tester.tap(find.byKey(_previewKey));
        await tester.tap(find.byKey(_previewKey));

        expect(taps, 2);
      });
    });

    testWidgets('slot buttons keep their own labels and Tab order',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpBar(
        tester,
        CoreEstimateTotalBar(
          label: 'Total',
          amount: _total,
          note: _note,
          actions: _buttons(),
        ),
      );

      expect(tester.getSemantics(find.text('Preview')).label, 'Preview');
      expect(tester.getSemantics(find.text('Add cost')).label, 'Add cost');

      Key? focusedButton() => FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<CoreButton>()!
          .key;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedButton(), _addCostKey);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedButton(), _previewKey);
      semantics.dispose();
    });
  });

  group('CoreEstimateTotalBar.documentPreview', () {
    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets('draws the top line and no shadow in $name', (tester) async {
        await pumpBar(
          tester,
          const CoreEstimateTotalBar.documentPreview(
            label: 'Total',
            amount: _total,
          ),
          theme: theme,
          inDocument: true,
        );
        final colors = theme.coreColors;

        final decoration = decorationOf(tester);
        expect(decoration.color, colors.pageBackground);
        expect(
          decoration.border,
          Border(top: BorderSide(color: colors.lineLight)),
        );
        expect(decoration.boxShadow, isNull);
        expect(
          tester.widget<Text>(find.text(_total)).style!.fontSize,
          theme.coreTypography.headlineMediumSemiBold.fontSize,
        );
      });
    }

    testWidgets('pads 12 dp top, 20 dp sides, 8 dp bottom, start aligned',
        (tester) async {
      await pumpBar(
        tester,
        const CoreEstimateTotalBar.documentPreview(
          label: 'Total',
          amount: _total,
        ),
        inDocument: true,
        bottomInset: 34,
      );
      final bar = barRect(tester);
      final label = rectOf(tester, find.text('Total'));

      expect(label.topLeft - bar.topLeft, const Offset(20, 12));
      expect(bar.bottom - amountRect(tester).bottom, 8);
      expect(bar.width, 412);
      // 12 + 20 dp label + 32 dp amount + 8; no safe-area padding inside the
      // document.
      expect(bar.height, 72);
    });
  });

  group('CoreEstimateTotalBar wrong use', () {
    final constructors = <(String, Widget Function(String, String), bool)>[
      (
        'bar',
        (label, amount) => CoreEstimateTotalBar(label: label, amount: amount),
        false,
      ),
      (
        'documentPreview',
        (label, amount) =>
            CoreEstimateTotalBar.documentPreview(label: label, amount: amount),
        true,
      ),
    ];

    for (final (name, text) in [
      ('an empty', ''),
      ('a whitespace-only', '   ')
    ]) {
      for (final (constructor, build, inDocument) in constructors) {
        testWidgets('$name label fails an assert ($constructor)',
            (tester) async {
          await pumpBar(tester, build(text, _total), inDocument: inDocument);

          expect(
            tester.takeException(),
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              'CoreEstimateTotalBar.label is empty or only whitespace',
            ),
          );
        });

        testWidgets('$name amount fails an assert ($constructor)',
            (tester) async {
          await pumpBar(tester, build('Total', text), inDocument: inDocument);

          expect(
            tester.takeException(),
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              'CoreEstimateTotalBar.amount is empty or only whitespace',
            ),
          );
        });
      }
    }
  });

  group('CoreEstimateTotalBar text style', () {
    for (final (name, bar) in <(String, Widget)>[
      (
        'bar with a note',
        const CoreEstimateTotalBar(label: 'Total', amount: _total, note: _note),
      ),
      (
        'bar with a trailing button',
        CoreEstimateTotalBar(
          label: 'Total',
          amount: _total,
          trailing: CoreButton(
            key: _previewKey,
            label: 'Preview',
            fullWidth: false,
            onPressed: () {},
          ),
        ),
      ),
      (
        'document preview',
        const CoreEstimateTotalBar.documentPreview(
          label: 'Total',
          amount: _total,
        ),
      ),
    ]) {
      testWidgets(
          'with no Material above it, every text on the $name draws as it '
          'does on a Scaffold, not in the fallback style', (tester) async {
        final theme = CoreTheme.light();
        Map<String, TextStyle?> drawnStyles() => {
              for (final text in tester.widgetList<RichText>(
                find.descendant(
                  of: find.byKey(CoreEstimateTotalBar.barKey),
                  matching: find.byType(RichText),
                ),
              ))
                text.text.toPlainText(): text.text.style,
            };

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Center(child: SizedBox(width: 412, child: bar)),
          ),
        );
        final withoutMaterial = drawnStyles();
        await tester.pumpWidget(
          buildTestApp(SizedBox(width: 412, child: bar), theme: theme),
        );
        final onScaffold = drawnStyles();

        expect(withoutMaterial, isNotEmpty);
        expect(
          withoutMaterial.values,
          everyElement(
            isA<TextStyle>().having(
              (style) => style.decorationStyle,
              'decorationStyle',
              isNot(TextDecorationStyle.double),
            ),
          ),
        );
        expect(withoutMaterial, onScaffold);
      });
    }
  });
}
