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

  Future<void> pumpPriceLists(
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
            // The document card is 388 wide on a 412 phone (CUJ 7 frame D2).
            body: const Padding(
              padding: EdgeInsets.symmetric(horizontal: CoreSpacing.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // CUJ 7 D2: the detailed document.
                  CoreDocumentRow.category(
                    label: 'Materials',
                    amount: r'$1,436.62',
                  ),
                  CoreDocumentRow.line(
                    label: 'Flooring — floor area',
                    amount: r'$1,026.68',
                    detail: '410.67 ft²',
                  ),
                  CoreDocumentRow.line(
                    label: 'Interior paint · ProClassic',
                    amount: r'$171.60',
                    detail: '3 gal',
                  ),
                  CoreDocumentRow.category(
                    label: 'Labor',
                    amount: r'$1,557.00',
                  ),
                  CoreDocumentRow.line(
                    label: 'Hang & finish — labor',
                    amount: r'$832.00',
                    detail: r'16 h at $52.00/h',
                  ),
                  CoreDocumentRow.subtotal(
                    label: 'Subtotal',
                    amount: r'$3,658.62',
                  ),
                  CoreDocumentRow.markup(
                    label: 'Markup 15%',
                    amount: r'$550.96',
                  ),
                  // CUJ 7 Summary level, with a per-category markup.
                  CoreDocumentRow.summary(
                    label: 'Materials',
                    amount: r'$1,436.62',
                  ),
                  CoreDocumentRow.summary(
                    label: 'Equipment',
                    amount: r'$665.00',
                  ),
                  CoreDocumentRow.subtotal(
                    label: 'Subtotal',
                    amount: r'$3,658.62',
                  ),
                  CoreDocumentRow.markup(
                    label: 'Markup · Per category',
                    amount: r'$553.80',
                    rates: [
                      'Materials 20%',
                      r'Labor +$199.98',
                      'Equipment 10%',
                    ],
                  ),
                  // CUJ 7 Quantities level: a heading with no amount.
                  CoreDocumentRow.category(label: 'Equipment'),
                  CoreDocumentRow.line(
                    label: 'Mini excavator — 1.5 ton',
                    amount: r'$1,234,567,890.12',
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
    testWidgets('CoreDocumentRow price lists - $name', (tester) async {
      await pumpPriceLists(tester, theme, size: const Size(412, 760));

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_document_row_$name.png'),
      );
    });

    testWidgets('CoreDocumentRow price lists at 200 % text on 320 dp - $name',
        (tester) async {
      await pumpPriceLists(
        tester,
        theme,
        size: const Size(320, 2000),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_document_row_text_scale_2_$name.png'),
      );
    });
  }
}
