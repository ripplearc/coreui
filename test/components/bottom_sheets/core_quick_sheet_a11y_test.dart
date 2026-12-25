import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';

void main() {
  group('CoreQuickSheet accessibility', () {
    testWidgets('respects semantics of child widgets', (tester) async {
      await setupA11yTest(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    child: Semantics(
                      label: 'Custom semantic label for sheet content',
                      child: const Text('Visual Content'),
                    ),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      final semanticsHandle = tester.ensureSemantics();

      final semanticsNode = tester.getSemantics(find.text('Visual Content'));
      expect(
        semanticsNode.label,
        contains('Custom semantic label for sheet content'),
      );

      semanticsHandle.dispose();
    });

    Widget app(ThemeData theme, {required VoidCallback onAsked}) => MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => CoreQuickSheet.show<void>(
                  context: context,
                  enableDrag: false,
                  enableHandleSwipe: true,
                  topGap: 44,
                  child: PopScope(
                    canPop: false,
                    onPopInvokedWithResult: (_, __) => onAsked(),
                    child: CoreSheetHeader(
                      title: 'New material cost',
                      backSemanticLabel: 'Back',
                      onBack: () {},
                    ),
                  ),
                ),
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        );

    for (final theme in kA11yTestThemes) {
      testWidgets(
          'keeps labelled 48x48 targets with the handle swipe on - '
          '${theme.brightness.name}', (tester) async {
        await setupA11yTest(tester);
        await tester.pumpWidget(app(theme, onAsked: () {}));
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        await expectMeetsTapTargetAndLabelGuidelines(
          tester,
          find.byType(BottomSheet),
        );
      });
    }

    testWidgets('dismissing from a screen reader asks the PopScope',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await setupA11yTest(tester);
      var asked = 0;
      await tester.pumpWidget(app(CoreTheme.light(), onAsked: () => asked++));
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      final barrier = find.semantics.byAction(SemanticsAction.dismiss);
      expect(barrier, findsOne);
      tester.semantics.performAction(barrier, SemanticsAction.dismiss);
      await tester.pumpAndSettle();

      expect(asked, 1);
      expect(find.byType(BottomSheet), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Escape asks the PopScope', (tester) async {
      await setupA11yTest(tester);
      var asked = 0;
      await tester.pumpWidget(app(CoreTheme.light(), onAsked: () => asked++));
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(asked, 1);
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });
}
