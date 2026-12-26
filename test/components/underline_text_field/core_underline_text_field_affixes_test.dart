import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  Future<void> pumpField(
    WidgetTester tester,
    CoreUnderlineTextField field, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(width: 372, child: field),
        theme: theme ?? CoreTheme.light(),
      ),
    );
    await tester.pumpAndSettle();
  }

  const badgeKey = Key('badge');
  const chipKey = Key('chip');
  const lookupKey = Key('lookup');

  Widget badge() => const SizedBox(key: badgeKey, width: 89, height: 20);
  Widget chip() => const SizedBox(key: chipKey, width: 63, height: 32);
  Widget lookup({VoidCallback? onPressed}) => GestureDetector(
        key: lookupKey,
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: const SizedBox(width: 36, height: 36),
      );

  Rect rectOf(WidgetTester tester, Finder finder) => tester.getRect(finder);

  double textEnd(WidgetTester tester) {
    final editable = tester
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable;
    final painter = TextPainter(
      text: editable.text,
      textDirection: TextDirection.ltr,
      textScaler: editable.textScaler,
    )..layout();
    addTearDown(painter.dispose);
    return editable.localToGlobal(Offset(painter.width, 0)).dx;
  }

  TextStyle styleOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style as TextStyle;

  final fieldFinder = find.byType(CoreUnderlineTextField);
  final input = find.byType(TextField);

  group('CoreUnderlineTextField – prefixText', () {
    testWidgets('shows while the field is empty, before the value',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(label: 'Delivery', prefixText: r'$'),
      );

      expect(find.text(r'$'), findsOneWidget);
      expect(
        rectOf(tester, find.text(r'$')).right,
        lessThan(rectOf(tester, input).left + 1),
      );
    });

    testWidgets('is not part of the typed text and cannot be deleted',
        (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Delivery',
          prefixText: r'$',
          controller: controller,
        ),
      );
      await tester.enterText(input, '85');
      expect(controller.text, '85');

      await tester.enterText(input, '');
      expect(controller.text, '');
      expect(find.text(r'$'), findsOneWidget);
    });

    testWidgets('sits right before the value in the soft value style',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Delivery',
          prefixText: r'$',
          initialValue: '85',
        ),
      );
      final colors = CoreTheme.light().coreColors;

      expect(
        rectOf(tester, input).left - rectOf(tester, find.text(r'$')).right,
        0,
      );
      expect(styleOf(tester, r'$').color, colors.textBody);
      expect(styleOf(tester, r'$').fontSize, 16);
    });

    testWidgets('uses the large value size on the large field', (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          size: CoreUnderlineTextFieldSize.large,
          label: 'Amount',
          prefixText: r'$',
          initialValue: '450',
        ),
      );

      expect(styleOf(tester, r'$').fontSize, 24);
    });
  });

  group('CoreUnderlineTextField – suffixText and unitText', () {
    testWidgets('suffixText follows the value in the soft value style',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Waste',
          suffixText: '%',
          initialValue: '10',
        ),
      );

      expect(
        rectOf(tester, find.text('%')).left,
        textEnd(tester),
      );
      expect(styleOf(tester, '%').fontSize, 16);
      expect(styleOf(tester, '%').color, CoreTheme.light().coreColors.textBody);
    });

    testWidgets('prefix and suffix touch the value in right-to-left text',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 372,
              child: CoreUnderlineTextField(
                label: 'Waste',
                prefixText: r'$',
                suffixText: '%',
                initialValue: '10',
              ),
            ),
          ),
          theme: CoreTheme.light(),
        ),
      );
      await tester.pumpAndSettle();

      expect(rectOf(tester, find.text(r'$')).left, textEnd(tester));
      expect(
        rectOf(tester, find.text('%')).right,
        rectOf(tester, input).left,
      );
    });

    testWidgets('an empty field puts the suffix right after its hint',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Waste',
          hintText: '0.0',
          suffixText: '%',
        ),
      );

      expect(
        rectOf(tester, find.text('%')).left,
        rectOf(tester, find.text('0.0')).right,
      );
    });

    for (final size in CoreUnderlineTextFieldSize.values) {
      testWidgets('a typed value sets the width, not a wider hint ($size)',
          (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await pumpField(
          tester,
          CoreUnderlineTextField(
            size: size,
            label: 'Waste',
            hintText: 'Set the waste',
            suffixText: '%',
            focusNode: focusNode,
          ),
        );
        final hintRight = rectOf(tester, find.text('%')).left;

        await tester.enterText(input, '1');
        focusNode.unfocus();
        await tester.pumpAndSettle();
        expect(rectOf(tester, find.text('%')).left, textEnd(tester));

        await tester.enterText(input, '');
        focusNode.unfocus();
        await tester.pumpAndSettle();
        expect(rectOf(tester, find.text('%')).left, hintRight);
        expect(find.text('Set the waste'), findsOneWidget);
      });
    }

    testWidgets('a value on several lines keeps its suffix right after it',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Waste',
          initialValue: '10',
          suffixText: '%',
          maxLines: 3,
        ),
      );

      expect(rectOf(tester, find.text('%')).left, textEnd(tester));
    });

    testWidgets('a new controller with a value drops the hint at once',
        (tester) async {
      final empty = TextEditingController();
      final filled = TextEditingController(text: '5');
      addTearDown(empty.dispose);
      addTearDown(filled.dispose);
      CoreUnderlineTextField field(TextEditingController controller) =>
          CoreUnderlineTextField(
            label: 'Waste',
            hintText: 'Set the waste',
            suffixText: '%',
            controller: controller,
          );

      await pumpField(tester, field(empty));
      expect(find.text('Set the waste'), findsOneWidget);

      await pumpField(tester, field(filled));
      expect(find.text('Set the waste'), findsNothing);
      expect(rectOf(tester, find.text('%')).left, textEnd(tester));

      empty.text = '7';
      filled.clear();
      await tester.pumpAndSettle();
      expect(find.text('Set the waste'), findsOneWidget);
    });

    testWidgets('the suffix still touches the value at text size 2.0',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: SizedBox(
              width: 372,
              child: CoreUnderlineTextField(
                label: 'Waste',
                suffixText: '%',
                initialValue: '12.5',
              ),
            ),
          ),
          theme: CoreTheme.light(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(rectOf(tester, find.text('%')).left, textEnd(tester));
    });

    for (final focused in [false, true]) {
      testWidgets(
          'a long value keeps its suffix inside the row '
          '(${focused ? 'focused' : 'at rest'})', (tester) async {
        await pumpField(
          tester,
          CoreUnderlineTextField(
            label: 'Waste',
            suffixText: '%',
            initialValue: '1234567890' * 8,
          ),
        );
        if (focused) {
          await tester.tap(input);
          await tester.pumpAndSettle();
        }

        expect(tester.takeException(), isNull);
        expect(
          rectOf(tester, find.text('%')).right,
          lessThanOrEqualTo(rectOf(tester, fieldFinder).right),
        );
        expect(
          rectOf(tester, find.text('%')).left,
          greaterThanOrEqualTo(rectOf(tester, input).right - 1),
        );
      });
    }

    testWidgets('unitText sits 4px after the value at 12/16 on regular',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Duration',
          unitText: 'days',
          initialValue: '4',
        ),
      );

      expect(
        rectOf(tester, find.text('days')).left - textEnd(tester),
        moreOrLessEquals(4),
      );
      expect(styleOf(tester, 'days').fontSize, 12);
      expect(styleOf(tester, 'days').height, 16 / 12);
      expect(
        styleOf(tester, 'days').color,
        CoreTheme.light().coreColors.textBody,
      );
    });

    testWidgets('unitText sits 8px after the value at 16/24 on large',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          size: CoreUnderlineTextFieldSize.large,
          label: 'How many days?',
          unitText: 'days',
          initialValue: '3',
        ),
      );

      expect(
        rectOf(tester, find.text('days')).left - textEnd(tester),
        moreOrLessEquals(8),
      );
      expect(styleOf(tester, 'days').fontSize, 16);
      expect(styleOf(tester, 'days').height, 24 / 16);
    });

    testWidgets('the value hugs its text when something follows it',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Duration',
          unitText: 'days',
          initialValue: '4',
        ),
      );

      expect(rectOf(tester, input).width, lessThan(40));
    });

    testWidgets('the value fills the row when nothing follows it',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Equipment',
          prefixText: r'$',
          initialValue: '4',
        ),
      );

      expect(rectOf(tester, input).right, rectOf(tester, fieldFinder).right);
    });

    testWidgets('a long value shrinks to the row instead of overflowing',
        (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Material',
          unitText: 'gal',
          initialValue: 'Interior paint ' * 12,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        rectOf(tester, find.text('gal')).right,
        lessThanOrEqualTo(rectOf(tester, fieldFinder).right),
      );
    });
  });

  group('CoreUnderlineTextField – baseline', () {
    double baselineOf(WidgetTester tester, Finder finder, double fontSize) {
      const ahemAscent = 0.8;
      final rect = tester.getRect(finder);
      return rect.top + (rect.height - fontSize) / 2 + ahemAscent * fontSize;
    }

    for (final size in CoreUnderlineTextFieldSize.values) {
      testWidgets(
          'prefix, value, suffix and unit share one baseline (${size.name})',
          (tester) async {
        await pumpField(
          tester,
          CoreUnderlineTextField(
            size: size,
            label: 'Rate',
            prefixText: r'$',
            suffixText: '%',
            unitText: '/day',
            initialValue: '145',
          ),
        );
        final isLarge = size == CoreUnderlineTextFieldSize.large;
        final valueSize = isLarge ? 24.0 : 16.0;
        final unitSize = isLarge ? 16.0 : 12.0;
        final value = baselineOf(tester, find.byType(EditableText), valueSize);

        expect(
          baselineOf(tester, find.text(r'$'), valueSize),
          moreOrLessEquals(value, epsilon: 0.5),
        );
        expect(
          baselineOf(tester, find.text('%'), valueSize),
          moreOrLessEquals(value, epsilon: 0.5),
        );
        expect(
          baselineOf(tester, find.text('/day'), unitSize),
          moreOrLessEquals(value, epsilon: 0.5),
        );
      });
    }

    testWidgets('the smaller unit sits lower than a centered one would',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Duration',
          initialValue: '4',
          unitText: 'days',
        ),
      );
      final centered = tester.getRect(find.byType(EditableText)).center.dy;

      expect(
          tester.getRect(find.text('days')).center.dy, greaterThan(centered));
    });

    testWidgets('an accessory stays centered against the value row',
        (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Quantity',
          initialValue: '3',
          unitText: 'gal',
          inlineAccessory: chip(),
        ),
      );

      expect(
        tester.getRect(find.byKey(chipKey)).center.dy,
        moreOrLessEquals(
          tester.getRect(find.byType(CoreUnderlineTextField)).top + 12 + 4 + 16,
          epsilon: 20,
        ),
      );
      expect(
        tester.getRect(find.byType(EditableText)).center.dy,
        moreOrLessEquals(tester.getRect(find.byKey(chipKey)).center.dy,
            epsilon: 1.5),
      );
    });
  });

  group('CoreUnderlineTextField – labelTrailing', () {
    testWidgets('sits 8px after the label in a 20px label row', (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(label: 'Rate', labelTrailing: badge()),
      );

      expect(
        rectOf(tester, find.byKey(badgeKey)).left -
            rectOf(tester, find.text('Rate')).right,
        8,
      );
      expect(rectOf(tester, find.byKey(badgeKey)).height, 20);
    });

    testWidgets('keeps the 8px gap above the underline and grows 4px',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(label: 'Rate'),
      );
      double underlineFromTop() =>
          rectOf(tester, find.byKey(CoreUnderlineTextField.underlineKey)).top -
          rectOf(tester, fieldFinder).top;
      final without = tester.getSize(fieldFinder).height;
      final underlineWithout = underlineFromTop();

      await pumpField(
        tester,
        CoreUnderlineTextField(label: 'Rate', labelTrailing: badge()),
      );

      expect(tester.getSize(fieldFinder).height, without + 4);
      expect(underlineFromTop(), underlineWithout + 4);
      // 20px label row, 4px label gap, 24px value row, then the 8px gap.
      expect(underlineFromTop(), 20 + 4 + 24 + 8);
    });

    testWidgets('keeps 8px after the label and adds no height at text size 2.0',
        (tester) async {
      Future<void> pumpScaled(CoreUnderlineTextField field) async {
        await tester.pumpWidget(
          buildTestApp(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: SizedBox(width: 372, child: field),
            ),
            theme: CoreTheme.light(),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpScaled(const CoreUnderlineTextField(label: 'Rate'));
      final without = tester.getSize(fieldFinder).height;

      await pumpScaled(
        CoreUnderlineTextField(label: 'Rate', labelTrailing: badge()),
      );

      expect(tester.takeException(), isNull);
      expect(
        rectOf(tester, find.byKey(badgeKey)).left -
            rectOf(tester, find.text('Rate')).right,
        8,
      );
      expect(tester.getSize(fieldFinder).height, without);
    });

    testWidgets('keeps the large field 66px tall', (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          size: CoreUnderlineTextFieldSize.large,
          label: 'Amount',
          labelTrailing: badge(),
        ),
      );

      expect(tester.getSize(fieldFinder).height, 66);
    });

    testWidgets('draws the trailing widget when there is no label',
        (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(labelTrailing: badge()),
      );

      expect(find.byKey(badgeKey), findsOneWidget);
    });
  });

  group('CoreUnderlineTextField – inlineAccessory and trailing', () {
    testWidgets('inlineAccessory sits 12px after the value', (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Quantity',
          initialValue: '3',
          inlineAccessory: chip(),
        ),
      );

      expect(
        rectOf(tester, find.byKey(chipKey)).left - textEnd(tester),
        moreOrLessEquals(12),
      );
    });

    testWidgets('inlineAccessory sits 12px after the unit', (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Quantity',
          initialValue: '3',
          unitText: 'gal',
          inlineAccessory: chip(),
        ),
      );

      expect(
        rectOf(tester, find.byKey(chipKey)).left -
            rectOf(tester, find.text('gal')).right,
        12,
      );
    });

    testWidgets('a 32px accessory makes a 61px field and centers the value',
        (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Quantity',
          initialValue: '3',
          inlineAccessory: chip(),
        ),
      );

      expect(tester.getSize(fieldFinder).height, 61);
      expect(
        rectOf(tester, find.byType(EditableText)).center.dy,
        moreOrLessEquals(rectOf(tester, find.byKey(chipKey)).center.dy),
      );
    });

    testWidgets('trailing sits at the far end and makes a 65px field',
        (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Rate',
          hintText: 'Set your rate',
          trailing: lookup(),
        ),
      );

      expect(
        rectOf(tester, find.byKey(lookupKey)).right,
        rectOf(tester, fieldFinder).right,
      );
      expect(tester.getSize(fieldFinder).height, 65);
      expect(
        rectOf(tester, find.byType(EditableText)).center.dy,
        moreOrLessEquals(rectOf(tester, find.byKey(lookupKey)).center.dy),
      );
    });

    testWidgets('a tap on the trailing widget reaches it and not the field',
        (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      var taps = 0;

      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Rate',
          focusNode: focusNode,
          trailing: lookup(onPressed: () => taps++),
        ),
      );
      await tester.tap(find.byKey(lookupKey));
      await tester.pump();

      expect(taps, 1);
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('the value keeps its room beside a trailing widget',
        (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Rate',
          hintText: 'Set your rate',
          trailing: lookup(),
        ),
      );

      expect(
        rectOf(tester, input).right,
        lessThanOrEqualTo(rectOf(tester, find.byKey(lookupKey)).left),
      );
    });
  });
}
