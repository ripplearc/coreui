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

  // The sample rows of CUJ 4 "4 · Look up a rate": the price per ft² under
  // each price, the second row picked.
  Future<void> pumpSampleRows(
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
            body: SingleChildScrollView(
              // The look-up list is 12 dp in; each row adds its own 8 dp.
              padding: const EdgeInsets.symmetric(
                horizontal: CoreSpacing.space3,
              ),
              child: Column(
                children: [
                  CoreListRow.selectable(
                    title: 'Premium Plus interior',
                    subtitle: 'Behr · flat · covers ~250 ft²/gal',
                    value: r'$38.00',
                    unit: '/gal',
                    valueSubtitle: r'$0.15/ft²',
                    selected: false,
                    onTap: () {},
                  ),
                  CoreListRow.selectable(
                    title: 'ProClassic interior',
                    subtitle: 'Sherwin-Williams · covers ~400 ft²/gal',
                    value: r'$52.00',
                    unit: '/gal',
                    valueSubtitle: r'$0.13/ft²',
                    selected: true,
                    onTap: () {},
                  ),
                  CoreListRow.selectable(
                    title: 'Signature interior',
                    subtitle: 'Valspar · self-priming · covers ~430 ft²/gal',
                    value: r'$45.00',
                    unit: '/gal',
                    valueSubtitle: r'$0.10/ft²',
                    selected: false,
                    onTap: () {},
                  ),
                  CoreListRow.selectable(
                    title: 'Contractor Grade interior',
                    subtitle: 'covers ~195 ft²/gal',
                    value: r'$28.00',
                    unit: '/gal',
                    valueSubtitle: r'$0.14/ft²',
                    selected: false,
                    onTap: () {},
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
    testWidgets('CoreListRow value second line - $name', (tester) async {
      await pumpSampleRows(tester, theme, size: const Size(412, 300));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_list_row_value_subtitle_$name.png'),
      );
    });

    testWidgets(
        'CoreListRow value second line at 200 % text on 320 dp - '
        '$name', (tester) async {
      await pumpSampleRows(
        tester,
        theme,
        size: const Size(320, 1400),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/core_list_row_value_subtitle_text_scale_2_$name.png',
        ),
      );
    });
  }
}
