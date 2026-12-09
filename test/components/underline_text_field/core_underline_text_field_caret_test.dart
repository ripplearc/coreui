import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  Future<void> pumpField(
    WidgetTester tester,
    CoreUnderlineTextField field,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(width: 372, child: field),
        theme: CoreTheme.light(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> focus(WidgetTester tester) async {
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
  }

  const chipKey = Key('chip');
  final input = find.byType(TextField);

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

  double gapAfterText(WidgetTester tester, Finder next) =>
      tester.getRect(next).left - textEnd(tester);

  double leftOf(WidgetTester tester, Finder finder) =>
      tester.getRect(finder).left;

  TextField inner(WidgetTester tester) => tester.widget<TextField>(input);

  group('CoreUnderlineTextField – caret room', () {
    testWidgets('an unfocused field draws no caret and reserves no room',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Duration',
          initialValue: '4',
          unitText: 'days',
        ),
      );

      expect(inner(tester).cursorWidth, 0);
      expect(gapAfterText(tester, find.text('days')), 4);
    });

    testWidgets('focus draws the 2px caret and moves the unit 3px right',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Duration',
          initialValue: '4',
          unitText: 'days',
        ),
      );
      final restLeft = leftOf(tester, find.text('days'));
      await focus(tester);

      expect(inner(tester).cursorWidth, 2);
      expect(leftOf(tester, find.text('days')), restLeft + 3);
      expect(gapAfterText(tester, find.text('days')), 4 + 3);
    });

    testWidgets('the large unit moves by the same 3px', (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          size: CoreUnderlineTextFieldSize.large,
          label: 'How many days?',
          initialValue: '3',
          unitText: 'days',
        ),
      );
      expect(gapAfterText(tester, find.text('days')), 8);
      final restLeft = leftOf(tester, find.text('days'));

      await focus(tester);
      expect(leftOf(tester, find.text('days')), restLeft + 3);
      expect(gapAfterText(tester, find.text('days')), 8 + 3);
    });

    testWidgets('a suffix touches the value at rest and clears the caret',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Burden',
          initialValue: '25',
          suffixText: '%',
        ),
      );
      expect(gapAfterText(tester, find.text('%')), 0);
      final restLeft = leftOf(tester, find.text('%'));

      await focus(tester);
      expect(gapAfterText(tester, find.text('%')), 3);
      expect(leftOf(tester, find.text('%')), restLeft + 3);
    });

    testWidgets('in right-to-left text the value moves 3px left on focus',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 372,
              child: CoreUnderlineTextField(
                label: 'Waste',
                initialValue: '10',
                suffixText: '%',
              ),
            ),
          ),
          theme: CoreTheme.light(),
        ),
      );
      await tester.pumpAndSettle();
      final value = find.byType(EditableText);
      final restLeft = leftOf(tester, value);

      await focus(tester);
      expect(leftOf(tester, value), restLeft - 3);
      expect(tester.getRect(find.text('%')).right, leftOf(tester, value));
    });

    testWidgets('an accessory right after the value follows the caret',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Quantity',
          initialValue: '3',
          inlineAccessory: SizedBox(key: chipKey, width: 63, height: 32),
        ),
      );
      expect(gapAfterText(tester, find.byKey(chipKey)), 12);
      final restLeft = leftOf(tester, find.byKey(chipKey));

      await focus(tester);
      expect(gapAfterText(tester, find.byKey(chipKey)), 12 + 3);
      expect(leftOf(tester, find.byKey(chipKey)), restLeft + 3);
    });

    testWidgets('an accessory after a unit keeps its 12px from the unit',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Quantity',
          initialValue: '3',
          unitText: 'gal',
          inlineAccessory: SizedBox(key: chipKey, width: 63, height: 32),
        ),
      );
      double gapAfterUnit() =>
          tester.getRect(find.byKey(chipKey)).left -
          tester.getRect(find.text('gal')).right;
      expect(gapAfterUnit(), 12);

      await focus(tester);
      expect(gapAfterUnit(), 12);
    });

    testWidgets('showCursor false draws no caret and reserves no room',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Waste',
          initialValue: '10',
          suffixText: '%',
          showCursor: false,
        ),
      );
      final restLeft = leftOf(tester, find.text('%'));
      await focus(tester);

      expect(inner(tester).showCursor, isFalse);
      expect(inner(tester).cursorWidth, 0);
      expect(gapAfterText(tester, find.text('%')), 0);
      expect(leftOf(tester, find.text('%')), restLeft);
    });

    testWidgets('showCursor true brings the caret to a read-only field',
        (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Rate',
          initialValue: '150',
          readOnly: true,
          showCursor: true,
          unitText: '/day',
        ),
      );
      await focus(tester);

      expect(inner(tester).cursorWidth, 2);
    });

    testWidgets('a read-only field draws no caret by default', (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Rate',
          initialValue: '150',
          readOnly: true,
          unitText: '/day',
        ),
      );
      await focus(tester);

      expect(inner(tester).cursorWidth, 0);
      expect(gapAfterText(tester, find.text('/day')), 4);
    });

    testWidgets('losing focus gives the room back', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Duration',
          initialValue: '4',
          unitText: 'days',
          focusNode: focusNode,
        ),
      );
      final restLeft = leftOf(tester, find.text('days'));
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(leftOf(tester, find.text('days')), restLeft + 3);

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(leftOf(tester, find.text('days')), restLeft);

      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(leftOf(tester, find.text('days')), restLeft + 3);

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(leftOf(tester, find.text('days')), restLeft);
    });

    testWidgets('a selected value sits 1px before its suffix', (tester) async {
      await pumpField(
        tester,
        const CoreUnderlineTextField(
          label: 'Waste',
          initialValue: '25',
          suffixText: '%',
          showCursor: false,
          selectAllOnFocus: true,
        ),
      );
      expect(gapAfterText(tester, find.text('%')), 0);

      await focus(tester);
      final selection = tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .selection;
      expect(selection.textInside('25'), '25');
      expect(gapAfterText(tester, find.text('%')), 1);
    });

    testWidgets('the 1px goes when the selection collapses or focus leaves',
        (tester) async {
      final controller = TextEditingController(text: '25');
      addTearDown(controller.dispose);
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Waste',
          controller: controller,
          focusNode: focusNode,
          suffixText: '%',
          showCursor: false,
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      controller.selection =
          const TextSelection(baseOffset: 0, extentOffset: 2);
      await tester.pumpAndSettle();
      expect(gapAfterText(tester, find.text('%')), 1);

      controller.selection = const TextSelection.collapsed(offset: 2);
      await tester.pumpAndSettle();
      expect(gapAfterText(tester, find.text('%')), 0);

      controller.selection =
          const TextSelection(baseOffset: 0, extentOffset: 2);
      await tester.pumpAndSettle();
      expect(gapAfterText(tester, find.text('%')), 1);

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(controller.selection.isCollapsed, isFalse);
      expect(gapAfterText(tester, find.text('%')), 0);
    });
  });
}
