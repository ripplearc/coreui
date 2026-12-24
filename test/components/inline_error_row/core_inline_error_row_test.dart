import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/pixel_reader.dart';
import '../../utils/test_harness.dart';

void _doNothing() {}

void main() {
  const messageText = 'Could not load your rates';
  const actionText = 'Try again';

  Text messageWidget(WidgetTester tester) =>
      tester.widget<Text>(find.text(messageText));

  testWidgets('shows the message in bodySmallRegular and the error colour',
      (tester) async {
    final theme = CoreTheme.light();
    await tester.pumpWidget(
      buildTestApp(const CoreInlineErrorRow(message: messageText),
          theme: theme),
    );

    final style = messageWidget(tester).style!;
    expect(style.color, theme.coreColors.textError);
    expect(style.fontSize, theme.coreTypography.bodySmallRegular.fontSize);
    expect(style.fontWeight, theme.coreTypography.bodySmallRegular.fontWeight);
  });

  testWidgets('draws the error icon at 16 dp in the iconRed colour',
      (tester) async {
    final theme = CoreTheme.dark();
    await tester.pumpWidget(
      buildTestApp(const CoreInlineErrorRow(message: messageText),
          theme: theme),
    );

    final icon = tester.widget<CoreIconWidget>(find.byType(CoreIconWidget));
    expect(icon.icon, CoreIcons.error);
    expect(icon.size, CoreIconSize.size16);
    expect(icon.color, theme.coreColors.iconRed);
  });

  testWidgets('puts 8 dp between the icon and the message', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const CoreInlineErrorRow(message: messageText),
        theme: CoreTheme.light(),
      ),
    );

    final iconRight = tester.getTopRight(find.byType(CoreIconWidget)).dx;
    final textLeft = tester.getTopLeft(find.text(messageText)).dx;
    expect(textLeft - iconRight, CoreSpacing.space2);
  });

  testWidgets('shows no action when none is given', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const CoreInlineErrorRow(message: messageText),
        theme: CoreTheme.light(),
      ),
    );

    expect(find.text(actionText), findsNothing);
  });

  testWidgets('shows the action in bodyLargeSemiBold and textLink',
      (tester) async {
    final theme = CoreTheme.light();
    await tester.pumpWidget(
      buildTestApp(
        CoreInlineErrorRow(
          message: messageText,
          actionLabel: actionText,
          onAction: () {},
        ),
        theme: theme,
      ),
    );

    final style = tester.widget<Text>(find.text(actionText)).style!;
    expect(style.color, theme.coreColors.textLink);
    expect(style.fontWeight, theme.coreTypography.bodyLargeSemiBold.fontWeight);
    expect(style.fontSize, theme.coreTypography.bodyLargeSemiBold.fontSize);
  });

  testWidgets('calls onAction once per tap on the action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      buildTestApp(
        CoreInlineErrorRow(
          message: messageText,
          actionLabel: actionText,
          onAction: () => taps++,
        ),
        theme: CoreTheme.light(),
      ),
    );

    await tester.tap(find.text(actionText));
    expect(taps, 1);
    await tester.tap(find.text(actionText));
    expect(taps, 2);
  });

  testWidgets('actionKey finds the action and a tap on it calls onAction',
      (tester) async {
    const actionKey = Key('retry');
    var taps = 0;
    await tester.pumpWidget(
      buildTestApp(
        CoreInlineErrorRow(
          message: messageText,
          actionLabel: actionText,
          onAction: () => taps++,
          actionKey: actionKey,
        ),
        theme: CoreTheme.light(),
      ),
    );

    await tester.tap(find.byKey(actionKey));
    expect(taps, 1);
  });

  testWidgets('a tap on the message does not call onAction', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      buildTestApp(
        CoreInlineErrorRow(
          message: messageText,
          actionLabel: actionText,
          onAction: () => taps++,
        ),
        theme: CoreTheme.light(),
      ),
    );

    await tester.tap(find.text(messageText));
    expect(taps, 0);
  });

  testWidgets('the action tap zone is at least 48 x 48 dp', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        CoreInlineErrorRow(
          message: messageText,
          actionLabel: actionText,
          onAction: () {},
          actionKey: const Key('retry'),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final zone = tester.getSize(find.byKey(const Key('retry')));
    expect(zone.width, greaterThanOrEqualTo(CoreSpacing.space12));
    expect(zone.height, greaterThanOrEqualTo(CoreSpacing.space12));
  });

  testWidgets('a short action label still gets a 48 dp wide zone',
      (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        CoreInlineErrorRow(
          message: messageText,
          actionLabel: 'OK',
          onAction: () {},
          actionKey: const Key('retry'),
        ),
        theme: CoreTheme.light(),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('retry'))).width,
      CoreSpacing.space12,
    );
  });

  testWidgets('a tap inside the zone beside a short label calls onAction',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      buildTestApp(
        CoreInlineErrorRow(
          message: messageText,
          actionLabel: 'OK',
          onAction: () => taps++,
          actionKey: const Key('retry'),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final zone = tester.getRect(find.byKey(const Key('retry')));
    await tester.tapAt(zone.topLeft + const Offset(2, 2));
    expect(taps, 1);
  });

  testWidgets('keeps its own height under a parent with loose height',
      (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const Align(
          alignment: Alignment.topLeft,
          child: CoreInlineErrorRow(message: messageText),
        ),
        theme: CoreTheme.light(),
      ),
    );
    final withoutAction = tester.getSize(find.byType(CoreInlineErrorRow));

    await tester.pumpWidget(
      buildTestApp(
        Align(
          alignment: Alignment.topLeft,
          child: CoreInlineErrorRow(
            message: messageText,
            actionLabel: actionText,
            onAction: () {},
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );
    final withAction = tester.getSize(find.byType(CoreInlineErrorRow));

    expect(withoutAction.height, lessThan(CoreSpacing.space12));
    expect(withAction.height, CoreSpacing.space12);
  });

  testWidgets(
      'puts the icon on the start side and the action at the end in '
      'right-to-left', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 320,
            child: CoreInlineErrorRow(
              message: messageText,
              actionLabel: actionText,
              onAction: () {},
            ),
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final icon = tester.getCenter(find.byType(CoreIconWidget)).dx;
    final message = tester.getCenter(find.text(messageText)).dx;
    final action = tester.getCenter(find.text(actionText)).dx;
    expect(icon, greaterThan(message));
    expect(message, greaterThan(action));
  });

  testWidgets(
      'keeps half the row less the gap for the message at twice the text '
      'size on a narrow row', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: buildTestApp(
          SizedBox(
            width: 320,
            child: CoreInlineErrorRow(
              message: 'Could not open your saved prices.',
              actionLabel: actionText,
              onAction: () {},
              actionKey: const Key('retry'),
            ),
          ),
          theme: CoreTheme.light(),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.text('Could not open your saved prices.')).width,
      greaterThanOrEqualTo(
        320 / 2 - CoreSpacing.space3 - CoreSpacing.space2 - CoreIconSize.size16,
      ),
    );
  });

  testWidgets(
      'a tap on the last 2 dp of the zone at the row end calls onAction',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 320,
          child: CoreInlineErrorRow(
            message: messageText,
            actionLabel: actionText,
            onAction: () => taps++,
            actionKey: const Key('retry'),
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final row = tester.getRect(find.byType(CoreInlineErrorRow));
    final zone = tester.getRect(find.byKey(const Key('retry')));
    expect(zone.right, row.right);
    await tester.tapAt(Offset(zone.right - 2, zone.center.dy));
    expect(taps, 1);
  });

  testWidgets(
      'in right-to-left a tap on the last 2 dp of the zone at the row '
      'end calls onAction', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      buildTestApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 320,
            child: CoreInlineErrorRow(
              message: messageText,
              actionLabel: actionText,
              onAction: () => taps++,
              actionKey: const Key('retry'),
            ),
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final zone = tester.getRect(find.byKey(const Key('retry')));
    await tester.tapAt(Offset(zone.left + 2, zone.center.dy));
    expect(taps, 1);
  });

  testWidgets('the action label ends at the row edge', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 320,
          child: CoreInlineErrorRow(
            message: messageText,
            actionLabel: actionText,
            onAction: () {},
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final row = tester.getRect(find.byType(CoreInlineErrorRow));
    final label = tester.getRect(find.text(actionText));
    expect(label.right, row.right);
  });

  testWidgets('in right-to-left the action label starts at the row edge',
      (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 320,
            child: CoreInlineErrorRow(
              message: messageText,
              actionLabel: actionText,
              onAction: () {},
            ),
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final row = tester.getRect(find.byType(CoreInlineErrorRow));
    final label = tester.getRect(find.text(actionText));
    expect(label.left, row.left);
  });

  testWidgets('a long action label is capped at exactly half the row',
      (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 320,
          child: CoreInlineErrorRow(
            message: messageText,
            actionLabel: 'Try this again right now over the other connection',
            onAction: () {},
            actionKey: const Key('retry'),
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('retry'))).width, 160);
  });

  testWidgets('wraps without overflow at twice the text size', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: buildTestApp(
          SizedBox(
            width: 320,
            child: CoreInlineErrorRow(
              message: messageText,
              actionLabel: actionText,
              onAction: () {},
            ),
          ),
          theme: CoreTheme.light(),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('a one-line message has its icon centred on the line',
      (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const CoreInlineErrorRow(message: messageText),
        theme: CoreTheme.light(),
      ),
    );

    expect(
      tester.getCenter(find.byType(CoreIconWidget)).dy,
      tester.getCenter(find.text(messageText)).dy,
    );
  });

  testWidgets(
      'a long message wraps and the icon stays centred on its first line',
      (tester) async {
    const longMessage =
        'Could not load your rates because the connection dropped twice in '
        'a row, so please check it and try once more';
    await tester.pumpWidget(
      buildTestApp(
        const SizedBox(
          width: 200,
          child: CoreInlineErrorRow(message: longMessage),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final text = tester.getRect(find.text(longMessage));
    final icon = tester.getRect(find.byType(CoreIconWidget));
    expect(text.height, greaterThan(40));
    expect(icon.center.dy, text.top + 8);
  });

  for (final scale in [1.3, 2.0]) {
    testWidgets(
        'at ${scale}x text the icon stays centred on the first line of a '
        'wrapped message', (tester) async {
      const longMessage =
          'Could not load your rates because the connection dropped twice in '
          'a row, so please check it and try once more';
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: buildTestApp(
            const SizedBox(
              width: 200,
              child: CoreInlineErrorRow(message: longMessage),
            ),
            theme: CoreTheme.light(),
          ),
        ),
      );

      final text = tester.getRect(find.text(longMessage));
      final icon = tester.getRect(find.byType(CoreIconWidget));
      final style = CoreTheme.light().coreTypography.bodySmallRegular;
      final lineHeight = scale * style.fontSize! * style.height!;
      expect(text.height, greaterThan(lineHeight));
      expect(icon.center.dy, closeTo(text.top + lineHeight / 2, 0.5));
    });
  }

  testWidgets('keeps 12 dp between the message and the action', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 320,
          child: CoreInlineErrorRow(
            message: 'x' * 400,
            actionLabel: actionText,
            onAction: () {},
            actionKey: const Key('retry'),
          ),
        ),
        theme: CoreTheme.light(),
      ),
    );

    final message = tester.getRect(find.text('x' * 400));
    final zone = tester.getRect(find.byKey(const Key('retry')));
    expect(zone.left - message.right, CoreSpacing.space3);
  });

  test('rejects an action label without a callback', () {
    expect(
      () => CoreInlineErrorRow(message: messageText, actionLabel: actionText),
      throwsAssertionError,
    );
  });

  test('rejects a callback without an action label', () {
    expect(
      () => CoreInlineErrorRow(message: messageText, onAction: () {}),
      throwsAssertionError,
    );
  });

  group('title', () {
    const titleText = 'Size not added';

    testWidgets(
        'draws the title above the message in bodyMediumSemiBold and the '
        'error colour, with the icon centred on its line', (tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(
        buildTestApp(
          const CoreInlineErrorRow(title: titleText, message: messageText),
          theme: theme,
        ),
      );

      final style = tester.widget<Text>(find.text(titleText)).style!;
      expect(style.color, theme.coreColors.textError);
      expect(style.fontSize, theme.coreTypography.bodyMediumSemiBold.fontSize);
      expect(
        style.fontWeight,
        theme.coreTypography.bodyMediumSemiBold.fontWeight,
      );
      expect(
        tester.getBottomLeft(find.text(titleText)).dy,
        tester.getTopLeft(find.text(messageText)).dy,
      );
      expect(
        tester.getTopLeft(find.text(titleText)).dx,
        tester.getTopLeft(find.text(messageText)).dx,
      );
      expect(
        tester.getCenter(find.byType(CoreIconWidget)).dy,
        tester.getCenter(find.text(titleText)).dy,
      );
    });

    for (final (name, emptyTitle) in [('an empty', ''), ('a blank', ' \t ')]) {
      testWidgets('$name title shows the message alone', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreInlineErrorRow(title: emptyTitle, message: messageText),
            theme: CoreTheme.light(),
          ),
        );

        expect(find.byType(Text), findsOneWidget);
        expect(
          tester.getCenter(find.byType(CoreIconWidget)).dy,
          tester.getCenter(find.text(messageText)).dy,
        );
      });
    }

    testWidgets('announces the title and the message as one live region',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          buildTestApp(
            const CoreInlineErrorRow(title: titleText, message: messageText),
            theme: CoreTheme.light(),
          ),
        );

        final node = find.semantics
            .byLabel('$titleText\n$messageText')
            .evaluate()
            .single
            .getSemanticsData();
        expect(node.flagsCollection.isLiveRegion, isTrue);
      } finally {
        handle.dispose();
      }
    });
  });

  testWidgets('announces the message as one live region, with no other label',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        buildTestApp(
          const CoreInlineErrorRow(message: messageText),
          theme: CoreTheme.light(),
        ),
      );

      final node = tester.getSemantics(find.bySemanticsLabel(messageText));
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      expect(
        find.semantics.byPredicate(
          (n) => n.getSemanticsData().label.isNotEmpty,
          describeMatch: (plurality) => 'labelled nodes',
        ),
        findsOneWidget,
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets(
      'the action is a separate labelled button outside the live region',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        buildTestApp(
          CoreInlineErrorRow(
            message: messageText,
            actionLabel: actionText,
            onAction: () {},
          ),
          theme: CoreTheme.light(),
        ),
      );

      final action = tester.getSemantics(find.bySemanticsLabel(actionText));
      final data = action.getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isLiveRegion, isFalse);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    } finally {
      handle.dispose();
    }
  });

  group('keyboard and press', () {
    const actionKey = Key('retry');
    const boundaryKey = Key('boundary');

    Widget row(ThemeData theme, VoidCallback onAction) => buildTestApp(
          RepaintBoundary(
            key: boundaryKey,
            child: ColoredBox(
              color: theme.coreColors.pageBackground,
              child: CoreInlineErrorRow(
                message: messageText,
                actionLabel: actionText,
                onAction: onAction,
                actionKey: actionKey,
              ),
            ),
          ),
          theme: theme,
        );

    testWidgets('Tab then Enter calls onAction once', (tester) async {
      var taps = 0;
      await tester.pumpWidget(row(CoreTheme.light(), () => taps++));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('Tab then Space calls onAction once', (tester) async {
      var taps = 0;
      await tester.pumpWidget(row(CoreTheme.light(), () => taps++));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets(
        'Tab draws a 3 dp outlineFocus ring 12 dp from the label '
        'and moves nothing', (tester) async {
      final theme = CoreTheme.light();
      const ringKey = CoreTextLink.focusRingKey;
      await tester.pumpWidget(row(theme, () {}));
      final restSize = tester.getSize(find.byKey(actionKey));
      final restText = tester.getTopLeft(find.text(actionText));
      expect(find.byKey(ringKey), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final label = tester.getRect(find.text(actionText));
      final ring = tester.getRect(find.byKey(ringKey));
      expect(ring.left, label.left - CoreSpacing.space3);
      expect(ring.right, label.right + CoreSpacing.space3);
      expect(ring.top, label.top - 5);
      expect(ring.bottom, label.bottom + 5);
      final shape = tester
          .widget<DecoratedBox>(
            find.descendant(
              of: find.byKey(ringKey),
              matching: find.byType(DecoratedBox),
            ),
          )
          .decoration as ShapeDecoration;
      final border = shape.shape as RoundedRectangleBorder;
      expect(border.side.color, theme.coreColors.outlineFocus);
      expect(border.side.width, 3);
      expect(
        await pixelAt(
          tester,
          find.byKey(boundaryKey),
          Offset(ring.center.dx, ring.top + 1),
        ),
        theme.coreColors.outlineFocus.toARGB32(),
      );
      expect(tester.getSize(find.byKey(actionKey)), restSize);
      expect(tester.getTopLeft(find.text(actionText)), restText);
    });

    testWidgets('a touch tap draws no ring', (tester) async {
      await tester.pumpWidget(row(CoreTheme.light(), () {}));

      await tester.tap(find.byKey(actionKey));
      await tester.pumpAndSettle();

      expect(
        find.byKey(CoreTextLink.focusRingKey),
        findsNothing,
      );
    });

    testWidgets(
        'pressed, the label turns buttonPress with no fill and returns '
        'to textLink on release', (tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(row(theme, () {}));
      final zone = tester.getRect(find.byKey(actionKey));
      Color? labelColor() =>
          tester.widget<Text>(find.text(actionText)).style!.color;
      expect(labelColor(), theme.coreColors.textLink);

      final gesture = await tester.startGesture(zone.center);
      await tester.pump();
      expect(labelColor(), theme.coreColors.buttonPress);
      expect(
        await pixelAt(
          tester,
          find.byKey(boundaryKey),
          zone.topLeft + const Offset(10, 5),
        ),
        theme.coreColors.pageBackground.toARGB32(),
      );

      await gesture.up();
      await tester.pump();
      expect(labelColor(), theme.coreColors.textLink);
    });
  });

  group('disabled action', () {
    const actionKey = Key('retry');

    Widget row(
      ThemeData theme, {
      required bool disabled,
      VoidCallback onAction = _doNothing,
    }) =>
        buildTestApp(
          CoreInlineErrorRow(
            message: messageText,
            actionLabel: actionText,
            onAction: onAction,
            actionKey: actionKey,
            isActionDisabled: disabled,
          ),
          theme: theme,
        );

    Color? labelColor(WidgetTester tester) =>
        tester.widget<Text>(find.text(actionText)).style!.color;

    testWidgets('a tap on the disabled action does not call onAction',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        row(CoreTheme.light(), disabled: true, onAction: () => taps++),
      );

      await tester.tap(find.byKey(actionKey));
      await tester.tap(find.text(actionText));
      await tester.pump();

      expect(taps, 0);
    });

    testWidgets(
        'disabling the action while it is held does not throw and '
        'it is tappable again once enabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        row(CoreTheme.light(), disabled: false, onAction: () => taps++),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(actionKey)),
      );
      await tester.pump(kPressTimeout);

      await tester.pumpWidget(
        row(CoreTheme.light(), disabled: true, onAction: () => taps++),
      );
      await gesture.up();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(labelColor(tester), CoreTheme.light().coreColors.textDisable);

      await tester.pumpWidget(
        row(CoreTheme.light(), disabled: false, onAction: () => taps++),
      );
      await tester.tap(find.byKey(actionKey));
      await tester.pump();
      expect(taps, 1);
      expect(labelColor(tester), CoreTheme.light().coreColors.textLink);
    });

    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets(
          'the disabled label is textDisable in $name and keeps its '
          'size and weight', (tester) async {
        await tester.pumpWidget(row(theme, disabled: true));

        final style = tester.widget<Text>(find.text(actionText)).style!;
        expect(style.color, theme.coreColors.textDisable);
        expect(style.fontSize, theme.coreTypography.bodyLargeSemiBold.fontSize);
        expect(
          style.fontWeight,
          theme.coreTypography.bodyLargeSemiBold.fontWeight,
        );
      });
    }

    testWidgets(
        'disabling moves nothing: same row height, zone and label '
        'position', (tester) async {
      await tester.pumpWidget(row(CoreTheme.light(), disabled: false));
      final rowSize = tester.getSize(find.byType(CoreInlineErrorRow));
      final zone = tester.getRect(find.byKey(actionKey));
      final label = tester.getTopLeft(find.text(actionText));

      await tester.pumpWidget(row(CoreTheme.light(), disabled: true));

      expect(tester.getSize(find.byType(CoreInlineErrorRow)), rowSize);
      expect(tester.getRect(find.byKey(actionKey)), zone);
      expect(tester.getTopLeft(find.text(actionText)), label);
    });

    testWidgets(
        'the message keeps its error colour and live region while '
        'the action is disabled', (tester) async {
      final theme = CoreTheme.light();
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(row(theme, disabled: true));

        expect(messageWidget(tester).style!.color, theme.coreColors.textError);
        final node = tester.getSemantics(find.bySemanticsLabel(messageText));
        expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets(
        'a screen reader reads the disabled action as a disabled '
        'button that cannot be tapped', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(row(CoreTheme.light(), disabled: true));

        final data = tester
            .getSemantics(find.bySemanticsLabel(actionText))
            .getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isEnabled, ui.Tristate.isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('an enabled action is read as an enabled button',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(row(CoreTheme.light(), disabled: false));

        final data = tester
            .getSemantics(find.bySemanticsLabel(actionText))
            .getSemanticsData();
        expect(data.flagsCollection.isEnabled, ui.Tristate.isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('Tab skips the disabled action and Enter calls nothing',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        row(CoreTheme.light(), disabled: true, onAction: () => taps++),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      final focused = FocusManager.instance.primaryFocus!.context;
      expect(
        find.descendant(
          of: find.byKey(actionKey),
          matching: find.byElementPredicate((element) => element == focused),
        ),
        findsNothing,
      );
      expect(taps, 0);
      expect(
        find.byKey(CoreTextLink.focusRingKey),
        findsNothing,
      );
    });

    testWidgets(
        'a press on the disabled action does not turn the label '
        'buttonPress', (tester) async {
      final theme = CoreTheme.light();
      await tester.pumpWidget(row(theme, disabled: true));

      final gesture = await tester.startGesture(
        tester.getRect(find.byKey(actionKey)).center,
      );
      await tester.pump();

      expect(labelColor(tester), theme.coreColors.textDisable);
      await gesture.up();
    });

    testWidgets('an action focused when it becomes disabled loses its ring',
        (tester) async {
      await tester.pumpWidget(row(CoreTheme.light(), disabled: false));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      const ringKey = CoreTextLink.focusRingKey;
      expect(find.byKey(ringKey), findsOneWidget);

      await tester.pumpWidget(row(CoreTheme.light(), disabled: true));
      await tester.pump();

      expect(find.byKey(ringKey), findsNothing);
    });

    testWidgets('enabling the action again restores textLink and the tap',
        (tester) async {
      final theme = CoreTheme.light();
      var taps = 0;
      await tester.pumpWidget(
        row(theme, disabled: true, onAction: () => taps++),
      );

      await tester.pumpWidget(
        row(theme, disabled: false, onAction: () => taps++),
      );
      await tester.tap(find.byKey(actionKey));

      expect(labelColor(tester), theme.coreColors.textLink);
      expect(taps, 1);
    });

    test('disabling the action without an action is rejected', () {
      expect(
        () => CoreInlineErrorRow(message: messageText, isActionDisabled: true),
        throwsAssertionError,
      );
    });
  });

  group('text style', () {
    for (final (name, row) in <(String, Widget)>[
      ('a message', const CoreInlineErrorRow(message: messageText)),
      (
        'a title and a message',
        const CoreInlineErrorRow(title: 'Size not added', message: messageText),
      ),
      (
        'an action',
        const CoreInlineErrorRow(
          message: messageText,
          actionLabel: actionText,
          onAction: _doNothing,
        ),
      ),
    ]) {
      testWidgets(
          'with no Material above it, the text of the row with $name draws '
          'as it does on a Scaffold, not in the fallback style',
          (tester) async {
        final theme = CoreTheme.light();
        Map<String, TextStyle?> drawnStyles() => {
              for (final text in tester.widgetList<RichText>(
                find.descendant(
                  of: find.byType(CoreInlineErrorRow),
                  matching: find.byType(RichText),
                ),
              ))
                text.text.toPlainText(): text.text.style,
            };

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Center(child: SizedBox(width: 360, child: row)),
          ),
        );
        final withoutMaterial = drawnStyles();
        await tester.pumpWidget(
          buildTestApp(SizedBox(width: 360, child: row), theme: theme),
        );
        final onScaffold = drawnStyles();

        expect(withoutMaterial, isNotEmpty);
        expect(
          withoutMaterial.values,
          everyElement(
            isA<TextStyle>().having(
              (style) => style.decorationStyle,
              'decorationStyle',
              isNot(TextDecorationStyle.double),
            ),
          ),
        );
        expect(withoutMaterial, onScaffold);
      });
    }
  });
}
