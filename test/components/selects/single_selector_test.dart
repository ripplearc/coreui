import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

void main() {
  group('SingleItemSelector', () {
    testWidgets('renders label and hint', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleItemSelector<String>(
              labelText: 'Role',
              hintText: 'Select your role',
              modalTitle: 'Select Role',
              items: ['Engineer', 'Designer'],
              selectedItem: null,
              onItemSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Role'), findsOneWidget);
      // Find the InputDecorator
      final decoratorFinder = find.byType(InputDecorator);
      expect(decoratorFinder, findsOneWidget);

      // Grab the widget and inspect its decoration
      final decorator = tester.widget<InputDecorator>(decoratorFinder);
      final decoration = decorator.decoration;

      expect(decoration.hintText, equals('Select your role'));
    });

    testWidgets('opens modal and selects item', (tester) async {
      String? selected;
      final items = ['Engineer', 'Designer'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleItemSelector<String>(
              labelText: 'Role',
              hintText: 'Select your role',
              modalTitle: 'Select Role',
              items: items,
              selectedItem: null,
              onItemSelected: (val) => selected = val,
            ),
          ),
        ),
      );

      // Tap to open modal
      await tester.tap(find.byType(SingleItemSelector<String>));
      await tester.pumpAndSettle();

      // Verify modal and list is shown
      expect(find.text('Select Role'), findsOneWidget);
      expect(find.byKey(const Key('professional_role_list')), findsOneWidget);
      expect(find.text('Engineer'), findsOneWidget);
      expect(find.text('Designer'), findsOneWidget);

      // Tap item
      await tester.tap(find.text('Engineer'));
      await tester.pumpAndSettle();

      // Check if selected was updated
      expect(selected, 'Engineer');
    });

    testWidgets('opens selected item bottom sheet without framework errors',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleItemSelector<String>(
              labelText: 'Role',
              hintText: 'Select your role',
              modalTitle: 'Select Role',
              items: const ['Engineer', 'Designer'],
              selectedItem: 'Designer',
              onItemSelected: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(SingleItemSelector<String>));
      await tester.pumpAndSettle();

      expect(find.text('Select Role'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('displays selected item when default is passed', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleItemSelector<String>(
              labelText: 'Role',
              hintText: 'Select your role',
              modalTitle: 'Select Role',
              items: ['Engineer', 'Designer'],
              selectedItem: 'Engineer',
              onItemSelected: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Engineer'), findsOneWidget);
    });

    testWidgets('onOpen callback is triggered', (tester) async {
      bool opened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleItemSelector<String>(
              labelText: 'Role',
              hintText: 'Select your role',
              modalTitle: 'Select Role',
              items: ['Engineer', 'Designer'],
              selectedItem: null,
              onItemSelected: (_) {},
              onOpen: () => opened = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(SingleItemSelector<String>));
      await tester.pumpAndSettle();

      expect(opened, isTrue);
    });

    testWidgets('the sheet draws the shared handle, not the Material one',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: SingleItemSelector<String>(
              labelText: 'Role',
              hintText: 'Select your role',
              modalTitle: 'Select Role',
              items: ['Engineer', 'Designer'],
              selectedItem: null,
              onItemSelected: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Select your role'));
      await tester.pumpAndSettle();

      final sheet = find.byType(BottomSheet);
      expect(tester.widget<BottomSheet>(sheet).showDragHandle, isFalse);
      final bar = find.descendant(
        of: sheet,
        matching: find.byKey(CoreDragHandle.barKey),
      );
      expect(bar, findsOneWidget);
      expect(tester.getRect(bar).top - tester.getRect(sheet).top, 8);
    });

    testWidgets('does not open when disabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleItemSelector<String>(
              labelText: 'Role',
              hintText: 'Select your role',
              modalTitle: 'Select Role',
              items: ['Engineer', 'Designer'],
              selectedItem: null,
              isDisabled: true,
              onItemSelected: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(SingleItemSelector<String>));
      await tester.pumpAndSettle();

      // Modal should not open
      expect(find.text('Select Role'), findsNothing);
    });

    testWidgets('draws the field focus look when Tab reaches it', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          SingleItemSelector<String>(
            labelText: 'Role',
            modalTitle: 'Select Role',
            items: const ['Engineer', 'Designer'],
            selectedItem: 'Designer',
            onItemSelected: (_) {},
          ),
          theme: CoreTheme.light(),
        ),
      );
      InputDecoration decoration() =>
          tester.widget<TextField>(find.byType(TextField)).decoration
              as InputDecoration;
      final colors = AppColorsExtension.of(
        tester.element(find.byType(TextField)),
      );
      final restingBorder = decoration().enabledBorder as OutlineInputBorder;
      expect(restingBorder.borderSide.color, colors.lineDarkOutline);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final focusedBorder = decoration().enabledBorder as OutlineInputBorder;
      expect(focusedBorder.borderSide.color, colors.outlineHover);
    });

    testWidgets(
        'draws the focus look again when Tab leaves the field and comes back',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleItemSelector<String>(
                labelText: 'Role',
                modalTitle: 'Select Role',
                items: const ['Engineer', 'Designer'],
                selectedItem: 'Designer',
                onItemSelected: (_) {},
              ),
              TextButton(onPressed: () {}, child: const Text('Next')),
            ],
          ),
          theme: CoreTheme.light(),
        ),
      );
      final colors = AppColorsExtension.of(
        tester.element(find.byType(TextField)),
      );
      Color borderColor() => (tester
              .widget<TextField>(find.byType(TextField))
              .decoration!
              .enabledBorder as OutlineInputBorder)
          .borderSide
          .color;
      Color? labelColor() => tester
          .renderObject<RenderParagraph>(find.text('Role'))
          .text
          .style!
          .color;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(borderColor(), colors.outlineHover);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(borderColor(), colors.lineDarkOutline);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pumpAndSettle();
      expect(borderColor(), colors.outlineHover);
      expect(labelColor(), colors.textDark);
    });

    testWidgets('keeps the focus look after the sheet opened with Enter closes',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          SingleItemSelector<String>(
            labelText: 'Role',
            modalTitle: 'Select Role',
            items: const ['Engineer', 'Designer'],
            selectedItem: 'Designer',
            onItemSelected: (_) {},
          ),
          theme: CoreTheme.light(),
        ),
      );
      final colors = AppColorsExtension.of(
        tester.element(find.byType(TextField)),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Select Role'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Select Role'), findsNothing);

      final border = tester
          .widget<TextField>(find.byType(TextField))
          .decoration!
          .enabledBorder as OutlineInputBorder;
      expect(border.borderSide.color, colors.outlineHover);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Role'))
            .text
            .style!
            .color,
        colors.textDark,
      );
    });

    testWidgets('opens the sheet with Enter after Tab', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          SingleItemSelector<String>(
            labelText: 'Role',
            modalTitle: 'Select Role',
            items: const ['Engineer', 'Designer'],
            onItemSelected: (_) {},
          ),
          theme: CoreTheme.light(),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('Select Role'), findsOneWidget);
    });

    Widget roleSelector({bool isDisabled = false}) => buildTestApp(
          SingleItemSelector<String>(
            labelText: 'Role',
            hintText: 'Select your role',
            modalTitle: 'Select Role',
            items: const ['Engineer', 'Designer'],
            isDisabled: isDisabled,
            onItemSelected: (_) {},
          ),
          theme: CoreTheme.light(),
        );

    testWidgets('draws the tap ripple on top of the field', (tester) async {
      await tester.pumpWidget(roleSelector());
      final selector = find.byType(SingleItemSelector<String>);
      final inkLayer = find.byKey(SingleItemSelector.inkLayerKey);

      final gesture = await tester.startGesture(tester.getCenter(selector));
      await tester.pump(kPressTimeout);

      expect(inkLayer, paints..clipPath()..rect());
      await gesture.cancel();
    });

    testWidgets('shows the hint in an empty field', (tester) async {
      await tester.pumpWidget(roleSelector());

      final hint = find.text('Select your role');
      expect(hint, findsOneWidget);
      final fades = tester.widgetList<AnimatedOpacity>(
        find.ancestor(of: hint, matching: find.byType(AnimatedOpacity)),
      );
      for (final fade in fades) {
        expect(fade.opacity, 1, reason: 'the hint must not be faded out');
      }
    });

    testWidgets('a disabled selector dims its chevron and reads as disabled',
        (tester) async {
      await tester.pumpWidget(roleSelector(isDisabled: true));

      final chevron = tester.widget<CoreIconWidget>(
        find.byWidgetPredicate(
          (w) => w is CoreIconWidget && w.icon == CoreIcons.arrowDown,
        ),
      );
      expect(chevron.color, CoreTheme.light().coreColors.iconGrayLight);
      expect(
        tester.getSemantics(find.byType(SingleItemSelector<String>)),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
    });

    testWidgets('meets a11y guidelines for closed field and option list', (tester) async {
      await setupA11yTest(tester);

      final selector = SingleItemSelector<String>(
        labelText: 'Role',
        hintText: 'Select your role',
        modalTitle: 'Select Role',
        items: <String>['Engineer', 'Designer'],
        selectedItem: null,
        onItemSelected: (_) {},
      );

      for (final theme in kA11yTestThemes) {
        await tester.pumpWidget(buildTestApp(selector, theme: theme));
        await tester.pumpAndSettle();
        await expectMeetsTapTargetAndLabelGuidelines(
          tester,
          find.byType(SingleItemSelector<String>),
        );
        await tester.tap(find.byType(SingleItemSelector<String>));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('professional_role_list')), findsOneWidget);
        await expectMeetsTapTargetAndLabelGuidelines(
          tester,
          find.byKey(const Key('professional_role_list')),
        );
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
      }
    });
  });
}
