import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

void main() {
  group('CoreTextField', () {
    testWidgets('displays label and helper text', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoreTextField(
              label: 'Email',
              helperText: 'Enter a valid email',
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('shows error text with icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoreTextField(
              label: 'Password',
              errorTextList: ['Invalid password'],
              obscureText: true,
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      expect(find.text('Invalid password'), findsOneWidget);
      expect(find.byIcon(Icons.visibility), findsOneWidget);
      expect(
          find.byWidgetPredicate((widget) =>
              widget is CoreIconWidget && widget.icon == CoreIcons.error),
          findsOneWidget);
    });

    testWidgets('calls onChanged when typing', (WidgetTester tester) async {
      String changedValue = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoreTextField(
              label: 'Username',
              onChanged: (val) => changedValue = val,
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'mark');
      expect(changedValue, 'mark');
    });

    testWidgets('passes the system keyboard action to the text field',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CoreTextField(
              label: 'Name',
              textInputAction: TextInputAction.next,
            ),
          ),
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textInputAction, TextInputAction.next);
    });

    testWidgets('leaves the system keyboard action to the platform by default',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CoreTextField(label: 'Name')),
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textInputAction, isNull);
    });

    testWidgets('shows phone prefix button if isPhoneNumber is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoreTextField(
              isPhoneNumber: true,
              phonePrefixes: ['+1', '+20'],
              phonePrefix: '+1',
              onPhonePrefixChanged: (_) {},
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      expect(find.byType(TextButton), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
    });

    testWidgets('disables text field when enabled is false',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoreTextField(
              label: 'Disabled',
              enabled: false,
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      final textField =
          tester.widget<TextFormField>(find.byType(TextFormField));
      expect(textField.enabled, false);
    });

    testWidgets('floats the label in bodySmallRegular textDark',
        (WidgetTester tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: CoreTextField(
              label: 'Email',
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      final decoration =
          tester.widget<TextField>(find.byType(TextField)).decoration!;
      final style = decoration.floatingLabelStyle!;
      final bodySmall = theme.coreTypography.bodySmallRegular;
      expect(style.fontSize, bodySmall.fontSize);
      expect(style.fontWeight, bodySmall.fontWeight);
      expect(style.color, theme.coreColors.textDark);
    });

    testWidgets('floats the label in textError when the field has an error',
        (WidgetTester tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            // In a Column, as on a form: a field stretched to the full
            // screen height trips an assert in Flutter's outlined border.
            body: Column(
              children: [
                CoreTextField(
                  label: 'Label',
                  errorTextList: const ['Error Message'],
                  controller: TextEditingController(text: 'Filled'),
                ),
              ],
            ),
          ),
        ),
      );

      final decoration =
          tester.widget<TextField>(find.byType(TextField)).decoration!;
      expect(
        decoration.floatingLabelStyle!.color,
        theme.coreColors.textError,
      );
    });

    testWidgets('puts the helper icon and text on one row, 20 dp apart',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreTextField(
              label: 'Label',
              helperText: 'Helper Text',
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      final icon = tester.getRect(find.byWidgetPredicate(
        (widget) => widget is CoreIconWidget && widget.icon == CoreIcons.info,
      ));
      final text = tester.getRect(find.text('Helper Text'));
      expect(text.left - icon.left, 20);
      expect(text.center.dy, moreOrLessEquals(icon.center.dy, epsilon: 1));
    });

    testWidgets('draws the focus border in outlineHover',
        (WidgetTester tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: CoreTextField(
              label: 'Email',
              controller: TextEditingController(),
            ),
          ),
        ),
      );

      final decoration =
          tester.widget<TextField>(find.byType(TextField)).decoration!;
      expect(
        (decoration.focusedBorder! as OutlineInputBorder).borderSide.color,
        theme.coreColors.outlineHover,
      );
    });
  });

  group('CoreTextField – accessibility tests', () {
    testWidgets('CoreTextField meets tap target and label guidelines',
        (tester) async {
      await setupA11yTest(tester);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: CoreTextField(
            label: 'Email address',
            helperText: 'We will never share your email.',
            controller: TextEditingController(),
          ),
        ),
        find.byType(CoreTextField),
      );
    });

    // The field is one merged semantics node, so Flutter's
    // textContrastGuideline samples the whole field, value text included, and
    // passes whatever the label colour is. The label is checked against the
    // fill instead.
    for (final theme in kA11yTestThemes) {
      testWidgets(
          'the floating label is at least 4.5:1 on the fill '
          '(${theme.brightness.name})', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: CoreTextField(
                label: 'Email address',
                controller: TextEditingController(),
              ),
            ),
          ),
        );

        final decoration =
            tester.widget<TextField>(find.byType(TextField)).decoration!;
        final label = decoration.floatingLabelStyle!.color!.computeLuminance();
        final fill = decoration.fillColor!.computeLuminance();
        final ratio = (max(label, fill) + 0.05) / (min(label, fill) + 0.05);
        expect(ratio, greaterThanOrEqualTo(4.5));
      });
    }
  });
}
