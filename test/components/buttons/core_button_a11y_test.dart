import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  group('CoreButton Accessibility Tests', () {
    testWidgets('disabled button exposes correct semantics', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreButton(
              label: 'Click Me',
              onPressed: null,
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreButton)),
        matchesSemantics(
          label: 'Click Me',
          isButton: true,
          isEnabled: false,
          hasEnabledState: true,
        ),
      );

      handle.dispose();
    });

    testWidgets('enabled button exposes correct semantics', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreButton(
              label: 'Submit',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreButton)),
        matchesSemantics(
          label: 'Submit',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );

      handle.dispose();
    });

    for (final size in CoreButtonSize.values) {
      testWidgets(
          '${size.name} button: a screen reader double tap presses it once',
          (tester) async {
        final handle = tester.ensureSemantics();
        try {
          var presses = 0;
          await tester.pumpWidget(
            MaterialApp(
              theme: CoreTheme.light(),
              home: Scaffold(
                body: CoreButton(
                  label: 'Save',
                  size: size,
                  onPressed: () => presses++,
                ),
              ),
            ),
          );

          final node = tester.getSemantics(find.byType(CoreButton));
          expect(
              node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
          tester.semantics.tap(find.semantics.byLabel('Save'));
          await tester.pump();

          expect(presses, 1);
        } finally {
          handle.dispose();
        }
      });
    }

    for (final (name, isDisabled, hasCallback) in [
      ('isDisabled', true, true),
      ('a null onPressed', false, false),
    ]) {
      testWidgets(
          'a button disabled by $name reads as disabled and has no tap action',
          (tester) async {
        final handle = tester.ensureSemantics();
        try {
          var presses = 0;
          await tester.pumpWidget(
            MaterialApp(
              theme: CoreTheme.light(),
              home: Scaffold(
                body: CoreButton(
                  label: 'Save',
                  isDisabled: isDisabled,
                  onPressed: hasCallback ? () => presses++ : null,
                ),
              ),
            ),
          );

          expect(
            tester.getSemantics(find.byType(CoreButton)),
            matchesSemantics(
              label: 'Save',
              isButton: true,
              isEnabled: false,
              hasEnabledState: true,
              hasTapAction: false,
            ),
          );

          await tester.tap(find.byType(CoreButton), warnIfMissed: false);
          await tester.pump();

          expect(presses, 0);
        } finally {
          handle.dispose();
        }
      });
    }

    testWidgets('semanticsLabel overrides label in the semantics tree',
        (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreButton(
              semanticsLabel: 'Add Item',
              child: Icon(Icons.add),
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreButton)),
        matchesSemantics(
          label: 'Add Item',
          isButton: true,
          isEnabled: false,
          hasEnabledState: true,
        ),
      );

      handle.dispose();
    });

    group('a custom child button with no name fails an assert', () {
      // Not const: a const call with no name would not compile, so the
      // assert could not be run.
      String? noName;

      test('when it has no label and no semanticsLabel', () {
        expect(
          () =>
              CoreButton(semanticsLabel: noName, child: const Icon(Icons.star)),
          throwsAssertionError,
        );
      });

      test('when its semanticsLabel is empty and it has no label', () {
        expect(
          () => CoreButton(semanticsLabel: '', child: const Icon(Icons.star)),
          throwsAssertionError,
        );
      });

      test('when its label is empty and it has no semanticsLabel', () {
        expect(
          () => CoreButton(label: '', child: const Icon(Icons.star)),
          throwsAssertionError,
        );
      });

      testWidgets(
          'when its label is only whitespace and it has no '
          'semanticsLabel', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreButton(
                label: '   ',
                onPressed: () {},
                child: const Icon(Icons.star),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isA<AssertionError>());
      });
    });

    for (final (name, text) in [
      ('an empty', ''),
      ('a whitespace-only', '   '),
    ]) {
      testWidgets('$name semanticsLabel fails an assert, also with a label',
          (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: CoreButton(
                label: 'Save',
                semanticsLabel: text,
                onPressed: () {},
              ),
            ),
          ),
        );

        expect(tester.takeException(), isA<AssertionError>());
      });
    }

    testWidgets('a custom child button with only a semanticsLabel reads it',
        (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreButton(
              semanticsLabel: 'Favourite',
              onPressed: () {},
              child: const Icon(Icons.star),
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreButton)),
        matchesSemantics(
          label: 'Favourite',
          isButton: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
        ),
      );

      handle.dispose();
    });

    testWidgets('semanticsHint is announced after the label', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreButton(
              label: 'Rate: \$14.5/sheet',
              semanticsHint: 'Edits the rate',
              onPressed: () {},
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(CoreButton));
      expect(semantics.label, 'Rate: \$14.5/sheet');
      expect(semantics.hint, 'Edits the rate');

      handle.dispose();
    });

    testWidgets('large button meets a11y tap-target guidelines',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: CoreButton(
            label: 'Large',
            onPressed: null,
            size: CoreButtonSize.large,
          ),
        ),
        find.byType(CoreButton),
        checkTextContrast: false,
      );
    });

    testWidgets('medium button meets a11y tap-target guidelines',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: CoreButton(
            label: 'Medium',
            onPressed: null,
            size: CoreButtonSize.medium,
          ),
        ),
        find.byType(CoreButton),
        checkTextContrast: false,
      );
    });

    testWidgets('small button meets a11y tap-target guidelines',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: CoreButton(
            label: 'Small',
            onPressed: null,
            size: CoreButtonSize.small,
          ),
        ),
        find.byType(CoreButton),
        checkTextContrast: false,
      );
    });

    testWidgets('primary enabled button meets contrast guidelines',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: CoreButton(
            label: 'Primary',
            onPressed: () {},
            variant: CoreButtonVariant.primary,
          ),
        ),
        find.byType(CoreButton),
      );
    });

    testWidgets('social button meets contrast guidelines in light and dark',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: CoreButton(
            label: 'Continue with Google',
            onPressed: () {},
            variant: CoreButtonVariant.social,
            size: CoreButtonSize.large,
          ),
        ),
        find.byType(CoreButton),
      );
    });

    testWidgets('small primary button meets contrast guidelines',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: CoreButton(
            label: 'Small',
            onPressed: () {},
            size: CoreButtonSize.small,
          ),
        ),
        find.byType(CoreButton),
      );
    });

    testWidgets('focused primary button meets a11y guidelines',
        (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: CoreButton(
            label: 'Primary',
            onPressed: () {},
            autofocus: true,
          ),
        ),
        find.byType(CoreButton),
      );
    });

    testWidgets('the focus ring keeps the 48px touch area', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Center(
              child: CoreButton(
                label: 'Primary',
                onPressed: () {},
                autofocus: true,
                fullWidth: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getSize(find.byType(CoreButton)).height,
        CoreSpacing.space12,
      );
    });
  });
}
