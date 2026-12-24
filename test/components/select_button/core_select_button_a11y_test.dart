import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  group('CoreSelectButton - radio group', () {
    const levels = ['Detailed', 'Summary', 'Quantities'];
    const groupLabel = 'How much detail to send';

    Widget radioApp({
      List<String> tabs = levels,
      int selectedIndex = 0,
      ValueChanged<int>? onChanged,
      String? groupSemanticsLabel = groupLabel,
      String Function(int position, int count)? positionSemanticsLabelBuilder,
    }) {
      return buildTestApp(
        CoreSelectButton(
          tabs: tabs,
          selectedIndex: selectedIndex,
          onChanged: onChanged,
          groupSemanticsLabel: groupSemanticsLabel,
          positionSemanticsLabelBuilder: positionSemanticsLabelBuilder,
        ),
        theme: CoreTheme.light(),
      );
    }

    SemanticsData semanticsOf(WidgetTester tester, String tab) =>
        tester.getSemantics(find.text(tab)).getSemanticsData();

    Matcher assertsWith(String message) => isA<AssertionError>()
        .having((error) => error.message, 'message', message);

    testWidgets('names the tabs as one radio group', (tester) async {
      await tester.pumpWidget(radioApp());

      final group = tester.getSemantics(find.bySemanticsLabel(groupLabel));
      expect(group.getSemanticsData().role, SemanticsRole.radioGroup);

      final radios = <String>[];
      bool collect(SemanticsNode node) {
        final checked = node.getSemanticsData().flagsCollection.isChecked;
        if (checked != ui.CheckedState.none) radios.add(node.label);
        node.visitChildren(collect);
        return true;
      }

      group.visitChildren(collect);
      expect(radios, [
        'Detailed\n1 of 3',
        'Summary\n2 of 3',
        'Quantities\n3 of 3',
      ]);
    });

    testWidgets('keeps the group name apart from the text beside it',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          Semantics(
            container: true,
            child: Column(
              children: [
                const Text('Level'),
                CoreSelectButton(
                  tabs: levels,
                  selectedIndex: 0,
                  groupSemanticsLabel: groupLabel,
                ),
              ],
            ),
          ),
          theme: CoreTheme.light(),
        ),
      );

      final group = tester.getSemantics(find.bySemanticsLabel(groupLabel));
      expect(group.getSemanticsData().role, SemanticsRole.radioGroup);
    });

    testWidgets('reads a single tab as 1 of 1', (tester) async {
      await tester.pumpWidget(radioApp(tabs: const ['Overall']));

      final data = semanticsOf(tester, 'Overall');
      expect(data.label, 'Overall\n1 of 1');
      expect(data.flagsCollection.isChecked, ui.CheckedState.isTrue);
    });

    testWidgets(
        'reads each tab as a radio button, checked or not, in its place',
        (tester) async {
      await tester.pumpWidget(radioApp(selectedIndex: 1));

      for (final (index, tab) in levels.indexed) {
        final data = semanticsOf(tester, tab);
        expect(data.label, '$tab\n${index + 1} of 3');
        expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
        expect(
          data.flagsCollection.isChecked,
          index == 1 ? ui.CheckedState.isTrue : ui.CheckedState.isFalse,
        );
        expect(data.flagsCollection.isButton, isFalse);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
      }
    });

    testWidgets(
      'adds the Not selected hint and the selected flag on iOS and macOS only',
      (tester) async {
        await tester.pumpWidget(radioApp());
        final spoken = switch (defaultTargetPlatform) {
          TargetPlatform.iOS || TargetPlatform.macOS => (
              hint: 'Not selected',
              checked: ui.Tristate.isTrue,
              unchecked: ui.Tristate.isFalse,
            ),
          TargetPlatform.android ||
          TargetPlatform.fuchsia ||
          TargetPlatform.linux ||
          TargetPlatform.windows =>
            (
              hint: '',
              checked: ui.Tristate.none,
              unchecked: ui.Tristate.none,
            ),
        };

        final checked = semanticsOf(tester, 'Detailed');
        expect(checked.hint, '');
        expect(checked.flagsCollection.isSelected, spoken.checked);

        final unchecked = semanticsOf(tester, 'Summary');
        expect(unchecked.hint, spoken.hint);
        expect(unchecked.flagsCollection.isSelected, spoken.unchecked);
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('picks a tab from a screen reader tap, but not the checked one',
        (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(radioApp(onChanged: picked.add));

      tester.semantics.tap(find.semantics.byLabel('Summary\n2 of 3'));
      tester.semantics.tap(find.semantics.byLabel('Quantities\n3 of 3'));
      tester.semantics.tap(find.semantics.byLabel('Detailed\n1 of 3'));

      expect(picked, [1, 2]);
    });

    testWidgets('moves the check and recounts when the choice and tabs change',
        (tester) async {
      await tester.pumpWidget(radioApp());
      await tester.pumpWidget(radioApp(selectedIndex: 2));
      expect(
        semanticsOf(tester, 'Detailed').flagsCollection.isChecked,
        ui.CheckedState.isFalse,
      );
      expect(
        semanticsOf(tester, 'Quantities').flagsCollection.isChecked,
        ui.CheckedState.isTrue,
      );

      await tester.pumpWidget(
        radioApp(tabs: const ['Overall', 'Per category'], selectedIndex: 1),
      );
      final perCategory = semanticsOf(tester, 'Per category');
      expect(perCategory.label, 'Per category\n2 of 2');
      expect(perCategory.flagsCollection.isChecked, ui.CheckedState.isTrue);
    });

    testWidgets('reads the place from positionSemanticsLabelBuilder',
        (tester) async {
      await tester.pumpWidget(
        radioApp(
          positionSemanticsLabelBuilder: (position, count) =>
              '$position sur $count',
        ),
      );

      expect(semanticsOf(tester, 'Summary').label, 'Summary\n2 sur 3');
    });

    testWidgets(
      'keeps each tab a selected button without a group label',
      (tester) async {
        await tester.pumpWidget(radioApp(groupSemanticsLabel: null));

        final data = semanticsOf(tester, 'Summary');
        expect(data.label, 'Summary');
        expect(data.hint, '');
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isSelected, ui.Tristate.isFalse);
        expect(data.flagsCollection.isChecked, ui.CheckedState.none);
        expect(data.flagsCollection.isInMutuallyExclusiveGroup, isFalse);
        expect(
          find.semantics.byPredicate(
            (node) => node.getSemanticsData().role == SemanticsRole.radioGroup,
          ),
          findsNothing,
        );
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('fails an assert for a blank group label', (tester) async {
      for (final blank in ['', '   ']) {
        await tester.pumpWidget(radioApp(groupSemanticsLabel: blank));
        expect(
          tester.takeException(),
          assertsWith('groupSemanticsLabel must not be blank'),
        );
      }
    });

    testWidgets('fails an assert for a blank place label', (tester) async {
      await tester.pumpWidget(
        radioApp(positionSemanticsLabelBuilder: (position, count) => '  '),
      );

      expect(
        tester.takeException(),
        assertsWith('positionSemanticsLabelBuilder must not return blank text'),
      );
    });

    test('fails an assert for a place builder without a group label', () {
      expect(
        () => CoreSelectButton(
          tabs: levels,
          selectedIndex: 0,
          positionSemanticsLabelBuilder: (position, count) =>
              '$position of $count',
        ),
        throwsAssertionError,
      );
    });

    testWidgets('builds as a radio group with no tabs', (tester) async {
      await tester.pumpWidget(radioApp(tabs: const []));

      expect(tester.takeException(), isNull);
    });

    testWidgets('meets tap target and label guidelines at full width',
        (tester) async {
      await setupA11yTest(tester);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => Padding(
          padding: const EdgeInsets.all(CoreSpacing.space4),
          child: CoreSelectButton(
            tabs: levels,
            selectedIndex: 0,
            fullWidth: true,
            groupSemanticsLabel: groupLabel,
          ),
        ),
        find.byType(CoreSelectButton),
      );
    });

    // The shared guidelines skip a tab at the edge of the scroll view and find
    // no text for a radio label, so size and contrast are measured here.
    testWidgets('keeps tap size and text contrast at full width',
        (tester) async {
      await setupA11yTest(tester);
      double contrast(Color a, Color b) {
        final first = a.computeLuminance() + 0.05;
        final second = b.computeLuminance() + 0.05;
        return first > second ? first / second : second / first;
      }

      for (final theme in kA11yTestThemes) {
        await tester.pumpWidget(
          buildTestApp(
            CoreSelectButton(
              tabs: levels,
              selectedIndex: 0,
              fullWidth: true,
              groupSemanticsLabel: groupLabel,
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();

        for (final (index, tab) in levels.indexed) {
          final size = tester.getSize(
            find.byKey(CoreSelectButton.tapTargetKey(index)),
          );
          expect(size.width, greaterThanOrEqualTo(CoreSpacing.space12));
          expect(size.height, greaterThanOrEqualTo(CoreSpacing.space12));
          final text = switch (tester.widget<Text>(find.text(tab)).style) {
            TextStyle(color: final Color color) => color,
            _ => throw StateError('$tab has no text colour'),
          };
          final fill = index == 0
              ? theme.coreColors.tabsHighlight
              : theme.coreColors.pageBackground;
          expect(contrast(text, fill), greaterThanOrEqualTo(4.5));
        }
      }
    });
  });
}
