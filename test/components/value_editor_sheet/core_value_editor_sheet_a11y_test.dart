import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

Future<void> setTestViewport(WidgetTester tester) async {
  addTearDown(() => tester.view.resetPhysicalSize());
  tester.view.physicalSize = const ui.Size(1100, 1600);
}

const _checkTapTargetSizeInKeyboardTestOnly = false;

void main() {
  group('CoreValueEditorSheet a11y', () {
    testWidgets('meets basic accessibility guidelines',
        (WidgetTester tester) async {
      await setTestViewport(tester);

      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: CoreValueEditorSheet(
              titles: ['Title 1', 'Title 2'],
              addSizeTitle: 'Add size',
              editSizeTitle: 'Edit size',
              resultLabel: 'Add',
              unitOptions: ['m', 'cm', 'mm'],
              unitGroupLabel: 'Unit',
            ),
          ),
        ),
        find.byType(CoreValueEditorSheet),
        checkTapTargetSize: _checkTapTargetSizeInKeyboardTestOnly,
      );
    });

    testWidgets('single-value mode meets basic accessibility guidelines',
        (WidgetTester tester) async {
      await setTestViewport(tester);

      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => MaterialApp(
          theme: theme,
          home: Scaffold(
            body: CoreValueEditorSheet.singleValue(
              title: 'Rate',
              label: 'Rate',
              resultLabel: 'Update',
              initialValue: '12.3',
            ),
          ),
        ),
        find.byType(CoreValueEditorSheet),
        checkTapTargetSize: _checkTapTargetSizeInKeyboardTestOnly,
      );
    });

    testWidgets(
        'a sheet with a name field meets basic accessibility guidelines',
        (WidgetTester tester) async {
      await setTestViewport(tester);

      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: CoreValueEditorSheet(
              titles: ['Density'],
              addSizeTitle: 'Add material',
              editSizeTitle: 'Edit material',
              resultLabel: 'Add',
              nameLabel: 'Name',
              initialName: 'topsoil',
            ),
          ),
        ),
        find.byType(CoreValueEditorSheet),
        checkTapTargetSize: _checkTapTargetSizeInKeyboardTestOnly,
      );
    });

    testWidgets(
        'the name field is read as its label and comes before the number '
        'field', (tester) async {
      await setTestViewport(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreValueEditorSheet(
              titles: ['Density'],
              addSizeTitle: 'Add material',
              editSizeTitle: 'Edit material',
              resultLabel: 'Add',
              nameLabel: 'Name',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final labels = find.semantics
          .byPredicate(
            (node) => const {'Name*', 'Density*'}
                .contains(node.getSemanticsData().label),
            describeMatch: (plurality) => 'the two field labels',
          )
          .evaluate()
          .map((node) => node.getSemanticsData().label)
          .toList();
      expect(labels, ['Name*', 'Density*']);
      handle.dispose();
    });

    testWidgets('a refused name meets the guidelines in both themes',
        (tester) async {
      await setTestViewport(tester);
      await setupA11yTest(tester);

      for (final theme in kA11yTestThemes) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(theme),
            theme: theme,
            home: Scaffold(
              body: CoreValueEditorSheet(
                titles: const ['Density'],
                addSizeTitle: 'Add material',
                editSizeTitle: 'Edit material',
                resultLabel: 'Add',
                nameLabel: 'Name',
                nameValidator: (name) =>
                    name.trim().isEmpty ? 'Type a name.' : null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();

        expect(find.text('Type a name.'), findsOneWidget);
        await expectMeetsTapTargetAndLabelGuidelines(
          tester,
          find.byKey(CoreValueEditorSheet.nameFieldKey),
          checkTapTargetSize: _checkTapTargetSizeInKeyboardTestOnly,
        );
      }
    });

    testWidgets(
        'a refused commit meets the guidelines and is announced as a live '
        'region that reads the title and the message', (tester) async {
      await setTestViewport(tester);
      await setupA11yTest(tester);

      for (final theme in kA11yTestThemes) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(theme),
            theme: theme,
            home: Scaffold(
              body: CoreValueEditorSheet(
                titles: const ['Length', 'Width'],
                addSizeTitle: 'Add size',
                editSizeTitle: 'Edit size',
                resultLabel: 'Add',
                unitOptions: const ['m', 'cm', 'mm'],
                unitGroupLabel: 'Unit',
                initialData: const CoreSizeCardData(
                  id: '1',
                  values: ['48in', '96in'],
                ),
                onSubmit: (_) async => CoreValueEditorError(
                  title: 'Size not added',
                  message: 'This size was not added. Try again.',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(CoreValueEditorSheet.submitErrorKey), findsNothing);
        await tester.tap(find.text('Add'));
        await tester.pumpAndSettle();

        await expectMeetsTapTargetAndLabelGuidelines(
          tester,
          find.byKey(CoreValueEditorSheet.submitErrorKey),
          checkTapTargetSize: _checkTapTargetSizeInKeyboardTestOnly,
        );

        final error = find.semantics
            .byLabel('Size not added\nThis size was not added. Try again.')
            .evaluate()
            .single
            .getSemanticsData();
        expect(error.flagsCollection.isLiveRegion, isTrue);
      }
    });

    testWidgets(
      'a refused commit the app shows itself leaves a sheet that meets the '
      'guidelines in both themes and has no live region',
      (tester) async {
        await setTestViewport(tester);
        await setupA11yTest(tester);

        for (final theme in kA11yTestThemes) {
          var asked = 0;
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey(theme),
              theme: theme,
              home: Scaffold(
                body: CoreValueEditorSheet(
                  titles: const ['Length', 'Width'],
                  addSizeTitle: 'Add size',
                  editSizeTitle: 'Edit size',
                  resultLabel: 'Add',
                  unitOptions: const ['m', 'cm', 'mm'],
                  unitGroupLabel: 'Unit',
                  initialData: const CoreSizeCardData(
                    id: '1',
                    values: ['48in', '96in'],
                  ),
                  onSubmit: (_) async {
                    asked++;
                    return CoreValueEditorError(
                      title: 'Size not added',
                      message: 'This size was not added. Try again.',
                      showInline: false,
                    );
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Add'));
          await tester.pumpAndSettle();
          expect(asked, 1);

          await expectMeetsTapTargetAndLabelGuidelines(
            tester,
            find.byType(CoreValueEditorSheet),
            checkTapTargetSize: _checkTapTargetSizeInKeyboardTestOnly,
          );
          expect(
            find.semantics
                .byPredicate(
                  (node) =>
                      node.getSemanticsData().flagsCollection.isLiveRegion,
                  describeMatch: (plurality) => 'a live region',
                )
                .evaluate(),
            isEmpty,
          );
        }
      },
    );
  });
}
