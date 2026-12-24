import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

ThemeData _withRoboto(ThemeData base) {
  return base.copyWith(
    textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
  );
}

/// CoreProgressBar (CA-1482) in both themes: running a quarter into a
/// sweep, standing still with less motion, right to left, and in its real
/// place, under a sheet search box above the rows kept from the last search.
void main() {
  // A quarter into the 1.5 s sweep, where the running bar's segment has
  // come partly in over the start.
  const quarterSweep = Duration(milliseconds: 375);

  setUpAll(() async {
    await loadFonts();
  });

  Future<void> pumpBars(WidgetTester tester, ThemeData theme) async {
    // 824x680 @ 2.0 => a 412 dp wide phone, tall enough for every bar.
    tester.view.physicalSize = const Size(824, 680);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    final typography = theme.coreTypography;

    Widget titled(String title, Widget bar) => Padding(
          padding: const EdgeInsets.only(bottom: CoreSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: typography.bodySmallRegular),
              const SizedBox(height: CoreSpacing.space2),
              bar,
            ],
          ),
        );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _withRoboto(theme),
        home: Scaffold(
          backgroundColor: theme.coreColors.pageBackground,
          body: Padding(
            padding: const EdgeInsets.all(CoreSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                titled(
                  'Running',
                  const CoreProgressBar(semanticLabel: 'Searching'),
                ),
                titled(
                  'Less motion',
                  Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(disableAnimations: true),
                      child: const CoreProgressBar(semanticLabel: 'Searching'),
                    ),
                  ),
                ),
                titled(
                  'Right to left',
                  const Directionality(
                    textDirection: TextDirection.rtl,
                    child: CoreProgressBar(semanticLabel: 'Searching'),
                  ),
                ),
                CoreSearchBox(
                  type: CoreSearchBoxType.sheet,
                  controller: TextEditingController(text: 'concrete'),
                ),
                const SizedBox(height: CoreSpacing.space2),
                const CoreProgressBar(semanticLabel: 'Searching'),
                const CoreListRow(
                  title: 'Concrete 25 MPa',
                  value: r'$145.00',
                  unit: 'm³',
                ),
                const CoreListRow(
                  title: 'Concrete 32 MPa',
                  value: r'$162.00',
                  unit: 'm³',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(quarterSweep);
  }

  testWidgets('CoreProgressBar running, still, RTL and over kept rows - Light',
      (tester) async {
    await pumpBars(tester, CoreTheme.light());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/core_progress_bar_light.png'),
    );
  });

  testWidgets('CoreProgressBar running, still, RTL and over kept rows - Dark',
      (tester) async {
    await pumpBars(tester, CoreTheme.dark());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/core_progress_bar_dark.png'),
    );
  });
}
