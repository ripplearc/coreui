import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

const CoreKeyboardSemantics _callerSemantics = CoreKeyboardSemantics(
  digitLabel: _digitLabel,
  operatorLabel: _operatorLabel,
  unitLabel: _unitLabel,
  controlLabel: _controlLabel,
  controlHint: _controlHint,
  resultLabel: _resultLabel,
  resultHint: 'Calcule le résultat',
  dragHandle: 'Poignée du clavier',
  viewAllLabel: 'Tout afficher, toutes les touches de fonction',
  viewAllHint: 'Ouvre la feuille des groupes',
  unitSystemSwitch: 'Système de mesure',
  groupHeader: _groupHeader,
  reorderHandle: _reorderHandle,
);

String _digitLabel(DigitType digit) => 'Touche ${digit.label}';

String _operatorLabel(OperatorType operatorType) =>
    'Touche ${operatorType.symbol}';

String _unitLabel(UnitType unit) => 'Touche ${unit.label}';

String _controlLabel(ControlAction action) => 'Touche ${action.name}';

String _controlHint(ControlAction action) => 'Indice ${action.name}';

String _resultLabel(String face) => 'Touche $face';

String _groupHeader(String groupLabel) =>
    'Groupe $groupLabel, sélectionne le groupe';

String _reorderHandle(String groupLabel) => 'Déplacer $groupLabel';

const CoreKeyboardLabels _callerLabels = CoreKeyboardLabels(
  viewAll: 'Tout afficher',
  functionKeys: 'Touches de fonction',
  groupHeader: _groupHeaderText,
  measurementSystem: 'Système de mesure des unités',
  imperial: 'Impérial',
  metric: 'Métrique',
);

String _groupHeaderText(String groupLabel) => 'Groupe $groupLabel';

void _expectVisibleStartsSpoken(String visible) {
  expect(find.bySemanticsLabel(RegExp('^${RegExp.escape(visible)}, ')),
      findsOneWidget,
      reason: 'the spoken label starts with the visible "$visible" '
          '(WCAG 2.5.3), so a voice control user can say it');
}

void _expectTapTarget(WidgetTester tester, Finder finder) {
  final size = tester.getSemantics(finder).rect.size;
  expect(size.width, greaterThanOrEqualTo(kMinInteractiveDimension));
  expect(size.height, greaterThanOrEqualTo(kMinInteractiveDimension));
}

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  group('CoreKeyboard – accessibility', () {
    final testGroups = [
      FunctionGroup(
        name:
            const GroupNameType(id: "Basic Geometry", label: "Basic Geometry"),
        keys: [
          KeyType(
              groupName: 'Basic Geometry',
              id: 'Area',
              label: 'Area',
              action: () {}),
          KeyType(
            groupName: 'Basic Geometry',
            id: 'Perimeter',
            label: 'Perimeter',
            action: () {},
          ),
        ],
      ),
    ];

    Widget buildTestKeyboard({
      bool parenEnabled = true,
      bool resultEnabled = true,
      String? parenSemanticLabel,
      CoreKeyboardSemantics semantics = CoreKeyboardSemantics.english,
      CoreKeyboardLabels labels = CoreKeyboardLabels.english,
    }) {
      return CoreKeyboard(
        labels: labels,
        currentGroup:
            const GroupNameType(id: "Basic Geometry", label: "Basic Geometry"),
        allGroups: testGroups,
        onDigitPressed: (_) {},
        onUnitSelected: (_) {},
        onOperatorPressed: (_) {},
        onControlAction: (_) {},
        onResultTapped: () {},
        onGroupSelected: (_) {},
        onKeyTapped: (_) {},
        onUnitSystemChanged: (_) {},
        parenEnabled: parenEnabled,
        resultEnabled: resultEnabled,
        parenSemanticLabel: parenSemanticLabel,
        semantics: semantics,
      );
    }

    final keyTypesToTest = [
      (kind: 'digit', key: DigitType.five.testKey, label: 'Touche 5'),
      (kind: 'operator', key: OperatorType.add.testKey, label: 'Touche +'),
      (kind: 'unit', key: UnitType.feet.testKey, label: 'Touche Feet'),
      (
        kind: 'control',
        key: ControlAction.delete.testKey,
        label: 'Touche delete',
      ),
      (kind: 'result', key: CoreResultButton.testKey, label: 'Touche ='),
    ];

    for (final keyType in keyTypesToTest) {
      testWidgets(
        '${keyType.kind} keys meet tap target and label guidelines',
        (tester) async {
          await setupA11yTest(
            tester,
            screenSize: const Size(1100, 1600),
          );

          await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
            tester,
            (_) => buildTestKeyboard(),
            find.byKey(keyType.key),
          );
          _expectTapTarget(tester, find.byKey(keyType.key));
        },
      );
    }

    for (final keyType in keyTypesToTest) {
      testWidgets(
        '${keyType.kind} keys labelled by the caller meet the guidelines',
        (tester) async {
          await setupA11yTest(
            tester,
            screenSize: const Size(1100, 1600),
          );

          await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
            tester,
            (_) => buildTestKeyboard(semantics: _callerSemantics),
            find.byKey(keyType.key),
          );
          _expectTapTarget(tester, find.byKey(keyType.key));

          final semantics = tester.getSemantics(find.byKey(keyType.key));
          expect(semantics.label, keyType.label);
        },
      );
    }

    testWidgets(
      'View all labelled by the caller meets the guidelines and is at least '
      '48 dp',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (_) => buildTestKeyboard(semantics: _callerSemantics),
          find.bySemanticsLabel(_callerSemantics.viewAllLabel),
        );
        _expectTapTarget(
            tester, find.bySemanticsLabel(_callerSemantics.viewAllLabel));
      },
    );

    testWidgets(
      'the drag handle announces the caller\'s label in both themes',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        for (final theme in kA11yTestThemes) {
          await tester.pumpWidget(buildTestApp(
            buildTestKeyboard(semantics: _callerSemantics),
            theme: theme,
          ));
          await tester.pumpAndSettle();

          expect(find.bySemanticsLabel('Poignée du clavier'), findsOneWidget);
          expect(find.bySemanticsLabel('Keyboard drag handle'), findsNothing);
        }
      },
    );

    testWidgets(
      'the bracket key meets tap target and label guidelines',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (_) => buildTestKeyboard(),
          find.byKey(ControlAction.paren.testKey),
        );
      },
    );

    testWidgets(
      'a bracket key labelled by the caller meets the guidelines',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (_) => buildTestKeyboard(parenSemanticLabel: 'Touche parenthèse'),
          find.byKey(ControlAction.paren.testKey),
        );
        _expectTapTarget(tester, find.byKey(ControlAction.paren.testKey));

        final semantics =
            tester.getSemantics(find.byKey(ControlAction.paren.testKey));
        expect(semantics.label, 'Touche parenthèse');
      },
    );

    testWidgets(
      'a disabled bracket key keeps the keyboard within guidelines',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (_) => buildTestKeyboard(parenEnabled: false),
          find.byKey(ControlAction.paren.testKey),
        );

        final semantics =
            tester.getSemantics(find.byKey(ControlAction.paren.testKey));
        expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
      },
    );

    testWidgets(
      'a disabled result key keeps the keyboard within guidelines and reads '
      'as disabled with no hint',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (_) => buildTestKeyboard(resultEnabled: false),
          find.byKey(CoreResultButton.testKey),
        );

        final semantics =
            tester.getSemantics(find.byKey(CoreResultButton.testKey));
        expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
        expect(semantics.hint, isEmpty);
        expect(
          semantics.getSemanticsData().hasAction(ui.SemanticsAction.tap),
          isFalse,
        );
      },
    );

    testWidgets(
      'drag handle meets tap target and label guidelines',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (_) => buildTestKeyboard(),
          find.bySemanticsLabel('Keyboard drag handle'),
        );
      },
    );

    testWidgets(
      'the drag handle node is 48 dp tall over the 20 dp handle, open and '
      'collapsed',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          buildTestApp(buildTestKeyboard(), theme: CoreTheme.light()),
        );
        await tester.pumpAndSettle();
        final node = find.bySemanticsLabel('Keyboard drag handle');

        for (final state in ['open', 'collapsed']) {
          final drawn = tester.getRect(find.byType(CoreDragHandle));
          final rect = tester.getSemantics(node).rect;
          expect(drawn.height, CoreDragHandle.height, reason: state);
          expect(rect.top, 0, reason: state);
          expect(
            rect.height,
            CoreDragHandleArea.minTapTargetSize,
            reason: '$state: the node covers the touch area, not the bar',
          );
          expect(
            tester.getSemantics(node),
            matchesSemantics(
              label: 'Keyboard drag handle',
              hasTapAction: true,
              hasFocusAction: true,
              isFocusable: true,
            ),
            reason: state,
          );
          await tester.tap(node);
          await tester.pumpAndSettle();
        }
        handle.dispose();
      },
    );

    testWidgets(
      'collapsed drag handle meets tap target and label guidelines',
      (tester) async {
        await setupA11yTest(
          tester,
          screenSize: const Size(1100, 1600),
        );

        for (final theme in kA11yTestThemes) {
          await tester.pumpWidget(
            buildTestApp(
              buildTestKeyboard(),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.bySemanticsLabel('Keyboard drag handle'));
          await tester.pumpAndSettle();

          await expectMeetsTapTargetAndLabelGuidelines(
            tester,
            find.bySemanticsLabel('Keyboard drag handle'),
          );
        }
      },
    );

    testWidgets(
      'the View all sheet handle adds no unlabelled tap target and closes '
      'the sheet in both themes',
      (tester) async {
        await setupA11yTest(tester, screenSize: const Size(1100, 1600));

        for (final theme in kA11yTestThemes) {
          await tester.pumpWidget(
            buildTestApp(buildTestKeyboard(), theme: theme),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('View all'));
          await tester.pumpAndSettle();

          final sheet = find.byType(CoreFunctionKeyBottomSheet);
          await expectMeetsTapTargetAndLabelGuidelines(
            tester,
            sheet,
            checkTapTargetSize: false,
            checkTextContrast: false,
          );
          await tester.tapAt(
            tester.getRect(sheet).topCenter + const Offset(0, 47),
          );
          await tester.pumpAndSettle();

          expect(sheet, findsNothing);
        }
      },
    );

    testWidgets(
      'the drag handle takes a tap 47 dp under the keyboard top, open and '
      'collapsed, and Tab draws its focus ring, in both themes',
      (tester) async {
        await setupA11yTest(tester, screenSize: const Size(1100, 1600));

        for (final theme in kA11yTestThemes) {
          await tester.pumpWidget(
            buildTestApp(buildTestKeyboard(), theme: theme),
          );
          await tester.pumpAndSettle();
          final keyboard = find.byType(CoreKeyboard);
          SizeTransition keys() =>
              tester.widget<SizeTransition>(find.byType(SizeTransition));

          await tester.tapAt(
            tester.getTopLeft(keyboard) + const Offset(CoreSpacing.space5, 47),
          );
          await tester.pumpAndSettle();
          expect(keys().sizeFactor.value, 0.0);

          await tester.tapAt(
            tester.getTopLeft(keyboard) + const Offset(CoreSpacing.space5, 47),
          );
          await tester.pumpAndSettle();
          expect(keys().sizeFactor.value, 1.0);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(find.byKey(CoreDragHandle.focusRingKey), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
        }
      },
    );

    testWidgets(
      'View all sheet drag handles are announced with the reorder label',
      (tester) async {
        await setupA11yTest(tester, screenSize: const Size(600, 1000));

        for (final theme in kA11yTestThemes) {
          await tester.pumpWidget(
            buildTestApp(
              CoreKeyboard(
                currentGroup: const GroupNameType(
                    id: "Basic Geometry", label: "Basic Geometry"),
                allGroups: testGroups,
                onDigitPressed: (_) {},
                onUnitSelected: (_) {},
                onOperatorPressed: (_) {},
                onControlAction: (_) {},
                onResultTapped: () {},
                onGroupSelected: (_) {},
                onKeyTapped: (_) {},
                onUnitSystemChanged: (_) {},
                onGroupsReordered: (_, __) {},
                reorderSemanticsLabelBuilder: (label) => 'Reorder $label group',
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('View all'));
          await tester.pumpAndSettle();

          expect(
            find.bySemanticsLabel(RegExp('Reorder Basic Geometry group')),
            findsOneWidget,
          );
          await expectMeetsTapTargetAndLabelGuidelines(
            tester,
            find.byType(CoreFunctionKeyBottomSheet),
            checkTapTargetSize: false,
            checkLabeledTapTarget: true,
            checkTextContrast: false,
          );

          await tester.tap(find.descendant(
            of: find.byType(CoreFunctionKeyBottomSheet),
            matching: find.text('Basic Geometry group'),
          ));
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'with a label set, View all and the sheet meet the label guideline in '
      'both themes and no node on the sheet reads an English literal',
      (tester) async {
        await setupA11yTest(tester, screenSize: const Size(1100, 1600));

        await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
          tester,
          (_) => buildTestKeyboard(
            semantics: _callerSemantics,
            labels: _callerLabels,
          ),
          find.bySemanticsLabel(_callerSemantics.viewAllLabel),
        );
        _expectTapTarget(
            tester, find.bySemanticsLabel(_callerSemantics.viewAllLabel));

        await setupA11yTest(tester, screenSize: const Size(600, 1000));
        for (final theme in kA11yTestThemes) {
          await tester.pumpWidget(buildTestApp(
            buildTestKeyboard(
              semantics: _callerSemantics,
              labels: _callerLabels,
            ),
            theme: theme,
          ));
          await tester.pumpAndSettle();

          _expectVisibleStartsSpoken(_callerLabels.viewAll);

          await tester.tap(find.text('Tout afficher'));
          await tester.pumpAndSettle();

          _expectVisibleStartsSpoken(
              _callerLabels.groupHeader('Basic Geometry'));

          await expectMeetsTapTargetAndLabelGuidelines(
            tester,
            find.byType(CoreFunctionKeyBottomSheet),
            checkTapTargetSize: false,
            checkLabeledTapTarget: true,
            checkTextContrast: false,
          );
          expect(find.bySemanticsLabel('Touches de fonction'), findsOneWidget);
          expect(find.bySemanticsLabel('Système de mesure des unités'),
              findsOneWidget);
          expect(find.bySemanticsLabel(RegExp('Groupe Basic Geometry')),
              findsWidgets);
          for (final english in [
            'Function keys',
            'Measurement System',
            'Imperial',
            'Metric',
            'View all',
            'Basic Geometry group',
          ]) {
            expect(find.bySemanticsLabel(RegExp(RegExp.escape(english))),
                findsNothing,
                reason: '"$english" is an English literal from coreui');
          }

          await tester.tap(find.descendant(
            of: find.byType(CoreFunctionKeyBottomSheet),
            matching: find.text('Groupe Basic Geometry'),
          ));
          await tester.pumpAndSettle();
        }
      },
    );
  });
}
