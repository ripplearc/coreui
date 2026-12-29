import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import 'display_area_test_helpers.dart';

void main() {
  const historyList = Key('display_area_previous_section');
  const viewKey = Key('view_button');

  const session = CoreHistorySessionData(
    dateLabel: 'Today',
    value: '60ft²',
    chipsList: [
      CoreCalculatorChip(value: '12ft', type: CoreCalculatorChipType.editable),
    ],
  );
  const olderSession = CoreHistorySessionData(
    dateLabel: 'Yesterday',
    value: '7ft',
    chipsList: [
      CoreCalculatorChip(value: '7ft', type: CoreCalculatorChipType.editable),
    ],
  );

  List<CoreCalculatorChip> tapeOf(int chips) => [
        for (var i = 1; i <= chips; i++)
          CoreCalculatorChip(
              value: '$i', type: CoreCalculatorChipType.editable),
      ];

  Widget area({
    DisplayAreaStage? stage,
    int chips = 1,
    List<CoreHistorySessionData> sessions = const [olderSession, session],
    ValueChanged<DisplayAreaStage>? onStageChanged,
    VoidCallback? onClose,
  }) {
    return MaterialApp(
      theme: CoreTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            value: '9',
            chipsList: tapeOf(chips),
            previousSessions: sessions,
            stage: stage,
            onStageChanged: onStageChanged,
            onClose: onClose,
          ),
        ),
      ),
    );
  }

  Future<void> swipe(WidgetTester tester, {required bool down}) async {
    await tester.fling(
      find.byKey(const Key('display_area_value')),
      Offset(0, down ? 200 : -200),
      1000,
    );
    await tester.pumpAndSettle();
  }

  double heightOf(WidgetTester tester) =>
      tester.getSize(find.byType(CoreDisplayArea)).height;

  Finder sessionDate(String date) => find.descendant(
        of: find.byKey(historyList),
        matching: find.text(date),
      );

  group('CoreDisplayArea stage input', () {
    testWidgets('shows the stage it is given from the first build',
        (tester) async {
      await tester.pumpWidget(area(stage: DisplayAreaStage.fullScreen));
      await tester.pumpAndSettle();

      expect(sessionDate('Yesterday'), findsOneWidget);
      expect(sessionDate('Today'), findsOneWidget);
      expect(heightOf(tester), 600);
    });

    testWidgets(
        'a new stage animates over the time a swipe takes and is not '
        'reported back', (tester) async {
      final reported = <DisplayAreaStage>[];
      await tester.pumpWidget(area(
        stage: DisplayAreaStage.collapsed,
        onStageChanged: reported.add,
      ));
      final collapsedHeight = heightOf(tester);

      await tester.pumpWidget(area(
        stage: DisplayAreaStage.fullScreen,
        onStageChanged: reported.add,
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(heightOf(tester), greaterThan(collapsedHeight));
      expect(heightOf(tester), lessThan(600));

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump();
      expect(heightOf(tester), 600);
      expect(find.byKey(historyList), findsOneWidget);

      await tester.pumpWidget(area(
        stage: DisplayAreaStage.collapsed,
        onStageChanged: reported.add,
      ));
      await tester.pumpAndSettle();
      expect(heightOf(tester), collapsedHeight);
      expect(find.byKey(historyList), findsNothing);
      expect(reported, isEmpty);
    });

    for (final (stage, sessions, showsList) in [
      (DisplayAreaStage.collapsed, 0, false),
      (DisplayAreaStage.expandedCurrent, 0, false),
      (DisplayAreaStage.expandedPrevious, 1, true),
      (DisplayAreaStage.fullScreen, 2, true),
    ]) {
      testWidgets('${stage.name} can be set straight from any other stage',
          (tester) async {
        for (final from in DisplayAreaStage.values) {
          await tester.pumpWidget(area(stage: from, chips: 6));
          await tester.pumpAndSettle();
          await tester.pumpWidget(area(stage: stage, chips: 6));
          await tester.pumpAndSettle();

          expect(
            find.byKey(historyList),
            showsList ? findsOneWidget : findsNothing,
            reason: 'from ${from.name}',
          );
          expect(sessionDate('Today'),
              sessions >= 1 ? findsOneWidget : findsNothing);
          expect(sessionDate('Yesterday'),
              sessions == 2 ? findsOneWidget : findsNothing);
        }
      });
    }

    testWidgets(
        'a swipe only asks: the area stays where it is until the consumer '
        'passes the stage back', (tester) async {
      final reported = <DisplayAreaStage>[];
      await tester.pumpWidget(area(
        stage: DisplayAreaStage.collapsed,
        onStageChanged: reported.add,
      ));

      await swipe(tester, down: true);
      expect(reported, [DisplayAreaStage.expandedPrevious]);
      expect(find.byKey(historyList), findsNothing);

      await swipe(tester, down: true);
      expect(
        reported,
        [DisplayAreaStage.expandedPrevious, DisplayAreaStage.expandedPrevious],
      );
    });

    testWidgets(
        'with the stage passed back, three swipes down and three up walk a '
        'long tape through every stage', (tester) async {
      var stage = DisplayAreaStage.collapsed;
      await tester.pumpWidget(StatefulBuilder(
        builder: (context, setState) => area(
          stage: stage,
          chips: 6,
          onStageChanged: (next) => setState(() => stage = next),
        ),
      ));

      for (final expected in [
        DisplayAreaStage.expandedCurrent,
        DisplayAreaStage.expandedPrevious,
        DisplayAreaStage.fullScreen,
        DisplayAreaStage.fullScreen,
      ]) {
        await swipe(tester, down: true);
        expect(stage, expected);
      }
      for (final expected in [
        DisplayAreaStage.expandedPrevious,
        DisplayAreaStage.expandedCurrent,
        DisplayAreaStage.collapsed,
        DisplayAreaStage.collapsed,
      ]) {
        await swipe(tester, down: false);
        expect(stage, expected);
      }
    });

    testWidgets('a control outside the area opens the history full screen',
        (tester) async {
      var stage = DisplayAreaStage.collapsed;
      await tester.pumpWidget(StatefulBuilder(
        builder: (context, setState) => Column(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(
              child: area(
                stage: stage,
                onStageChanged: (next) => setState(() => stage = next),
              ),
            ),
            GestureDetector(
              key: viewKey,
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => stage = DisplayAreaStage.fullScreen),
              child: const SizedBox(width: 100, height: 48),
            ),
          ],
        ),
      ));

      await tester.tap(find.byKey(viewKey));
      await tester.pumpAndSettle();
      expect(sessionDate('Yesterday'), findsOneWidget);

      await swipe(tester, down: false);
      expect(stage, DisplayAreaStage.expandedPrevious);
    });

    testWidgets('the close icon asks for the collapsed stage, then closes',
        (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(area(
        stage: DisplayAreaStage.expandedCurrent,
        chips: 6,
        onStageChanged: (stage) => calls.add(stage.name),
        onClose: () => calls.add('close'),
      ));

      await tester.tap(find.bySemanticsLabel(testCloseSemanticLabel));

      expect(calls, ['collapsed', 'close']);
    });

    testWidgets(
        'gives haptic feedback for a swipe and none for a stage it is '
        'given', (tester) async {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await tester.pumpWidget(area(stage: DisplayAreaStage.collapsed));
      await tester.pumpWidget(area(stage: DisplayAreaStage.fullScreen));
      await tester.pumpAndSettle();
      expect(haptics, isEmpty);

      await swipe(tester, down: false);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    for (final (chips, under) in [
      (1, DisplayAreaStage.collapsed),
      (5, DisplayAreaStage.collapsed),
      (6, DisplayAreaStage.expandedCurrent),
    ]) {
      testWidgets(
          'full screen over an empty history is shown when asked for, and '
          'with $chips chips a swipe up skips the peek to ${under.name}',
          (tester) async {
        var stage = DisplayAreaStage.fullScreen;
        await tester.pumpWidget(StatefulBuilder(
          builder: (context, setState) => area(
            stage: stage,
            chips: chips,
            sessions: const [],
            onStageChanged: (next) => setState(() => stage = next),
          ),
        ));
        await tester.pumpAndSettle();
        expect(heightOf(tester), 600);
        expect(tester.takeException(), isNull);

        await swipe(tester, down: false);
        expect(stage, under);
      });

      for (final opened in [
        DisplayAreaStage.expandedPrevious,
        DisplayAreaStage.fullScreen,
      ]) {
        testWidgets(
            'when the last session goes at ${opened.name} with $chips chips, '
            'the area asks for ${under.name}', (tester) async {
          var stage = opened;
          var sessions = const [session];
          late StateSetter update;
          await tester.pumpWidget(StatefulBuilder(builder: (context, setState) {
            update = setState;
            return area(
              stage: stage,
              chips: chips,
              sessions: sessions,
              onStageChanged: (next) => setState(() => stage = next),
            );
          }));
          await tester.pumpAndSettle();

          update(() => sessions = const []);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(stage, under);
        });
      }
    }

    testWidgets(
        'when the last session goes in the build that also sets a stage, the '
        'consumer\'s stage stands', (tester) async {
      final reported = <DisplayAreaStage>[];
      await tester.pumpWidget(area(
        stage: DisplayAreaStage.expandedPrevious,
        sessions: const [session],
        onStageChanged: reported.add,
      ));
      await tester.pumpWidget(area(
        stage: DisplayAreaStage.fullScreen,
        sessions: const [],
        onStageChanged: reported.add,
      ));
      await tester.pumpAndSettle();

      expect(reported, isEmpty);
      expect(heightOf(tester), 600);
    });

    for (final (name, areaStays) in [
      ('a session is back', true),
      ('the area is gone', false),
    ]) {
      testWidgets(
          'when the last session goes and $name before the frame ends, '
          'nothing is reported', (tester) async {
        final reported = <DisplayAreaStage>[];
        Widget opened({List<CoreHistorySessionData> sessions = const []}) =>
            area(
              stage: DisplayAreaStage.expandedPrevious,
              sessions: sessions,
              onStageChanged: reported.add,
            );
        final withASession = opened(sessions: const [session]);
        var shown = withASession;
        late StateSetter show;
        await tester.pumpWidget(
          StatefulBuilder(builder: (context, setState) {
            show = setState;
            return shown;
          }),
        );
        final root = tester.binding.rootElement as Element;
        final buildOwner = tester.binding.buildOwner as BuildOwner;

        show(() => shown = opened());
        buildOwner.buildScope(root);
        show(() => shown = areaStays ? withASession : const SizedBox.shrink());
        await tester.pumpAndSettle();

        expect(reported, isEmpty);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a swipe over an empty history still asks for nothing',
        (tester) async {
      final reported = <DisplayAreaStage>[];
      await tester.pumpWidget(area(
        stage: DisplayAreaStage.collapsed,
        sessions: const [],
        onStageChanged: reported.add,
      ));

      await swipe(tester, down: true);

      expect(reported, isEmpty);
    });

    testWidgets(
        'dropping the input leaves the area on that stage, its own '
        'again', (tester) async {
      await tester.pumpWidget(area(stage: DisplayAreaStage.fullScreen));
      await tester.pumpAndSettle();
      await tester.pumpWidget(area());
      await tester.pumpAndSettle();
      expect(sessionDate('Yesterday'), findsOneWidget);

      await swipe(tester, down: false);
      expect(sessionDate('Yesterday'), findsNothing);
      expect(sessionDate('Today'), findsOneWidget);
    });

    testWidgets(
        'dropping the input after it moved the area leaves the area on the '
        'last stage it was given', (tester) async {
      await tester.pumpWidget(area(stage: DisplayAreaStage.collapsed));
      await tester.pumpWidget(area(stage: DisplayAreaStage.fullScreen));
      await tester.pumpAndSettle();
      await tester.pumpWidget(area());
      await tester.pumpAndSettle();

      expect(sessionDate('Yesterday'), findsOneWidget);
      expect(heightOf(tester), 600);
    });

    testWidgets(
        'dropping the input after a swipe the consumer did not accept leaves '
        'the area on the last stage it was given', (tester) async {
      await tester.pumpWidget(area(stage: DisplayAreaStage.collapsed));
      await swipe(tester, down: true);
      await tester.pumpWidget(area());
      await tester.pumpAndSettle();

      expect(find.byKey(historyList), findsNothing);
    });

    testWidgets(
        'dropping the input in the build that takes the last session closes '
        'the history and reports the collapsed stage', (tester) async {
      final reported = <DisplayAreaStage>[];
      await tester.pumpWidget(area(
        stage: DisplayAreaStage.fullScreen,
        sessions: const [session],
        onStageChanged: reported.add,
      ));
      await tester.pumpAndSettle();
      expect(heightOf(tester), 600);

      await tester.pumpWidget(area(
        sessions: const [],
        onStageChanged: reported.add,
      ));
      await tester.pumpAndSettle();

      expect(reported, [DisplayAreaStage.collapsed]);
      expect(find.byKey(historyList), findsNothing);
      expect(heightOf(tester), lessThan(600));
    });

    testWidgets(
        'without the input, a consumer that rebuilds when the last session '
        'goes at the peek hears of the collapsed stage after the frame',
        (tester) async {
      var stage = DisplayAreaStage.collapsed;
      var sessions = const [session];
      late StateSetter update;
      await tester.pumpWidget(StatefulBuilder(builder: (context, setState) {
        update = setState;
        return area(
          sessions: sessions,
          onStageChanged: (next) => setState(() => stage = next),
        );
      }));
      await swipe(tester, down: true);
      expect(stage, DisplayAreaStage.expandedPrevious);

      update(() => sessions = const []);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(stage, DisplayAreaStage.collapsed);
    });

    testWidgets('without the input the area moves itself, as before',
        (tester) async {
      final reported = <DisplayAreaStage>[];
      await tester.pumpWidget(area(onStageChanged: reported.add));

      await swipe(tester, down: true);

      expect(reported, [DisplayAreaStage.expandedPrevious]);
      expect(sessionDate('Today'), findsOneWidget);
    });
  });
}
