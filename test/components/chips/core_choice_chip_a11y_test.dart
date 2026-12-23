import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

void main() {
  group('CoreChoiceChip – accessibility', () {
    for (final selected in [true, false]) {
      final state = selected ? 'selected' : 'not selected';
      testWidgets('is one button read as its label and as $state', (
        tester,
      ) async {
        await setupA11yTest(tester);
        await tester.pumpWidget(
          buildTestApp(
            CoreChoiceChip(label: '20%', selected: selected, onTap: () {}),
            theme: CoreTheme.light(),
          ),
        );

        final node = tester.getSemantics(find.byType(CoreChoiceChip));
        expect(node.label, '20%');
        expect(node.flagsCollection.isButton, isTrue);
        expect(node.flagsCollection.isEnabled, ui.Tristate.isTrue);
        expect(
          node.flagsCollection.isSelected,
          selected ? ui.Tristate.isTrue : ui.Tristate.isFalse,
        );
        expect(
            node.getSemanticsData().hasAction(ui.SemanticsAction.tap), isTrue);
      });
    }

    testWidgets('reads a category chip as the name, then the rate', (
      tester,
    ) async {
      await setupA11yTest(tester);
      await tester.pumpWidget(
        buildTestApp(
          CoreChoiceChip(
            label: 'Materials',
            detail: '20%',
            selected: true,
            onTap: () {},
          ),
          theme: CoreTheme.light(),
        ),
      );

      final node = tester.getSemantics(find.byType(CoreChoiceChip));
      expect(node.label, 'Materials 20%');
    });

    testWidgets('reads semanticLabel in place of the words on the chip', (
      tester,
    ) async {
      await setupA11yTest(tester);
      await tester.pumpWidget(
        buildTestApp(
          CoreChoiceChip(
            label: r'$ amount',
            semanticLabel: 'Type a dollar amount',
            selected: false,
            onTap: () {},
          ),
          theme: CoreTheme.light(),
        ),
      );

      final node = tester.getSemantics(find.byType(CoreChoiceChip));
      expect(node.label, 'Type a dollar amount');
    });

    testWidgets('a screen reader tap calls onTap', (tester) async {
      await setupA11yTest(tester);
      var taps = 0;
      await tester.pumpWidget(
        buildTestApp(
          CoreChoiceChip(label: '10%', selected: false, onTap: () => taps++),
          theme: CoreTheme.light(),
        ),
      );
      final handle = tester.ensureSemantics();

      tester.semantics.tap(find.semantics.byLabel('10%'));
      await tester.pumpAndSettle();
      tester.semantics.tap(find.semantics.byLabel('10%'));
      await tester.pumpAndSettle();

      expect(taps, 2);
      handle.dispose();
    });

    testWidgets('Enter and Space activate a chip reached by Tab', (
      tester,
    ) async {
      await setupA11yTest(tester);
      var taps = 0;
      await tester.pumpWidget(
        buildTestApp(
          CoreChoiceChip(label: '10%', selected: false, onTap: () => taps++),
          theme: CoreTheme.light(),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(taps, 2);
    });

    testWidgets('a disabled chip is skipped by Tab and read as disabled', (
      tester,
    ) async {
      await setupA11yTest(tester);
      await tester.pumpWidget(
        buildTestApp(
          const CoreChoiceChip(label: '10%', selected: false, onTap: null),
          theme: CoreTheme.light(),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(find.byKey(CoreChoiceChip.focusRingKey), findsNothing);
      final node = tester.getSemantics(find.byType(CoreChoiceChip));
      expect(node.label, '10%');
      expect(node.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(
          node.getSemanticsData().hasAction(ui.SemanticsAction.tap), isFalse);
    });

    testWidgets('each chip of a grid row is its own node, disabled too', (
      tester,
    ) async {
      await setupA11yTest(tester);
      await tester.pumpWidget(
        buildTestApp(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CoreChoiceChip(label: '10%', selected: false, onTap: null),
              CoreChoiceChip(label: '20%', selected: false, onTap: null),
            ],
          ),
          theme: CoreTheme.light(),
        ),
      );
      final handle = tester.ensureSemantics();

      expect(find.semantics.byLabel('10%'), findsOne);
      expect(find.semantics.byLabel('20%'), findsOne);
      handle.dispose();
    });

    testWidgets('a chip in a labelled group is its own button', (tester) async {
      await setupA11yTest(tester);
      await tester.pumpWidget(
        buildTestApp(
          Semantics(
            container: true,
            label: 'Markup presets',
            child: CoreChoiceChip(label: '10%', selected: false, onTap: () {}),
          ),
          theme: CoreTheme.light(),
        ),
      );
      final handle = tester.ensureSemantics();

      expect(find.semantics.byLabel('10%'), findsOne);
      expect(find.semantics.byLabel('Markup presets'), findsOne);
      handle.dispose();
    });

    testWidgets('meets tap target, label and contrast guidelines', (
      tester,
    ) async {
      await setupA11yTest(tester);
      for (final (detail, selected) in [
        (null, true),
        (null, false),
        ('20%', true),
        ('20%', false),
      ]) {
        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (theme) => SizedBox(
            width: 121,
            child: CoreChoiceChip(
              label: detail == null ? '10%' : 'Materials',
              detail: detail,
              selected: selected,
              onTap: () {},
            ),
          ),
          find.byType(CoreChoiceChip),
        );
      }
    });
  });
}
