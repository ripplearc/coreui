import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  BorderRadiusGeometry keyRadius(WidgetTester tester, Key key) => tester
      .widget<ClipRRect>(
        find.descendant(of: find.byKey(key), matching: find.byType(ClipRRect)),
      )
      .borderRadius;

  group('CoreDigitInput', () {
    testWidgets('renders with correct label', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.five,
              onDigitPressed: (_) {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('calls onDigitPressed when tapped', (tester) async {
      DigitType? pressedDigit;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.three,
              onDigitPressed: (digit) => pressedDigit = digit,
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreDigitInput));
      await tester.pumpAndSettle();

      expect(pressedDigit, equals(DigitType.three));
    });

    testWidgets('onDigitPressed is called exactly once per tap',
        (tester) async {
      var callCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.one,
              onDigitPressed: (_) => callCount++,
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreDigitInput));
      await tester.pumpAndSettle();
      expect(callCount, 1);

      await tester.tap(find.byType(CoreDigitInput));
      await tester.pumpAndSettle();
      expect(callCount, 2);
    });

    testWidgets('uses emphasized styling when isEmphasized is true',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.zero,
              onDigitPressed: (_) {},
              isEmphasized: true,
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      final button = tester.widget<Container>(
        find.descendant(
          of: find.byType(CoreDigitInput),
          matching: find.byType(Container).first,
        ),
      );

      expect(button.decoration, isNotNull);
    });

    testWidgets('uses custom size when provided', (tester) async {
      const customSize = 80.0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.one,
              onDigitPressed: (_) {},
              size: customSize,
            ),
          ),
        ),
      );

      final sizedBox = tester.getSize(find.byType(CoreDigitInput));
      expect(sizedBox.width, equals(customSize));
      expect(sizedBox.height, equals(customSize));
    });

    testWidgets('has proper semantics', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.seven,
              onDigitPressed: (_) {},
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(CoreDigitInput));
      expect(semantics.label, contains('7 button'));
    });

    testWidgets('textStyle replaces the scaled label style, colour kept',
        (tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.seven,
              onDigitPressed: (_) {},
              width: 124.0,
              height: 68.0,
              textStyle: theme.coreTypography.titleLargeMedium,
            ),
          ),
        ),
      );

      final style = tester.widget<Text>(find.text('7')).style!;
      expect(style.fontSize, theme.coreTypography.titleLargeMedium.fontSize);
      expect(
        style.fontWeight,
        theme.coreTypography.titleLargeMedium.fontWeight,
      );
      expect(style.color, theme.coreColors.textHeadline);
    });

    testWidgets('without textStyle the label scales with the height',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.seven,
              onDigitPressed: (_) {},
              width: 100.0,
              height: 100.0,
            ),
          ),
        ),
      );

      final style = tester.widget<Text>(find.text('7')).style!;
      expect(style.fontSize, closeTo(35.0, 0.001));
    });

    testWidgets('without textStyle the label is titleLargeMedium',
        (tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.seven,
              onDigitPressed: (_) {},
            ),
          ),
        ),
      );

      final style = tester.widget<Text>(find.text('7')).style!;
      expect(
        style.fontWeight,
        theme.coreTypography.titleLargeMedium.fontWeight,
      );
    });

    testWidgets('keeps its round shape while pressed', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.seven,
              onDigitPressed: (_) {},
              width: 80.0,
              height: 56.0,
            ),
          ),
        ),
      );
      final atRest = keyRadius(tester, DigitType.seven.testKey);

      final gesture =
          await tester.startGesture(tester.getCenter(find.text('7')));
      await tester.pumpAndSettle();

      expect(keyRadius(tester, DigitType.seven.testKey), atRest);
      await gesture.up();
    });
  });

  group('CoreOperatorButton', () {
    testWidgets('renders with correct operator symbol', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreOperatorButton(
              operatorType: OperatorType.add,
              onOperatorPressed: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(CoreIconWidget), findsOneWidget);
    });

    testWidgets('calls onOperatorPressed when tapped', (tester) async {
      OperatorType? pressedOperator;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreOperatorButton(
              operatorType: OperatorType.multiply,
              onOperatorPressed: (op) => pressedOperator = op,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreOperatorButton));
      await tester.pumpAndSettle();

      expect(pressedOperator, equals(OperatorType.multiply));
    });

    testWidgets('renders all operator types correctly', (tester) async {
      final operators = [
        OperatorType.add,
        OperatorType.subtract,
        OperatorType.multiply,
        OperatorType.divide,
        OperatorType.percent,
      ];

      for (final op in operators) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreOperatorButton(
                operatorType: op,
                onOperatorPressed: (_) {},
              ),
            ),
          ),
        );

        expect(find.byType(CoreIconWidget), findsOneWidget);
      }
    });
  });

  group('CoreUnitButton', () {
    testWidgets('renders with correct unit label', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreUnitButton(
              unit: UnitType.feet,
              onUnitSelected: (_) {},
              height: 60.0,
              width: 80.0,
            ),
          ),
        ),
      );

      expect(find.text('Feet'), findsOneWidget);
    });

    testWidgets('calls onUnitSelected when tapped', (tester) async {
      UnitType? selectedUnit;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreUnitButton(
              unit: UnitType.meter,
              onUnitSelected: (unit) => selectedUnit = unit,
              height: 60.0,
              width: 80.0,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreUnitButton));
      await tester.pumpAndSettle();

      expect(selectedUnit, equals(UnitType.meter));
    });

    testWidgets('uses custom width and height when provided', (tester) async {
      const customWidth = 100.0;
      const customHeight = 80.0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreUnitButton(
              unit: UnitType.yards,
              onUnitSelected: (_) {},
              width: customWidth,
              height: customHeight,
            ),
          ),
        ),
      );

      final sizedBox = tester.getSize(find.byType(CoreUnitButton));
      expect(sizedBox.width, equals(customWidth));
      expect(sizedBox.height, equals(customHeight));
    });

    testWidgets('has 20px corners and keeps them while pressed',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreUnitButton(
              unit: UnitType.yards,
              onUnitSelected: (_) {},
              width: 80.0,
              height: 56.0,
            ),
          ),
        ),
      );
      expect(
        keyRadius(tester, UnitType.yards.testKey),
        BorderRadius.circular(20),
      );

      final gesture =
          await tester.startGesture(tester.getCenter(find.text('Yards')));
      await tester.pumpAndSettle();

      expect(
        keyRadius(tester, UnitType.yards.testKey),
        BorderRadius.circular(20),
      );
      await gesture.up();
    });
  });

  group('CoreControlButton', () {
    List<(Color?, BoxBorder?)> keyFill(Key key) {
      return find
          .descendant(
            of: find.byKey(key),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container && widget.decoration is BoxDecoration,
            ),
          )
          .evaluate()
          .map((element) => (element.widget as Container).decoration)
          .whereType<BoxDecoration>()
          .where((decoration) => decoration.color != null)
          .map((decoration) => (decoration.color, decoration.border))
          .toList();
    }

    testWidgets('renders clear all action correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.clearAll,
              onControlAction: (_) {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      expect(find.byType(CoreIconWidget), findsOneWidget);
    });

    testWidgets('calls onControlAction when tapped', (tester) async {
      ControlAction? pressedAction;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.clearAll,
              onControlAction: (action) => pressedAction = action,
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreControlButton));
      await tester.pumpAndSettle();

      expect(pressedAction, equals(ControlAction.clearAll));
    });

    testWidgets('has proper semantic labels and hints', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.delete,
              onControlAction: (_) {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(CoreControlButton));
      expect(semantics.label, contains('Delete button'));
      expect(semantics.hint, contains('Deletes the last entered character'));
    });

    testWidgets('the bracket key wears a ( ) face and no icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.paren,
              onControlAction: (_) {},
              height: CoreSpacing.space14,
              width: CoreSpacing.space14,
            ),
          ),
        ),
      );

      expect(find.text('( )'), findsOneWidget);
      expect(find.byType(CoreIconWidget), findsNothing);
      expect(find.byKey(const ValueKey('calc_key_paren')), findsOneWidget);
      final semantics = tester.getSemantics(find.byType(CoreControlButton));
      expect(semantics.label, contains('Bracket button'));
      expect(semantics.hint, contains('Opens a bracket'));
    });

    testWidgets('the bracket key sends paren on every press and keeps its face',
        (tester) async {
      final pressed = <ControlAction>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.paren,
              onControlAction: pressed.add,
              height: CoreSpacing.space14,
              width: CoreSpacing.space14,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreControlButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CoreControlButton));
      await tester.pumpAndSettle();

      expect(pressed, [ControlAction.paren, ControlAction.paren]);
      expect(find.text('( )'), findsOneWidget);
    });

    testWidgets('a disabled control ignores taps and reports itself disabled',
        (tester) async {
      final pressed = <ControlAction>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.paren,
              onControlAction: pressed.add,
              enabled: false,
              height: CoreSpacing.space14,
              width: CoreSpacing.space14,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreControlButton));
      await tester.pumpAndSettle();

      expect(pressed, isEmpty);
      expect(find.text('( )'), findsOneWidget);
      final data = tester
          .getSemantics(find.byType(CoreControlButton))
          .getSemanticsData();
      expect(data.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.label, contains('Bracket button'));
      expect(data.hint, isEmpty);
    });

    for (final enabled in [true, false]) {
      testWidgets(
          'semanticLabel and semanticHint replace the English defaults on '
          '${enabled ? 'an enabled' : 'a disabled'} control', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreControlButton(
                action: ControlAction.paren,
                onControlAction: (_) {},
                enabled: enabled,
                semanticLabel: 'Touche parenthèse',
                semanticHint: 'Ouvre une parenthèse',
                height: CoreSpacing.space14,
                width: CoreSpacing.space14,
              ),
            ),
          ),
        );

        final data = tester
            .getSemantics(find.byType(CoreControlButton))
            .getSemanticsData();
        expect(data.label, contains('Touche parenthèse'));
        expect(data.label, isNot(contains('Bracket button')));
        expect(data.hint, enabled ? 'Ouvre une parenthèse' : isEmpty);
      });
    }

    testWidgets('disabling a control mid-press releases it without firing',
        (tester) async {
      final pressed = <ControlAction>[];
      Widget build({required bool enabled}) => MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreControlButton(
                action: ControlAction.paren,
                onControlAction: pressed.add,
                enabled: enabled,
                height: CoreSpacing.space14,
                width: CoreSpacing.space14,
              ),
            ),
          );
      await tester.pumpWidget(build(enabled: true));

      final gesture = await tester
          .startGesture(tester.getCenter(find.byType(CoreControlButton)));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(build(enabled: false));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(pressed, isEmpty);
      await tester.pumpWidget(build(enabled: true));
      await tester.tap(find.byType(CoreControlButton));
      await tester.pumpAndSettle();
      expect(pressed, [ControlAction.paren]);
    });

    testWidgets('an enabled control keeps its tap action', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.paren,
              onControlAction: (_) {},
              height: CoreSpacing.space14,
              width: CoreSpacing.space14,
            ),
          ),
        ),
      );

      final data = tester
          .getSemantics(find.byType(CoreControlButton))
          .getSemanticsData();
      expect(data.flagsCollection.isEnabled, ui.Tristate.isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    });

    for (final theme in [CoreTheme.light(), CoreTheme.dark()]) {
      testWidgets(
          'isNeutral draws the digit grey with a dark grey icon '
          '- ${theme.brightness.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: CoreControlButton(
                action: ControlAction.delete,
                onControlAction: (_) {},
                isNeutral: true,
                height: 68.0,
                width: 124.0,
              ),
            ),
          ),
        );

        expect(
          keyFill(ControlAction.delete.testKey),
          allOf(
            contains((theme.coreColors.keyboardNumbers, null)),
            isNot(contains((theme.coreColors.keyboardMain, null))),
          ),
        );
        expect(
          tester.widget<CoreIconWidget>(find.byType(CoreIconWidget)).color,
          theme.coreColors.iconGrayDark,
        );
      });
    }

    testWidgets('delete is the dark main key unless isNeutral',
        (tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: CoreControlButton(
              action: ControlAction.delete,
              onControlAction: (_) {},
              height: 68.0,
              width: 124.0,
            ),
          ),
        ),
      );

      expect(
        keyFill(ControlAction.delete.testKey),
        allOf(
          contains((theme.coreColors.keyboardMain, null)),
          isNot(contains((theme.coreColors.keyboardNumbers, null))),
        ),
      );
      expect(
        tester.widget<CoreIconWidget>(find.byType(CoreIconWidget)).color,
        theme.coreColors.textInverse,
      );
    });
  });

  group('CoreResultButton', () {
    testWidgets('renders equals result type correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: '='),
              onTap: () {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      expect(find.text('='), findsOneWidget);
    });

    testWidgets('renders area result type correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: 'Area'),
              onTap: () {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      expect(find.text('AREA'), findsOneWidget);
    });

    testWidgets('customLabel wins over resultType and is rendered verbatim',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: 'Calculate'),
              customLabel: 'Update',
              onTap: () {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      // Sentence case survives: the design's key reads "Update", not "UPDATE".
      expect(find.text('Update'), findsOneWidget);
      expect(find.text('CALCULATE'), findsNothing);
    });

    testWidgets('a custom label drops the calculate hint', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: '='),
              customLabel: 'Update',
              onTap: () {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      // "Update" commits a value; announcing that it calculates a result would
      // be untrue.
      final semantics = tester.getSemantics(find.byType(CoreResultButton));
      expect(semantics.label, contains('Update button'));
      expect(semantics.hint, isEmpty);
    });

    testWidgets('the default result key keeps its calculate hint',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: '='),
              onTap: () {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(CoreResultButton));
      expect(semantics.hint, 'Calculates and displays the result');
    });

    testWidgets('an empty customLabel falls back rather than blanking the key',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: 'Calculate'),
              customLabel: '',
              onTap: () {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      expect(find.text('CALCULATE'), findsOneWidget);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      bool wasTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: 'Volume'),
              onTap: () => wasTapped = true,
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CoreResultButton));
      await tester.pumpAndSettle();

      expect(wasTapped, isTrue);
    });

    testWidgets('has proper semantics', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreResultButton(
              resultType: const ResultType(label: 'Volume'),
              onTap: () {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(CoreResultButton));
      expect(semantics.label, contains('VOLUME button'));
      expect(semantics.hint, contains('Calculates and displays the result'));
    });
  });

  group('Keyboard Buttons Grid View', () {
    testWidgets('displays all button types in a grid layout', (tester) async {
      final buttons = <Widget>[
        CoreDigitInput(
          digit: DigitType.zero,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.one,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.two,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.three,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.four,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.five,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.six,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.seven,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.eight,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.nine,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.decimal,
          onDigitPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreDigitInput(
          digit: DigitType.zero,
          onDigitPressed: (_) {},
          isEmphasized: true,
          height: 60,
          width: 60,
        ),
        CoreOperatorButton(
          operatorType: OperatorType.add,
          onOperatorPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreOperatorButton(
          operatorType: OperatorType.subtract,
          onOperatorPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreOperatorButton(
          operatorType: OperatorType.multiply,
          onOperatorPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreOperatorButton(
          operatorType: OperatorType.divide,
          onOperatorPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreOperatorButton(
          operatorType: OperatorType.percent,
          onOperatorPressed: (_) {},
          height: 60,
          width: 60,
        ),
        CoreUnitButton(
          unit: UnitType.feet,
          onUnitSelected: (_) {},
          height: 60,
          width: 80,
        ),
        CoreUnitButton(
          unit: UnitType.yards,
          onUnitSelected: (_) {},
          height: 60,
          width: 80,
        ),
        CoreUnitButton(
          unit: UnitType.inch,
          onUnitSelected: (_) {},
          height: 60,
          width: 80,
        ),
        CoreUnitButton(
          unit: UnitType.meter,
          onUnitSelected: (_) {},
          height: 60,
          width: 80,
        ),
        CoreUnitButton(
          unit: UnitType.centimeter,
          onUnitSelected: (_) {},
          height: 60,
          width: 80,
        ),
        CoreUnitButton(
          unit: UnitType.millimeter,
          onUnitSelected: (_) {},
          height: 60,
          width: 80,
        ),
        CoreUnitButton(
          unit: UnitType.divideSymbol,
          onUnitSelected: (_) {},
          height: 60,
          width: 60,
        ),
        CoreControlButton(
          action: ControlAction.delete,
          onControlAction: (_) {},
          height: 60,
          width: 60,
        ),
        CoreControlButton(
          action: ControlAction.clearAll,
          onControlAction: (_) {},
          height: 60,
          width: 60,
        ),
        CoreControlButton(
          action: ControlAction.paren,
          onControlAction: (_) {},
          height: 60,
          width: 60,
        ),
        CoreResultButton(
          resultType: const ResultType(label: '='),
          onTap: () {},
          height: 60,
          width: 60,
        ),
        CoreResultButton(
          resultType: const ResultType(label: 'Area'),
          onTap: () {},
          height: 60,
          width: 80,
        ),
        CoreResultButton(
          resultType: const ResultType(label: 'Volume'),
          onTap: () {},
          height: 60,
          width: 80,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: AppColorsExtension.create().pageBackground,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keyboard Buttons Grid View',
                    style: CoreTheme.light()
                        .extension<AppTypographyExtension>()!
                        .titleLargeSemiBold,
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 6,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0,
                    children: buttons,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(CoreDigitInput), findsWidgets);
      expect(find.byType(CoreOperatorButton), findsWidgets);
      expect(find.byType(CoreUnitButton), findsWidgets);
      expect(find.byType(CoreControlButton), findsWidgets);
      expect(find.byType(CoreResultButton), findsWidgets);
    });
  });

  group('press flash', () {
    double flashOpacity(WidgetTester tester) => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.byKey(CoreDigitInput.pressFlashKey),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;

    Future<void> pumpDigit(WidgetTester tester) => tester.pumpWidget(
          MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreDigitInput(
                digit: DigitType.five,
                onDigitPressed: (_) {},
                height: 40.0,
                width: 40.0,
              ),
            ),
          ),
        );

    testWidgets('a key at rest shows no flash', (tester) async {
      await pumpDigit(tester);

      expect(flashOpacity(tester), 0);
    });

    testWidgets('a press dragged off the key fades the flash out',
        (tester) async {
      await pumpDigit(tester);

      final gesture =
          await tester.startGesture(tester.getCenter(find.text('5')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 50));
      expect(flashOpacity(tester), greaterThan(0));

      await gesture.moveBy(const Offset(0, 200));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(flashOpacity(tester), 0);
    });

    Color flashColor(WidgetTester tester) {
      final flash = tester.widget<Container>(
        find.byKey(CoreDigitInput.pressFlashKey),
      );
      return (flash.decoration! as BoxDecoration).color!;
    }

    testWidgets('a pressed key flashes in keyboardPressFlash', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDigitInput(
              digit: DigitType.five,
              onDigitPressed: (_) {},
              height: 40.0,
              width: 40.0,
            ),
          ),
        ),
      );

      final gesture =
          await tester.startGesture(tester.getCenter(find.text('5')));
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        flashColor(tester),
        CoreTheme.light().coreColors.keyboardPressFlash,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
