import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

Future<void> setTestViewport(WidgetTester tester) async {
  addTearDown(() => tester.view.resetPhysicalSize());
  tester.view.physicalSize = const ui.Size(1100, 1600);
}

void main() {
  // CoreTheme asks for the package's Roboto; without it the test draws
  // square glyphs, and the day and header widths would not be a phone's.
  setUpAll(() async {
    await (FontLoader('packages/ripplearc_coreui/Roboto')
          ..addFont(rootBundle.load('test/assets/fonts/Roboto-Regular.ttf'))
          ..addFont(rootBundle.load('test/assets/fonts/Roboto-Medium.ttf')))
        .load();
  });

  group('CoreDatePicker – accessibility', () {
    testWidgets('meets basic accessibility guidelines',
        (WidgetTester tester) async {
      await setTestViewport(tester);

      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreDatePicker(
          selectedDate: DateTime(2025, 8, 17),
          today: DateTime(2025, 8, 5),
          onDateChanged: (_) {},
          onCancel: () {},
          onConfirm: () {},
        ),
        find.byType(CoreDatePicker),
      );
    });

    // A day's tap area is its grid slot. In the dialog that slot is a seventh
    // of the screen width less 72 dp: 48.6 dp on a 412 dp screen. On 360 and
    // 375 dp screens seven 48 dp days do not fit (41 and 43 dp).
    for (final theme in kA11yTestThemes) {
      testWidgets(
          'in the dialog on a 412 dp screen every control meets the '
          'guidelines, ${theme.brightness.name} theme',
          (WidgetTester tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const ui.Size(824, 1334);
        addTearDown(tester.view.reset);
        // An empty page, so no text under the dialog's barrier is checked.
        await tester.pumpWidget(
          MaterialApp(theme: theme, home: const Scaffold()),
        );
        unawaited(CoreDatePicker.show(
          context: tester.element(find.byType(Scaffold)),
          initialDate: DateTime(2025, 8, 17),
        ));
        await tester.pumpAndSettle();

        await expectMeetsTapTargetAndLabelGuidelines(
          tester,
          find.byType(CoreDatePicker),
        );
      });
    }

    testWidgets(
        'at text size 2.0 in the dialog on a 360 dp screen every day number '
        'fits its circle, the header keeps the full size, and OK can be reached',
        (WidgetTester tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const ui.Size(720, 1334);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(),
        ),
      );
      unawaited(CoreDatePicker.show(
        context: tester.element(find.byType(Scaffold)),
        initialDate: DateTime(2025, 8, 17),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (var day = 1; day <= 31; day++) {
        final number = tester.renderObject<RenderParagraph>(find.descendant(
          of: find.byKey(CoreDatePicker.dayInkLayerKey(day)),
          matching: find.text('$day'),
        ));
        expect(number.textScaler, const TextScaler.linear(1.3), reason: '$day');
        expect(
          number.getMaxIntrinsicHeight(double.infinity),
          lessThanOrEqualTo(number.size.height),
          reason: 'day $day is not cut in height',
        );
        expect(
          number.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(number.size.width),
          reason: 'day $day is not cut in width',
        );
      }
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Select date'))
            .textScaler,
        const TextScaler.linear(2),
      );
      expect(
        tester.getRect(find.bySemanticsLabel('Next month')).right,
        tester.getRect(find.byType(CoreDatePicker)).right - CoreSpacing.space3,
        reason: 'a short month name leaves the arrows at the end of the row',
      );

      await tester.ensureVisible(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(CoreDatePicker), findsNothing);
    });

    testWidgets(
        'at text size 2.0 in the dialog on a 360 dp screen "September 2025" '
        'wraps and both month arrows stay in the row',
        (WidgetTester tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const ui.Size(720, 1334);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(),
        ),
      );
      unawaited(CoreDatePicker.show(
        context: tester.element(find.byType(Scaffold)),
        initialDate: DateTime(2025, 9, 17),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final month =
          tester.renderObject<RenderParagraph>(find.text('September 2025'));
      expect(
        month.size.height,
        greaterThan(month.getMaxIntrinsicHeight(double.infinity)),
        reason: 'the name takes a second line',
      );
      expect(month.didExceedMaxLines, isFalse);

      final picker = tester.getRect(find.byType(CoreDatePicker));
      final name = tester.getRect(find.text('September 2025'));
      final previous = tester.getRect(find.bySemanticsLabel('Previous month'));
      final next = tester.getRect(find.bySemanticsLabel('Next month'));
      expect(name.right, lessThanOrEqualTo(previous.left));
      expect(previous.right, lessThanOrEqualTo(next.left));
      expect(next.right, lessThanOrEqualTo(picker.right));

      await tester.tapAt(next.center);
      await tester.pumpAndSettle();
      expect(find.text('October 2025'), findsOneWidget);
    });

    testWidgets('day cells expose selected and full-date semantics',
        (WidgetTester tester) async {
      await setTestViewport(tester);
      await setupA11yTest(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDatePicker(
              selectedDate: DateTime(2025, 8, 17),
              today: DateTime(2025, 8, 5),
              onDateChanged: (_) {},
              onCancel: () {},
              onConfirm: () {},
            ),
          ),
        ),
      );

      final localizations =
          MaterialLocalizations.of(tester.element(find.byType(CoreDatePicker)));
      final selectedDayLabel =
          localizations.formatFullDate(DateTime(2025, 8, 17));

      final selectedDayFinder = find.bySemanticsLabel(selectedDayLabel);
      expect(selectedDayFinder, findsOneWidget);

      final selectedSemantics = tester.getSemantics(selectedDayFinder);
      expect(selectedSemantics.flagsCollection.isButton, isTrue);
      expect(selectedSemantics.flagsCollection.isSelected, ui.Tristate.isTrue);
      expect(
        selectedSemantics.getSemanticsData().hasAction(ui.SemanticsAction.tap),
        isTrue,
        reason: 'a screen reader can pick the day',
      );
    });

    testWidgets('month navigation controls expose accessible labels',
        (WidgetTester tester) async {
      await setTestViewport(tester);
      await setupA11yTest(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDatePicker(
              selectedDate: DateTime(2025, 8, 17),
              today: DateTime(2025, 8, 5),
              onDateChanged: (_) {},
              onCancel: () {},
              onConfirm: () {},
              previousMonthSemanticLabel: 'Go to previous month',
              nextMonthSemanticLabel: 'Go to next month',
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Go to previous month'), findsOneWidget);
      expect(find.bySemanticsLabel('Go to next month'), findsOneWidget);
    });

    testWidgets('disabled month navigation arrow exposes disabled semantics',
        (WidgetTester tester) async {
      await setTestViewport(tester);
      await setupA11yTest(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDatePicker(
              selectedDate: DateTime(2025, 8, 17),
              today: DateTime(2025, 8, 5),
              firstDate: DateTime(2025, 8, 1),
              onDateChanged: (_) {},
              onCancel: () {},
              onConfirm: () {},
            ),
          ),
        ),
      );

      final previousMonthFinder = find.bySemanticsLabel('Previous month');
      expect(previousMonthFinder, findsOneWidget);

      final semantics = tester.getSemantics(previousMonthFinder);
      expect(semantics.flagsCollection.isButton, isTrue);
      expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
    });

    testWidgets(
        'a screen reader tap on an enabled month arrow moves the month, and a '
        'disabled arrow has no tap action', (WidgetTester tester) async {
      await setTestViewport(tester);
      await setupA11yTest(tester);
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDatePicker(
              selectedDate: DateTime(2025, 8, 17),
              today: DateTime(2025, 8, 5),
              firstDate: DateTime(2025, 7, 1),
              lastDate: DateTime(2025, 9, 30),
              onDateChanged: (_) {},
              onCancel: () {},
              onConfirm: () {},
            ),
          ),
        ),
      );

      bool hasTapAction(String label) => tester
          .getSemantics(find.bySemanticsLabel(label))
          .getSemanticsData()
          .hasAction(ui.SemanticsAction.tap);

      expect(find.textContaining('August'), findsOneWidget);
      expect(hasTapAction('Previous month'), isTrue);
      expect(hasTapAction('Next month'), isTrue);

      // The last month: Next is disabled and has nothing to activate.
      tester.semantics.tap(find.semantics.byLabel('Next month'));
      await tester.pumpAndSettle();
      expect(find.textContaining('September'), findsOneWidget);
      expect(hasTapAction('Next month'), isFalse);
      expect(hasTapAction('Previous month'), isTrue);

      // Back twice to the first month: now Previous is the disabled one.
      tester.semantics.tap(find.semantics.byLabel('Previous month'));
      await tester.pumpAndSettle();
      tester.semantics.tap(find.semantics.byLabel('Previous month'));
      await tester.pumpAndSettle();
      expect(find.textContaining('July'), findsOneWidget);
      expect(hasTapAction('Previous month'), isFalse);
      expect(hasTapAction('Next month'), isTrue);

      handle.dispose();
    });

    testWidgets('disabled out-of-range days are excluded from focus order',
        (WidgetTester tester) async {
      await setTestViewport(tester);
      await setupA11yTest(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDatePicker(
              selectedDate: DateTime(2025, 8, 17),
              today: DateTime(2025, 8, 5),
              firstDate: DateTime(2025, 8, 10),
              onDateChanged: (_) {},
              onCancel: () {},
              onConfirm: () {},
            ),
          ),
        ),
      );

      final localizations =
          MaterialLocalizations.of(tester.element(find.byType(CoreDatePicker)));
      final disabledDayLabel =
          localizations.formatFullDate(DateTime(2025, 8, 5));

      final disabledDayFinder = find.bySemanticsLabel(disabledDayLabel);
      expect(disabledDayFinder, findsOneWidget);

      final disabledSemantics = tester.getSemantics(disabledDayFinder);
      expect(disabledSemantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(
        disabledSemantics.getSemanticsData().hasAction(ui.SemanticsAction.tap),
        isFalse,
        reason: 'a screen reader cannot pick a day outside the range',
      );
    });
  });
}
