import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

void main() {
  setUpAll(loadFonts);

  const linkKey = Key('save_link');
  final field = find.byType(CoreUnderlineTextField);
  final value = find.byType(EditableText);
  final unit = find.text('/ day');
  final link = find.byKey(linkKey);

  Widget saveLink({VoidCallback? onTap}) => Builder(
        builder: (context) => GestureDetector(
          key: linkKey,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            alignment: Alignment.centerRight,
            child: Text(
              'Save as my default',
              style: Theme.of(context).coreTypography.bodyLargeSemiBold,
            ),
          ),
        ),
      );

  Future<void> pumpField(
    WidgetTester tester,
    CoreUnderlineTextField child, {
    double width = 280,
    double textSize = 1,
    TextDirection direction = TextDirection.ltr,
    Widget Function(Widget field)? wrap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CoreTheme.light().copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textSize)),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(
              body: SingleChildScrollView(
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: wrap == null ? child : wrap(child),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  CoreUnderlineTextField rateField({
    String rate = '145',
    TextEditingController? controller,
    FocusNode? focusNode,
    Widget? trailing,
  }) =>
      CoreUnderlineTextField(
        label: 'Rate',
        prefixText: r'$',
        initialValue: controller == null ? rate : null,
        controller: controller,
        focusNode: focusNode,
        unitText: '/ day',
        trailing: trailing ?? saveLink(),
      );

  bool isUnderValue(WidgetTester tester) =>
      tester.getRect(link).top >= tester.getRect(value).bottom;

  double typedTextWidth(WidgetTester tester) {
    final editable = tester.state<EditableTextState>(value).renderEditable;
    return editable.getMaxIntrinsicWidth(double.infinity);
  }

  group('CoreUnderlineTextField – trailing under the value', () {
    for (final (width, textSize, under) in [
      (280.0, 1.0, false),
      (280.0, 1.2, false),
      (280.0, 1.3, true),
      (280.0, 1.5, true),
      (280.0, 2.0, true),
      (280.0, 3.0, true),
      (372.0, 1.0, false),
      (372.0, 1.5, false),
      (372.0, 2.0, true),
      (372.0, 3.0, true),
    ]) {
      testWidgets(
          'a value with a unit and a trailing link fits ${width.toInt()} dp '
          'at text size $textSize', (tester) async {
        await pumpField(tester, rateField(), width: width, textSize: textSize);

        expect(tester.takeException(), isNull);
        final fieldRect = tester.getRect(field);
        final linkRect = tester.getRect(link);
        expect(isUnderValue(tester), under);
        expect(
          tester.getSize(value).width,
          greaterThanOrEqualTo(typedTextWidth(tester) - 1),
          reason: 'the whole value shows',
        );
        expect(
          tester.getRect(unit).right,
          lessThanOrEqualTo(under ? fieldRect.right : linkRect.left),
        );
        expect(
          tester.getRect(find.text(r'$')).left,
          fieldRect.left,
          reason: 'the value stays at the start',
        );
        expect(linkRect.right, moreOrLessEquals(fieldRect.right));
        expect(linkRect.left, greaterThanOrEqualTo(fieldRect.left));
        expect(linkRect.height, greaterThanOrEqualTo(48));
      });
    }

    testWidgets(
        'the trailing widget moves under the value only when the two '
        'do not fit', (tester) async {
      Widget box(double width) =>
          SizedBox(key: linkKey, width: width, height: 48);

      await pumpField(tester, rateField(trailing: box(48)));
      const caretRoom = 3.0;
      final room = tester.getRect(field).right -
          tester.getRect(unit).right -
          CoreSpacing.space2 -
          caretRoom;

      await pumpField(tester, rateField(trailing: box(room)));
      expect(isUnderValue(tester), isFalse);
      expect(
        tester.getRect(value).center.dy,
        moreOrLessEquals(tester.getRect(link).center.dy, epsilon: 0.5),
      );

      await pumpField(tester, rateField(trailing: box(room + 1)));
      expect(
        tester.getRect(link).top - tester.getRect(value).bottom,
        moreOrLessEquals(CoreSpacing.space1),
      );
    });

    for (final (name, build) in <(
      String,
      CoreUnderlineTextField Function(FocusNode focusNode, Widget trailing)
    )>[
      (
        'a value',
        (focusNode, trailing) =>
            rateField(focusNode: focusNode, trailing: trailing),
      ),
      (
        'an empty value',
        (focusNode, trailing) =>
            rateField(rate: '', focusNode: focusNode, trailing: trailing),
      ),
      (
        'a hint',
        (focusNode, trailing) => CoreUnderlineTextField(
              focusNode: focusNode,
              hintText: '0.00',
              unitText: '/ day',
              trailing: trailing,
            ),
      ),
      (
        'a read-only value',
        (focusNode, trailing) => CoreUnderlineTextField(
              focusNode: focusNode,
              initialValue: '145',
              readOnly: true,
              unitText: '/ day',
              trailing: trailing,
            ),
      ),
      (
        'a read-only value selected on focus',
        (focusNode, trailing) => CoreUnderlineTextField(
              focusNode: focusNode,
              initialValue: '145',
              readOnly: true,
              selectAllOnFocus: true,
              unitText: '/ day',
              trailing: trailing,
            ),
      ),
      (
        'a value selected on focus',
        (focusNode, trailing) => CoreUnderlineTextField(
              focusNode: focusNode,
              initialValue: '145',
              selectAllOnFocus: true,
              unitText: '/ day',
              trailing: trailing,
            ),
      ),
    ]) {
      testWidgets('a tap does not move the trailing widget beside $name',
          (tester) async {
        Widget box(double width) =>
            SizedBox(key: linkKey, width: width, height: 48);
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpField(tester, build(focusNode, box(48)));
        final room = tester.getRect(field).right -
            tester.getRect(unit).right -
            CoreSpacing.space2;

        final placesAtRest = <bool>{};
        for (final free in [-1.0, 0.0, 1.0, 2.0, 3.0, 4.0]) {
          await pumpField(tester, build(focusNode, box(room - free)));
          final atRest = tester.getRect(link);
          placesAtRest.add(isUnderValue(tester));

          await tester.tapAt(tester.getCenter(value));
          await tester.pumpAndSettle();
          expect(focusNode.hasFocus, isTrue);
          expect(tester.getRect(link), atRest, reason: '$free dp free');

          focusNode.unfocus();
          await tester.pumpAndSettle();
          expect(focusNode.hasFocus, isFalse);
          expect(tester.getRect(link), atRest, reason: '$free dp free');
        }
        expect(placesAtRest, {true, false});
      });
    }

    testWidgets(
        'a field of several lines keeps the trailing widget beside '
        'its text', (tester) async {
      const text = 'Deliver to the gate on the north side before noon';
      for (final (suffix, unitLabel, accessory) in [
        (' m', null, null),
        (null, '/ day', null),
        (null, null, const SizedBox(width: 24, height: 24)),
      ]) {
        await pumpField(
          tester,
          CoreUnderlineTextField(
            initialValue: text,
            maxLines: 4,
            suffixText: suffix,
            unitText: unitLabel,
            inlineAccessory: accessory,
            trailing: const SizedBox(key: linkKey, width: 48, height: 48),
          ),
        );

        expect(tester.takeException(), isNull);
        final valueRect = tester.getRect(value);
        final linkRect = tester.getRect(link);
        expect(
          valueRect.height,
          greaterThan(CoreSpacing.space6),
          reason: 'the text wraps',
        );
        expect(linkRect.left, greaterThanOrEqualTo(valueRect.right));
        expect(linkRect.right, tester.getRect(field).right);
        expect(
          linkRect.center.dy,
          moreOrLessEquals(valueRect.center.dy, epsilon: 0.5),
        );
      }
    });

    testWidgets(
        'an empty value with a unit keeps a trailing widget that fits '
        'beside it', (tester) async {
      await pumpField(tester, rateField(rate: ''), textSize: 1.3);

      expect(tester.takeException(), isNull);
      expect(isUnderValue(tester), isFalse);
    });

    testWidgets(
        'typing past the room left moves the trailing widget under '
        'and keeps the focus', (tester) async {
      final controller = TextEditingController(text: '145');
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await pumpField(
        tester,
        rateField(controller: controller, focusNode: focusNode),
      );
      expect(isUnderValue(tester), isFalse);

      await tester.showKeyboard(value);
      tester.testTextInput.enterText('14567890123');
      await tester.pumpAndSettle();
      expect(isUnderValue(tester), isTrue);
      expect(focusNode.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);

      tester.testTextInput.enterText('14');
      await tester.pumpAndSettle();
      expect(isUnderValue(tester), isFalse);
      expect(controller.text, '14');
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets(
        'a value longer than the row keeps its unit and the trailing '
        'widget inside the field', (tester) async {
      await pumpField(
        tester,
        rateField(rate: '123456789012345678901234567890'),
        textSize: 2,
      );

      expect(tester.takeException(), isNull);
      expect(isUnderValue(tester), isTrue);
      expect(
        tester.getRect(unit).right,
        lessThanOrEqualTo(tester.getRect(field).right),
      );
    });

    testWidgets(
        'a trailing widget under the value keeps its 48 dp and takes '
        'its own taps', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      var taps = 0;
      await pumpField(
        tester,
        rateField(
          focusNode: focusNode,
          trailing: saveLink(onTap: () => taps++),
        ),
        textSize: 2,
      );
      expect(isUnderValue(tester), isTrue);
      final linkRect = tester.getRect(link);
      expect(linkRect.height, greaterThanOrEqualTo(48));

      await tester.tapAt(linkRect.topCenter + const Offset(0, 1));
      await tester.tapAt(linkRect.bottomCenter - const Offset(0, 1));
      await tester.pump();
      expect(taps, 2);
      expect(focusNode.hasFocus, isFalse);

      await tester.tapAt(tester.getCenter(value));
      await tester.pumpAndSettle();
      expect(taps, 2);
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets(
        'a trailing widget under the value sits at the end in '
        'right-to-left text', (tester) async {
      await pumpField(
        tester,
        rateField(),
        textSize: 2,
        direction: TextDirection.rtl,
      );

      expect(tester.takeException(), isNull);
      expect(isUnderValue(tester), isTrue);
      expect(
        tester.getRect(link).left,
        moreOrLessEquals(tester.getRect(field).left),
      );
      expect(
        tester.getRect(find.text(r'$')).right,
        moreOrLessEquals(tester.getRect(field).right),
      );
    });

    testWidgets(
        'a trailing widget that measures with a LayoutBuilder still '
        'builds', (tester) async {
      await pumpField(
        tester,
        rateField(
          trailing: LayoutBuilder(
            builder: (context, constraints) => saveLink(),
          ),
        ),
        textSize: 3,
      );

      expect(tester.takeException(), isNull);
      expect(isUnderValue(tester), isTrue);
    });

    testWidgets(
        'the field is as tall inside IntrinsicHeight with the '
        'trailing widget under the value', (tester) async {
      for (final textSize in [1.0, 2.0, 3.0]) {
        await pumpField(tester, rateField(), textSize: textSize);
        final height = tester.getSize(field).height;

        await pumpField(
          tester,
          rateField(),
          textSize: textSize,
          wrap: (child) => IntrinsicHeight(child: child),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(field).height, height);
      }
    });

    testWidgets(
        'fields in a row line up on their values, with or without a '
        'trailing widget', (tester) async {
      for (final textSize in [1.0, 2.0]) {
        await pumpField(
          tester,
          CoreUnderlineTextField(
            initialValue: '145',
            unitText: '/ day',
            trailing: saveLink(),
          ),
          width: 420,
          textSize: textSize,
          wrap: (child) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(flex: 2, child: child),
                const Expanded(
                  child: CoreUnderlineTextField(initialValue: '36'),
                ),
              ],
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.text('145')).top,
          moreOrLessEquals(tester.getRect(find.text('36')).top),
        );
      }
    });

    testWidgets(
        'a value with an accessory moves the trailing widget under '
        'too', (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Quantity',
          initialValue: '3',
          inlineAccessory: const SizedBox(width: 160, height: 32),
          trailing: saveLink(),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(isUnderValue(tester), isTrue);
    });

    testWidgets(
        'a value with nothing after it keeps the trailing widget '
        'beside it', (tester) async {
      await pumpField(
        tester,
        CoreUnderlineTextField(
          label: 'Rate',
          initialValue: '145',
          trailing: saveLink(),
        ),
        textSize: 2,
      );

      expect(tester.takeException(), isNull);
      expect(isUnderValue(tester), isFalse);
    });
  });
}
