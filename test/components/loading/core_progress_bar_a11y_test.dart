import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/a11y_guidelines.dart';
import '../../utils/test_harness.dart';

/// CoreProgressBar (CA-1482) is read as one node with the caller's label,
/// with no action and no focus, so it adds no tap target of its own.
void main() {
  const label = 'Searching';

  /// The bar with less motion, so pumpAndSettle in the shared helper can
  /// settle: a running bar never does. It is 320 dp wide, so it stays off
  /// the screen edge: the shared tap target check skips a node that touches
  /// the edge, and would pass a 4 dp tap target on a full-width bar.
  Widget stillBar() => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: const SizedBox(
            width: 320,
            child: CoreProgressBar(semanticLabel: label),
          ),
        ),
      );

  testWidgets('reads the given label as one node, with no action and no focus',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(
      const CoreProgressBar(semanticLabel: label),
      theme: CoreTheme.light(),
    ));

    expect(
      tester.getSemantics(find.byType(CoreProgressBar)),
      matchesSemantics(label: label),
    );
    expect(find.bySemanticsLabel(label), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
      'keeps its own node inside a parent node, not merged with the text '
      'next to it', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(
      Semantics(
        container: true,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Concrete 25 MPa'),
            CoreProgressBar(semanticLabel: label),
          ],
        ),
      ),
      theme: CoreTheme.light(),
    ));

    expect(find.bySemanticsLabel(label), findsOneWidget);
    expect(find.bySemanticsLabel('Concrete 25 MPa'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('meets the shared tap target and label guidelines in both themes',
      (tester) async {
    // The shared text contrast check finds no text in the bar, so it cannot
    // fail here; core_progress_bar_contrast_test.dart measures the segment.
    await setupA11yTest(tester);
    await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
      tester,
      (theme) => stillBar(),
      find.byType(CoreProgressBar),
    );
  });
}
