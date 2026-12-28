import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

ThemeData _withRoboto(ThemeData base) => base.copyWith(
      textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
    );

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  for (final (name, theme) in [
    ('large_text', CoreTheme.light()),
    ('large_text_dark', CoreTheme.dark()),
  ]) {
    testWidgets(
        'CoreGeometryArea Component Visual Regression Test (text size 1.3 on '
        'a 360 dp screen: the sizes wrap beside the pencil and the trash, '
        '$name)', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() => tester.view.resetDevicePixelRatio());
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _withRoboto(theme),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            body: CoreGeometryArea(
              tables: [
                CoreSizesTableData(
                  id: 'sheets',
                  title: 'Sheet quantities for 180ft²',
                  columns: const [
                    CoreSizesColumn(title: 'Size'),
                    CoreSizesColumn(title: 'Sheets'),
                  ],
                  rows: const [
                    CoreSizeCardData(id: '1', values: ['48in x 96in', '5.63']),
                    CoreSizeCardData(id: '2', values: ['48in x 108in', '5.00']),
                    CoreSizeCardData(id: '3', values: ['48in x 120in', '4.50']),
                    CoreSizeCardData(
                      id: '4',
                      values: ['1219.23mm x 2438.44mm', '19,999,999.99'],
                    ),
                  ],
                  editRowSemanticsLabelBuilder: (row) =>
                      'Edit ${row.values.first}',
                  deleteRowSemanticsLabelBuilder: (row) =>
                      'Delete ${row.values.first}',
                  onEdit: (_, __) {},
                  onDeleted: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_geometry_area_component_$name.png'),
      );
    });
  }
}
