import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

ThemeData _withRoboto(ThemeData base) {
  return base.copyWith(
    textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  Future<void> pumpNotes(
    WidgetTester tester,
    ThemeData theme, {
    required Size size,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _withRoboto(theme),
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(
            backgroundColor: theme.coreColors.pageBackground,
            // The storyboard's look-up list is 12 dp in and the note 8 dp
            // more (CUJ 4 "4 · Look up a rate", .cat-list and .cat-note).
            body: const Padding(
              padding: EdgeInsets.all(CoreSpacing.space5),
              child: Column(
                spacing: CoreSpacing.space4,
                children: [
                  CoreAlertNote(
                    message: 'Not your own rates. Anything you pick is tagged '
                        'Sample rate until you save it as your default.',
                  ),
                  CoreAlertNote(message: 'One short line.'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> pumpInfoNotes(
    WidgetTester tester,
    ThemeData theme, {
    required Size size,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _withRoboto(theme),
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(
            backgroundColor: theme.coreColors.pageBackground,
            // The Preview's footer is 16 dp in at the sides and puts the note
            // 12 dp above Continue to send (CUJ 7 Sub-flow E screen 2, frame
            // cuj8-f6b). The other three notes are the same note's other
            // markup cases.
            body: Padding(
              padding: const EdgeInsets.all(CoreSpacing.space4),
              child: Column(
                children: [
                  const CoreAlertNote(
                    message: 'Judy gets no prices or markup here. Your 15% '
                        'markup is still saved.',
                    variant: CoreAlertNoteVariant.info,
                  ),
                  const SizedBox(height: CoreSpacing.space3),
                  CoreButton(label: 'Continue to send', onPressed: () {}),
                  const SizedBox(height: CoreSpacing.space6),
                  const CoreAlertNote(
                    message: r'Judy gets no prices or markup here. Your '
                        r'$500.00 markup is still saved.',
                    variant: CoreAlertNoteVariant.info,
                  ),
                  const SizedBox(height: CoreSpacing.space2),
                  const CoreAlertNote(
                    message: 'Judy gets no prices or markup here. Your markup '
                        'for each category is still saved.',
                    variant: CoreAlertNoteVariant.info,
                  ),
                  const SizedBox(height: CoreSpacing.space2),
                  const CoreAlertNote(
                    message: 'Judy gets no prices here.',
                    variant: CoreAlertNoteVariant.info,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final (name, theme) in [
    ('light', CoreTheme.light()),
    ('dark', CoreTheme.dark()),
  ]) {
    testWidgets('CoreAlertNote info - $name', (tester) async {
      await pumpInfoNotes(tester, theme, size: const Size(412, 380));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_alert_note_info_$name.png'),
      );
    });

    testWidgets('CoreAlertNote info at 200 % text on 320 dp - $name',
        (tester) async {
      await pumpInfoNotes(
        tester,
        theme,
        size: const Size(320, 1000),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
            'goldens/core_alert_note_info_text_scale_2_$name.png'),
      );
    });

    testWidgets('CoreAlertNote - $name', (tester) async {
      await pumpNotes(tester, theme, size: const Size(412, 200));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_alert_note_$name.png'),
      );
    });

    testWidgets('CoreAlertNote at 200 % text on 320 dp - $name',
        (tester) async {
      await pumpNotes(
        tester,
        theme,
        size: const Size(320, 360),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_alert_note_text_scale_2_$name.png'),
      );
    });
  }
}
