import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

ThemeData _withRoboto(ThemeData base) {
  return base.copyWith(
    textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
  );
}

Widget _addCostAndPreviewButtons() => Builder(
      builder: (context) => Row(
        spacing: CoreSpacing.space3,
        children: [
          Expanded(
            child: CoreButton(
              label: 'Add cost',
              variant: CoreButtonVariant.secondary,
              icon: CoreIconWidget(
                icon: CoreIcons.add,
                color: AppColorsExtension.of(context).buttonSurface,
              ),
              onPressed: () {},
            ),
          ),
          Expanded(child: CoreButton(label: 'Preview', onPressed: () {})),
        ],
      ),
    );

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  Future<void> pumpBars(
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
            backgroundColor: theme.coreColors.backgroundGrayLight,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CoreSpacing.space6,
              children: [
                // Two buttons in actions: no markup, no note.
                CoreEstimateTotalBar(
                  label: 'Total',
                  amount: r'$3,658.62',
                  actions: _addCostAndPreviewButtons(),
                ),
                // Two buttons in actions: after a markup, with the note.
                CoreEstimateTotalBar(
                  label: 'Total',
                  amount: r'$4,209.58',
                  note: r'Cost $3,658.62 · Markup $550.96',
                  actions: _addCostAndPreviewButtons(),
                ),
                // Screen 1b: an empty estimate, Preview off.
                const CoreEstimateTotalBar(
                  label: 'Total',
                  amount: r'$0.00',
                  trailing: CoreButton(
                    label: 'Preview',
                    fullWidth: false,
                    onPressed: null,
                  ),
                ),
                // Sub-flow C: the total at the end of the document.
                const CoreEstimateTotalBar.documentPreview(
                  label: 'Total',
                  amount: r'$4,209.58',
                ),
                // CUJ 7 sub-flow A, screen 2d: Preview beside the total and
                // the note.
                CoreEstimateTotalBar(
                  label: 'Total',
                  amount: r'$4,209.58',
                  note: r'Cost $3,658.62 · Markup $550.96',
                  trailing: CoreButton(
                    label: 'Preview',
                    fullWidth: false,
                    onPressed: () {},
                  ),
                ),
              ],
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
    testWidgets('CoreEstimateTotalBar - $name', (tester) async {
      await pumpBars(tester, theme, size: const Size(412, 700));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_estimate_total_bar_$name.png'),
      );
    });

    testWidgets('CoreEstimateTotalBar at 200 % text on 320 dp - $name',
        (tester) async {
      await pumpBars(
        tester,
        theme,
        size: const Size(320, 1360),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/core_estimate_total_bar_text_scale_2_$name.png',
        ),
      );
    });
  }
}
