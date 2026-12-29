import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';
import 'display_area_test_helpers.dart';

void main() {
  const historyKey = Key('history_button');
  const pillKey = Key('units_pill');
  const emptyKey = Key('empty_history');
  const titleKey = Key('display_area_history_title');
  const valueKey = Key('display_area_value');
  const previousKey = Key('display_area_previous_section');

  const words = CoreDisplayStageActions(
    showWholeTapeLabel: 'Show whole tape',
    showEarlierSessionLabel: 'Show earlier session',
    openHistoryLabel: 'Open history',
    wholeTapeAnnouncement: 'Whole tape',
    earlierSessionAnnouncement: 'Earlier session',
    historyAnnouncement: 'History',
    displayLabel: 'Display',
  );
  const sessions = [
    CoreHistorySessionData(
      id: 'older',
      dateLabel: 'Yesterday',
      value: '7ft',
      chipsList: [
        CoreCalculatorChip(value: '7ft', type: CoreCalculatorChipType.editable),
      ],
    ),
    CoreHistorySessionData(
      id: 'newer',
      dateLabel: 'Today',
      value: '60ft²',
      chipsList: [
        CoreCalculatorChip(
            value: '12ft', type: CoreCalculatorChipType.editable),
      ],
    ),
  ];

  List<CoreCalculatorChip> tapeOf(int chips) => [
        for (var i = 1; i <= chips; i++)
          CoreCalculatorChip(
              value: '$i', type: CoreCalculatorChipType.editable),
      ];

  late FocusNode buttonFocus;
  late FocusNode titleFocus;
  late DisplayAreaStage stage;
  late List<CoreHistorySessionData> shownSessions;
  late int chips;
  late CoreDisplayStageActions? actions;
  late String? value;
  late String? label;
  late bool hasError;
  late String errorTitle;
  late List<CoreDependentKeyData> dependentKeys;
  late Widget emptyState;
  late StateSetter update;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  setUp(() {
    buttonFocus = FocusNode();
    titleFocus = FocusNode();
    stage = DisplayAreaStage.collapsed;
    shownSessions = sessions;
    chips = 0;
    actions = words;
    value = '9';
    label = null;
    hasError = false;
    errorTitle = 'Error';
    dependentKeys = const [];
    emptyState = const Text('No calculations yet', key: emptyKey);
  });

  tearDown(() {
    buttonFocus.dispose();
    titleFocus.dispose();
  });

  Widget display({
    bool hasPill = true,
    bool hasEmptyState = true,
    bool hasButton = true,
    String? title = 'History',
    bool hasTitleFocus = true,
    bool hasButtonFocus = true,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        update = setState;
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            value: value,
            label: label,
            hasError: hasError,
            errorTitle: errorTitle,
            errorMessage: 'Division by zero',
            dependentKeys: dependentKeys,
            chipsList: tapeOf(chips),
            previousSessions: shownSessions,
            onPreviousSessionTapped: (_) {},
            restoreSemanticsLabel: testRestoreSemanticsLabel,
            stage: stage,
            onStageChanged: (next) => setState(() => stage = next),
            stageActions: actions,
            historyTitle: title,
            historyTitleFocusNode: hasTitleFocus ? titleFocus : null,
            historyEmptyState: hasEmptyState ? emptyState : null,
            emptyTapeTrailing: hasPill
                ? CoreButton(
                    key: pillKey,
                    size: CoreButtonSize.small,
                    fullWidth: false,
                    variant: CoreButtonVariant.secondary,
                    onPressed: () {},
                    label: 'Imperial',
                  )
                : null,
            topRowTrailing: hasButton
                ? CoreStandardIconButton(
                    key: historyKey,
                    icon: CoreIcons.history,
                    semanticLabel: 'History',
                    focusNode: hasButtonFocus ? buttonFocus : null,
                    onTap: () =>
                        setState(() => stage = DisplayAreaStage.fullScreen),
                  )
                : null,
          ),
        );
      },
    );
  }

  Future<void> pumpDisplay(
    WidgetTester tester, {
    bool hasPill = true,
    bool hasEmptyState = true,
    bool hasButton = true,
    String? title = 'History',
    bool hasTitleFocus = true,
    bool hasButtonFocus = true,
    double textScale = 1,
    Size size = const Size(390, 844),
    TextDirection textDirection = TextDirection.ltr,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: CoreTheme.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: Scaffold(
        body: Directionality(
          textDirection: textDirection,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: display(
              hasPill: hasPill,
              hasEmptyState: hasEmptyState,
              hasButton: hasButton,
              title: title,
              hasTitleFocus: hasTitleFocus,
              hasButtonFocus: hasButtonFocus,
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  List<String?> actionLabels(WidgetTester tester) {
    final ids = tester
        .getSemantics(find.byKey(valueKey))
        .getSemanticsData()
        .customSemanticsActionIds;
    return [
      if (ids != null)
        for (final id in ids) CustomSemanticsAction.getAction(id)!.label,
    ];
  }

  Future<void> showStage(WidgetTester tester, DisplayAreaStage next) async {
    update(() => stage = next);
    await tester.pumpAndSettle();
  }

  List<String> wordsBrokenInside(WidgetTester tester, String text) {
    final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
    return [
      for (final word in RegExp(r'\S+').allMatches(text))
        if (paragraph
                .getBoxesForSelection(TextSelection(
                  baseOffset: word.start,
                  extentOffset: word.end,
                ))
                .map((box) => box.top)
                .toSet()
                .length >
            1)
          word.group(0) as String,
    ];
  }

  Rect historyRect(WidgetTester tester) =>
      tester.getRect(find.byKey(historyKey));

  double closeCentre(WidgetTester tester) => tester
      .getRect(find.ancestor(
        of: find.byIcon(CoreIcons.cross.materialIcon ?? Icons.close),
        matching: find.byType(CoreIconWidget),
      ))
      .center
      .dy;

  double listTop(WidgetTester tester) => tester
      .getRect(find
          .ancestor(
            of: find.byKey(previousKey),
            matching: find.byType(SingleChildScrollView),
          )
          .first)
      .top;

  group('CoreDisplayArea top row trailing', () {
    for (final textScale in [1.0, 1.9, 2.0, 3.0]) {
      testWidgets(
          'stays at the end of the top row on the close icon\'s centre line, '
          'for an empty, a short and a long tape at every stage, with text at '
          '${textScale}x', (tester) async {
        await pumpDisplay(tester, textScale: textScale);
        const place = Rect.fromLTWH(390 - 12 - 48, 8, 48, 48);

        for (final tape in [0, 1, 5, 6, 12]) {
          chips = tape;
          for (final next in DisplayAreaStage.values) {
            await showStage(tester, next);
            final reason = '$tape chips, ${next.name}';

            expect(historyRect(tester), place, reason: reason);
            if (next == DisplayAreaStage.collapsed ||
                next == DisplayAreaStage.expandedCurrent) {
              expect(closeCentre(tester), place.center.dy, reason: reason);
            }
            expect(tester.takeException(), isNull, reason: reason);
          }
        }
      });
    }

    testWidgets('typing hides the units pill and leaves the button',
        (tester) async {
      await pumpDisplay(tester);
      expect(find.byKey(pillKey), findsOneWidget);
      final before = historyRect(tester);
      expect(
        tester.getRect(find.byKey(pillKey)).right,
        lessThanOrEqualTo(before.left),
      );

      update(() => chips = 1);
      await tester.pumpAndSettle();

      expect(find.byKey(pillKey), findsNothing);
      expect(historyRect(tester), before);
    });

    testWidgets('keeps its place over an empty tape with no units pill',
        (tester) async {
      await pumpDisplay(tester, hasPill: false);

      expect(historyRect(tester).center.dy, closeCentre(tester));
      expect(
        tester.getRect(find.text(testHistoryPlaceholder)).right,
        lessThanOrEqualTo(historyRect(tester).left),
      );
    });

    for (final (name, shownValue) in [('a value', '9'), ('no value', null)]) {
      testWidgets(
          'on a 320 dp phone with text at twice the size nothing overflows, '
          'is cut or reaches under the button, with $name', (tester) async {
        value = shownValue;
        await pumpDisplay(tester, size: const Size(320, 640), textScale: 2);

        expect(tester.takeException(), isNull);
        final history = historyRect(tester);
        final pill = tester.getRect(find.byKey(pillKey));
        final hint = tester.getRect(find.text(testHistoryPlaceholder));
        final area = tester.getRect(find.byType(CoreDisplayArea));
        expect(pill.right, lessThanOrEqualTo(history.left));
        expect(hint.right, lessThanOrEqualTo(history.left));
        expect(hint.overlaps(pill), isFalse);
        expect(wordsBrokenInside(tester, testHistoryPlaceholder), isEmpty);
        expect(pill.bottom, lessThanOrEqualTo(area.bottom));
        if (shownValue == null) return;
        final valueRect =
            tester.getRect(find.byKey(const Key('display_area_value')));
        expect(valueRect.top, greaterThanOrEqualTo(pill.bottom));
        expect(valueRect.bottom, lessThanOrEqualTo(area.bottom));
      });
    }

    testWidgets(
        'the units pill stays on the button\'s line beside a placeholder that '
        'wraps past it', (tester) async {
      await pumpDisplay(tester, textScale: 2);

      final hint = tester.getRect(find.text(testHistoryPlaceholder));
      final pill = tester.getRect(find.byKey(pillKey));
      expect(hint.height, greaterThan(48));
      expect(hint.right, lessThanOrEqualTo(pill.left));
      expect(pill.center.dy, historyRect(tester).center.dy);
    });

    testWidgets('no chip of the tape and no date of the peek is under it',
        (tester) async {
      shownSessions = const [
        CoreHistorySessionData(
          dateLabel: 'Wednesday, September 30, 2026, at the building site',
          value: '7ft',
          chipsList: [],
        ),
      ];
      await pumpDisplay(tester);
      update(() => chips = 12);
      for (final next in [
        DisplayAreaStage.collapsed,
        DisplayAreaStage.expandedCurrent,
      ]) {
        await showStage(tester, next);
        final tape = tester
            .widget<CoreDisplayArea>(find.byType(CoreDisplayArea))
            .chipsList;
        for (var i = 1; i <= 12; i++) {
          expect(
            tester.getRect(find.byWidget(tape[i - 1])).right,
            lessThanOrEqualTo(historyRect(tester).left),
            reason: 'chip $i, ${next.name}',
          );
        }
      }

      await showStage(tester, DisplayAreaStage.expandedPrevious);
      expect(
        tester.getRect(find.textContaining('September')).right,
        lessThanOrEqualTo(historyRect(tester).left),
      );

      double roomForTheDate() => tester
          .renderObject<RenderBox>(find.textContaining('September'))
          .constraints
          .maxWidth;
      final roomAtThePeek = roomForTheDate();
      await showStage(tester, DisplayAreaStage.fullScreen);
      expect(
        roomForTheDate() - roomAtThePeek,
        CoreStandardIconButton.tapTargetSize + 12 - 16,
        reason: 'the button is over the title there, not over the date',
      );
    });

    testWidgets('a tape below the peek may use the whole row again',
        (tester) async {
      await pumpDisplay(tester);
      update(() => chips = 12);
      await showStage(tester, DisplayAreaStage.expandedPrevious);

      final tape = tester
          .widget<CoreDisplayArea>(find.byType(CoreDisplayArea))
          .chipsList;
      final rows = tester.renderObject<RenderBox>(find.ancestor(
        of: find.byWidget(tape.first),
        matching: find.byWidgetPredicate((widget) => widget is Wrap),
      ));
      expect(rows.constraints.maxWidth, 390 - 32);
    });

    testWidgets('follows the reading direction', (tester) async {
      await pumpDisplay(tester, textDirection: TextDirection.rtl);

      expect(historyRect(tester).left, 12);
    });

    testWidgets('one tap opens the full list from each stage', (tester) async {
      await pumpDisplay(tester);
      update(() => chips = 6);
      for (final from in DisplayAreaStage.values) {
        await showStage(tester, from);

        await tester.tap(find.byKey(historyKey));
        await tester.pumpAndSettle();

        expect(stage, DisplayAreaStage.fullScreen, reason: from.name);
        expect(find.text('Yesterday'), findsOneWidget);
        expect(find.byKey(titleKey), findsOneWidget);
      }
    });

    testWidgets('keeps the focus while the stage changes under it',
        (tester) async {
      await pumpDisplay(tester);
      buttonFocus.requestFocus();
      await tester.pumpAndSettle();

      for (final next in DisplayAreaStage.values) {
        await showStage(tester, next);
        expect(buttonFocus.hasFocus, isTrue, reason: next.name);
      }
    });

    testWidgets('a button that keeps its own focus node stays focused too',
        (tester) async {
      await pumpDisplay(tester, hasButtonFocus: false);
      FocusNode focusOfTheButton() => Focus.of(tester.element(find.descendant(
            of: find.byKey(historyKey),
            matching: find.byType(CoreIconWidget),
          )));
      focusOfTheButton().requestFocus();
      await tester.pumpAndSettle();

      for (final next in DisplayAreaStage.values) {
        await showStage(tester, next);
        expect(focusOfTheButton().hasFocus, isTrue, reason: next.name);
      }
    });

    testWidgets('a key under the value keeps the focus from stage to stage',
        (tester) async {
      Widget area(DisplayAreaStage stage) => MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreDisplayArea(
                closeSemanticLabel: testCloseSemanticLabel,
                historyPlaceholder: testHistoryPlaceholder,
                value: '9ft',
                dependentKeys: [
                  CoreDependentKeyData(
                    kind: CoreDependentKeyKind.editable,
                    label: 'Rate',
                    value: '5',
                    onPressed: () {},
                  ),
                ],
                stage: stage,
              ),
            ),
          );
      await tester.pumpWidget(area(DisplayAreaStage.collapsed));
      await tester.pumpAndSettle();
      FocusNode focus() => Focus.of(tester.element(find
          .descendant(
            of: find.byKey(CoreDisplayArea.dependentKeyTestKey(0)),
            matching: find.byType(RichText),
          )
          .first));
      focus().requestFocus();
      await tester.pumpAndSettle();

      for (final next in DisplayAreaStage.values) {
        await tester.pumpWidget(area(next));
        await tester.pumpAndSettle();
        expect(focus().hasFocus, isTrue, reason: next.name);
      }
    });
  });

  group('CoreDisplayArea history list', () {
    testWidgets(
        'the title is a focusable heading above the list, on the '
        'button\'s row, and shows at full screen only', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpDisplay(tester);
      for (final next in DisplayAreaStage.values) {
        await showStage(tester, next);
        expect(
          find.byKey(titleKey),
          next == DisplayAreaStage.fullScreen ? findsOneWidget : findsNothing,
        );
      }

      titleFocus.requestFocus();
      await tester.pumpAndSettle();

      expect(titleFocus.hasFocus, isTrue);
      expect(
        tester.getSemantics(find.byKey(titleKey)),
        isSemantics(
          label: 'History',
          isHeader: true,
          isFocusable: true,
          isFocused: true,
        ),
      );
      expect(
        tester.getRect(find.byKey(titleKey)).center.dy,
        closeTo(historyRect(tester).center.dy, 0.5),
      );
      handle.dispose();
    });

    testWidgets('a title with no button beside it may use the whole row',
        (tester) async {
      await pumpDisplay(
        tester,
        hasButton: false,
        title: 'Calculations of this project ' * 4,
        size: const Size(320, 844),
      );
      await showStage(tester, DisplayAreaStage.fullScreen);

      final title = tester.getRect(find.byKey(titleKey));
      expect(title.left, 16);
      expect(title.right, inInclusiveRange(320 - 48, 320 - 16));
      expect(
        tester.renderObject<RenderBox>(find.byKey(titleKey)).constraints,
        const BoxConstraints(maxWidth: 320 - 32),
      );
      expect(listTop(tester), greaterThanOrEqualTo(title.bottom));
    });

    testWidgets('a long title does not reach under the button', (tester) async {
      await pumpDisplay(
        tester,
        title: 'Calculations of this project ' * 4,
        size: const Size(320, 844),
      );
      await showStage(tester, DisplayAreaStage.fullScreen);

      final title =
          tester.renderObject<RenderBox>(find.byKey(titleKey)).constraints;
      expect(16 + title.maxWidth, lessThanOrEqualTo(historyRect(tester).left));
    });

    for (final (name, title) in [('no', null), ('an empty', '')]) {
      testWidgets(
          'with $name title the button keeps its 48 dp row over the list, '
          'and there is no heading', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpDisplay(tester, title: title);
        await showStage(tester, DisplayAreaStage.fullScreen);

        expect(find.byKey(titleKey), findsNothing);
        expect(
          find.semantics.byFlag(SemanticsFlag.isHeader),
          findsNothing,
        );
        expect(historyRect(tester).top, 8);
        expect(historyRect(tester).bottom, 56);
        expect(listTop(tester), 56);
        handle.dispose();
      });

      testWidgets('with $name title and no button there is no row for them',
          (tester) async {
        await pumpDisplay(tester, title: title, hasButton: false);
        await showStage(tester, DisplayAreaStage.fullScreen);

        expect(find.byKey(titleKey), findsNothing);
        expect(listTop(tester), 0);
      });
    }

    testWidgets(
        'the title and the button stay under the status bar, and a list '
        'with neither starts behind it', (tester) async {
      tester.view.padding = FakeViewPadding(
        top: 47 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetPadding);

      for (final (title, hasButton, top) in [
        ('History', false, 47 + 56),
        (null, true, 47 + 56),
        (null, false, 0),
      ]) {
        stage = DisplayAreaStage.collapsed;
        await pumpDisplay(tester, title: title, hasButton: hasButton);
        await showStage(tester, DisplayAreaStage.fullScreen);

        expect(
          listTop(tester),
          top,
          reason: 'title $title, button $hasButton',
        );
      }
    });

    testWidgets('a title given no focus node shows and takes no focus',
        (tester) async {
      await pumpDisplay(tester, hasTitleFocus: false);
      await showStage(tester, DisplayAreaStage.fullScreen);

      expect(find.byKey(titleKey), findsOneWidget);
      final focus = Focus.of(tester.element(find.byKey(titleKey)));
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Tab key does not stop on the title', (tester) async {
      await pumpDisplay(tester);
      await showStage(tester, DisplayAreaStage.fullScreen);

      expect(titleFocus.skipTraversal, isTrue);
      expect(titleFocus.canRequestFocus, isTrue);
    });

    testWidgets('a long list scrolls under the title and not over it',
        (tester) async {
      shownSessions = [
        for (var i = 0; i < 12; i++)
          CoreHistorySessionData(
            id: '$i',
            dateLabel: 'Day $i',
            value: '$i',
            chipsList: tapeOf(3),
          ),
      ];
      await pumpDisplay(tester);
      await showStage(tester, DisplayAreaStage.fullScreen);

      expect(listTop(tester), 56);
      expect(historyRect(tester).bottom, 56);
    });

    testWidgets('an empty history shows the empty state at full screen only',
        (tester) async {
      shownSessions = const [];
      await pumpDisplay(tester);
      expect(find.byKey(emptyKey), findsNothing);

      await tester.tap(find.byKey(historyKey));
      await tester.pumpAndSettle();

      expect(find.byKey(emptyKey), findsOneWidget);
      expect(find.byKey(titleKey), findsOneWidget);
      expect(tester.takeException(), isNull);

      update(() => shownSessions = sessions);
      await tester.pumpAndSettle();
      expect(find.byKey(emptyKey), findsNothing);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('an empty state taller than its room scrolls', (tester) async {
      shownSessions = const [];
      stage = DisplayAreaStage.fullScreen;
      emptyState = const Column(
        children: [SizedBox(key: emptyKey, height: 600, width: 100)],
      );
      await pumpDisplay(tester, size: const Size(320, 400));

      expect(tester.takeException(), isNull);
      expect(find.byKey(emptyKey), findsOneWidget);
    });

    testWidgets(
        'when the last session goes at full screen the list stays open on '
        'the empty state', (tester) async {
      await pumpDisplay(tester);
      await showStage(tester, DisplayAreaStage.fullScreen);

      update(() => shownSessions = const []);
      await tester.pumpAndSettle();

      expect(stage, DisplayAreaStage.fullScreen);
      expect(find.byKey(emptyKey), findsOneWidget);
    });

    testWidgets(
        'when the last session goes at full screen with no empty state to '
        'show, the display closes', (tester) async {
      await pumpDisplay(tester, hasEmptyState: false);
      await showStage(tester, DisplayAreaStage.fullScreen);

      update(() => shownSessions = const []);
      await tester.pumpAndSettle();

      expect(stage, DisplayAreaStage.collapsed);
    });
  });

  group('CoreDisplayArea screen-reader actions', () {
    void perform(WidgetTester tester, String label) =>
        tester.semantics.customAction(
          find.semantics.byLabel('9').first,
          CustomSemanticsAction(label: label),
        );

    for (final (tape, action, expected, message) in [
      (
        1,
        'Show whole tape',
        DisplayAreaStage.collapsed,
        'Whole tape',
      ),
      (
        6,
        'Show whole tape',
        DisplayAreaStage.expandedCurrent,
        'Whole tape',
      ),
      (
        1,
        'Show earlier session',
        DisplayAreaStage.expandedPrevious,
        'Earlier session',
      ),
      (
        6,
        'Show earlier session',
        DisplayAreaStage.expandedPrevious,
        'Earlier session',
      ),
      (1, 'Open history', DisplayAreaStage.fullScreen, 'History'),
      (6, 'Open history', DisplayAreaStage.fullScreen, 'History'),
    ]) {
      testWidgets(
          '"$action" with $tape chips goes to ${expected.name} from every '
          'stage, says "$message" politely, and stays on the value',
          (tester) async {
        final handle = tester.ensureSemantics();
        chips = tape;
        await pumpDisplay(tester);
        final node = tester.getSemantics(find.byKey(valueKey)).id;

        for (final from in DisplayAreaStage.values) {
          await showStage(tester, from);
          tester.takeAnnouncements();

          perform(tester, action);
          await tester.pumpAndSettle();

          expect(stage, expected, reason: 'from ${from.name}');
          final spoken = tester.takeAnnouncements().single;
          expect(spoken.message, message);
          expect(spoken.assertiveness, Assertiveness.polite);
          expect(tester.getSemantics(find.byKey(valueKey)).id, node,
              reason: 'the node the reader is on is still there');
          expect(buttonFocus.hasFocus || titleFocus.hasFocus, isFalse);
        }
        handle.dispose();
      });
    }

    testWidgets('the value offers the three actions, and the swipe still works',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpDisplay(tester);

      expect(
        actionLabels(tester),
        ['Show whole tape', 'Show earlier session', 'Open history'],
      );
      await tester.fling(find.byKey(valueKey), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(stage, DisplayAreaStage.expandedPrevious);
      handle.dispose();
    });

    testWidgets('an app that gives no words gets no actions', (tester) async {
      final handle = tester.ensureSemantics();
      actions = null;
      await pumpDisplay(tester);
      expect(actionLabels(tester), isEmpty);
      handle.dispose();
    });

    testWidgets(
        'an action with no name is left out, an empty message is not '
        'read', (tester) async {
      final handle = tester.ensureSemantics();
      actions = const CoreDisplayStageActions(
        showWholeTapeLabel: '',
        showEarlierSessionLabel: '',
        openHistoryLabel: 'Open history',
        wholeTapeAnnouncement: '',
        earlierSessionAnnouncement: '',
        historyAnnouncement: '',
        displayLabel: 'Display',
      );
      await pumpDisplay(tester);
      expect(actionLabels(tester), ['Open history']);

      perform(tester, 'Open history');
      await tester.pumpAndSettle();
      expect(stage, DisplayAreaStage.fullScreen);
      expect(tester.takeAnnouncements(), isEmpty);

      stage = DisplayAreaStage.collapsed;
      actions = const CoreDisplayStageActions(
        showWholeTapeLabel: 'Show whole tape',
        showEarlierSessionLabel: 'Show earlier session',
        openHistoryLabel: '',
        wholeTapeAnnouncement: 'Whole tape',
        earlierSessionAnnouncement: 'Earlier session',
        historyAnnouncement: 'History',
        displayLabel: 'Display',
      );
      await pumpDisplay(tester);
      expect(
        actionLabels(tester),
        ['Show whole tape', 'Show earlier session'],
      );
      handle.dispose();
    });

    testWidgets('with no session there is no earlier one to show',
        (tester) async {
      final handle = tester.ensureSemantics();
      shownSessions = const [];
      await pumpDisplay(tester);
      expect(actionLabels(tester), ['Show whole tape', 'Open history']);

      await pumpDisplay(tester, hasEmptyState: false);
      expect(actionLabels(tester), ['Show whole tape']);
      handle.dispose();
    });
  });

  group('CoreDisplayArea screen-reader actions with no value', () {
    const allActions = [
      'Show whole tape',
      'Show earlier session',
      'Open history',
    ];

    Iterable<SemanticsNode> stopsWithActions() => find.semantics
        .byPredicate((node) =>
            switch (node.getSemanticsData().customSemanticsActionIds) {
              final ids? => ids.isNotEmpty,
              null => false,
            })
        .evaluate();

    List<String?> actionsOf(SemanticsNode node) => [
          if (node.getSemanticsData().customSemanticsActionIds case final ids?)
            for (final id in ids)
              if (CustomSemanticsAction.getAction(id) case final action?)
                action.label,
        ];

    setUp(() => value = null);

    for (final (action, expected, message) in [
      ('Show whole tape', DisplayAreaStage.collapsed, 'Whole tape'),
      (
        'Show earlier session',
        DisplayAreaStage.expandedPrevious,
        'Earlier session',
      ),
      ('Open history', DisplayAreaStage.fullScreen, 'History'),
    ]) {
      testWidgets(
          '"$action" over an empty tape goes to ${expected.name} from every '
          'stage, says "$message" politely, and stays on the display',
          (tester) async {
        final handle = tester.ensureSemantics();
        await pumpDisplay(tester);
        final node = stopsWithActions().single.id;

        for (final from in DisplayAreaStage.values) {
          await showStage(tester, from);
          tester.takeAnnouncements();

          tester.semantics.customAction(
            find.semantics.byLabel(testHistoryPlaceholder),
            CustomSemanticsAction(label: action),
          );
          await tester.pumpAndSettle();

          expect(stage, expected, reason: 'from ${from.name}');
          final spoken = tester.takeAnnouncements().single;
          expect(spoken.message, message);
          expect(spoken.assertiveness, Assertiveness.polite);
          expect(stopsWithActions().single.id, node,
              reason: 'the node the reader is on is still there');
        }
        handle.dispose();
      });
    }

    testWidgets(
        'one stop has the actions and reads the hint once at every stage, '
        'and the title, the buttons and the sessions stay stops of their own',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpDisplay(tester);

      for (final next in DisplayAreaStage.values) {
        await showStage(tester, next);

        final stop = stopsWithActions().single;
        expect(stop.label, testHistoryPlaceholder, reason: next.name);
        expect(actionsOf(stop), allActions, reason: next.name);
        expect(
          find.semantics.byLabel(RegExp(testHistoryPlaceholder)),
          findsOne,
          reason: next.name,
        );
        expect(
          find.semantics.byPredicate((node) {
            final data = node.getSemanticsData();
            return data.label == 'History' &&
                data.flagsCollection.isButton &&
                data.hasAction(SemanticsAction.tap);
          }),
          findsOne,
        );
        expect(
          find.semantics.byLabel(testCloseSemanticLabel),
          next == DisplayAreaStage.collapsed ||
                  next == DisplayAreaStage.expandedCurrent
              ? findsOne
              : findsNothing,
        );
        expect(
          find.semantics.byLabel(RegExp('^$testRestoreSemanticsLabel')),
          switch (next) {
            DisplayAreaStage.expandedPrevious => findsOne,
            DisplayAreaStage.fullScreen => findsExactly(2),
            _ => findsNothing,
          },
        );
      }
      expect(
        tester.getSemantics(find.byKey(titleKey)),
        isSemantics(label: 'History', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets(
        'the actions move to the value once there is one, or an error title in '
        'its place, and back to the display when it goes', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpDisplay(tester);

      for (final (words, show) in [
        ('5', () => value = '5'),
        ('Error', () => hasError = true),
      ]) {
        update(show);
        await tester.pumpAndSettle();
        final onValue = stopsWithActions().single;
        expect(onValue.label, words);
        expect(actionsOf(onValue), allActions);
        expect(find.semantics.byLabel(testHistoryPlaceholder), findsOne,
            reason: 'the hint is read as drawn');

        update(() {
          value = '';
          hasError = false;
        });
        await tester.pumpAndSettle();
        final onDisplay = stopsWithActions().single;
        expect(onDisplay.label, testHistoryPlaceholder);
        expect(actionsOf(onDisplay), allActions);
      }
      handle.dispose();
    });

    testWidgets(
        'a dependent key alone and an error with no title leave the actions '
        'on the display, as there is no value to read', (tester) async {
      final handle = tester.ensureSemantics();
      dependentKeys = const [
        CoreDependentKeyData(
          kind: CoreDependentKeyKind.editable,
          label: 'Rate',
          value: r'$12.3/ft²',
        ),
      ];
      await pumpDisplay(tester);
      expect(stopsWithActions().single.label, testHistoryPlaceholder);
      expect(actionsOf(stopsWithActions().single), allActions);
      expect(find.semantics.byLabel(RegExp('Rate')), findsOne);

      update(() {
        dependentKeys = const [];
        hasError = true;
        errorTitle = '';
      });
      await tester.pumpAndSettle();
      expect(stopsWithActions().single.label, testHistoryPlaceholder);
      expect(actionsOf(stopsWithActions().single), allActions);
      handle.dispose();
    });

    testWidgets('a key that waits for its number is read by its name, once',
        (tester) async {
      final handle = tester.ensureSemantics();
      chips = 1;
      label = 'Length';
      await pumpDisplay(tester);

      expect(stopsWithActions().single.label, 'Length');
      expect(find.semantics.byLabel('Length'), findsOne);
      handle.dispose();
    });

    for (final noLabel in [null, '']) {
      testWidgets(
          'with chips but no value and ${noLabel == null ? 'no' : 'an empty'} '
          'label, as after an open bracket, the display is read by its own '
          'name at every stage, and the hint only over an empty tape',
          (tester) async {
        final handle = tester.ensureSemantics();
        chips = 2;
        value = null;
        label = noLabel;
        await pumpDisplay(tester);

        for (final next in DisplayAreaStage.values) {
          await showStage(tester, next);
          final stop = stopsWithActions().single;
          expect(stop.label, 'Display', reason: next.name);
          expect(actionsOf(stop), allActions, reason: next.name);
          expect(
            find.semantics.byLabel(RegExp(testHistoryPlaceholder)),
            findsNothing,
            reason: next.name,
          );
        }

        update(() => chips = 0);
        await tester.pumpAndSettle();
        expect(stopsWithActions().single.label, testHistoryPlaceholder);
        handle.dispose();
      });
    }

    test('an empty name of the display is refused', () {
      expect(
        () => CoreDisplayStageActions(
          showWholeTapeLabel: 'Show whole tape',
          showEarlierSessionLabel: 'Show earlier session',
          openHistoryLabel: 'Open history',
          wholeTapeAnnouncement: 'Whole tape',
          earlierSessionAnnouncement: 'Earlier session',
          historyAnnouncement: 'History',
          displayLabel: [''].single,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('what stands under the display is not read with its stop',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(
        theme: CoreTheme.light(),
        home: Scaffold(
          body: Semantics(
            container: true,
            child: Stack(children: [display(), const Text('Keypad')]),
          ),
        ),
      ));

      for (final next in DisplayAreaStage.values) {
        await showStage(tester, next);
        final stop = stopsWithActions().single;
        expect(stop.label, testHistoryPlaceholder, reason: next.name);
        expect(stop.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      }
      handle.dispose();
    });

    testWidgets('an error at full screen is not read with the stop',
        (tester) async {
      final handle = tester.ensureSemantics();
      hasError = true;
      errorTitle = '';
      stage = DisplayAreaStage.fullScreen;
      await pumpDisplay(tester);

      expect(stopsWithActions().single.label, testHistoryPlaceholder);
      expect(find.semantics.byLabel('Division by zero'), findsOne);
      handle.dispose();
    });

    testWidgets('with no words the empty display is read as it was',
        (tester) async {
      final handle = tester.ensureSemantics();
      actions = null;
      label = 'Length';
      await pumpDisplay(tester);

      expect(stopsWithActions(), isEmpty);
      expect(find.semantics.byLabel(RegExp(testHistoryPlaceholder)), findsOne);
      expect(find.semantics.byLabel(RegExp('Length')), findsOne);
      handle.dispose();
    });

    testWidgets('over no session only the whole tape and the list are offered',
        (tester) async {
      final handle = tester.ensureSemantics();
      shownSessions = const [];
      await pumpDisplay(tester);
      expect(
        actionsOf(stopsWithActions().single),
        ['Show whole tape', 'Open history'],
      );
      await showStage(tester, DisplayAreaStage.fullScreen);
      expect(
        actionsOf(stopsWithActions().single),
        ['Show whole tape', 'Open history'],
      );
      expect(find.semantics.byLabel('No calculations yet'), findsOne);
      handle.dispose();
    });
  });

  group('CoreDisplayArea top row accessibility', () {
    for (final next in DisplayAreaStage.values) {
      for (final (name, shown) in [('a value', '9'), ('no value', null)]) {
        testWidgets(
            'meets the guidelines at ${next.name} with $name in both themes',
            (tester) async {
          await setupA11yTest(tester);
          stage = next;
          value = shown;
          await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
            tester,
            (theme) => Align(
              key: ValueKey(theme.brightness),
              alignment: Alignment.topCenter,
              child: display(hasPill: false),
            ),
            find.byKey(historyKey),
            // The close icon of these two stages is a 40 dp target; the
            // button's own 48 dp is measured in the tests above.
            checkTapTargetSize: next == DisplayAreaStage.expandedPrevious ||
                next == DisplayAreaStage.fullScreen,
          );
        });
      }
    }
  });
}
