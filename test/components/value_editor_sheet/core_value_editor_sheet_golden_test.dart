import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

Widget _host({required bool dark, required Widget child}) {
  final theme = dark ? CoreTheme.dark() : CoreTheme.light();
  final base = dark ? ThemeData.dark() : ThemeData.light();
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme.copyWith(
      textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
    ),
    home: Scaffold(body: child),
  );
}

Future<void> _expectGolden(
  WidgetTester tester,
  Widget child,
  String fileName, {
  bool dark = false,
  Future<void> Function(WidgetTester tester)? beforeShot,
}) async {
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() => tester.view.resetDevicePixelRatio());
  await tester.binding.setSurfaceSize(const Size(412, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(_host(dark: dark, child: child));
  await tester.pumpAndSettle();
  if (beforeShot != null) await beforeShot(tester);

  await expectLater(
    find.byType(CoreValueEditorSheet),
    matchesGoldenFile('goldens/$fileName'),
  );
}

Future<void> _type48By96AndTapAdd(WidgetTester tester) async {
  await tester.tap(find.text('4'));
  await tester.tap(find.text('8'));
  await tester.tap(find.byType(CoreTextField).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('9'));
  await tester.tap(find.text('6'));
  await tester.tap(find.text('Add'));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  testWidgets('CoreValueEditorSheet Component Visual Regression Test',
      (WidgetTester tester) async {
    await _expectGolden(
      tester,
      const CoreValueEditorSheet(
        titles: ['Title 1', 'Title 2', 'Title 3', 'Title 4'],
        addSizeTitle: 'Add size',
        editSizeTitle: 'Edit size',
        resultLabel: 'Update',
        unitOptions: ['m', 'cm', 'mm'],
        unitGroupLabel: 'Unit',
        initialData: CoreSizeCardData(
          id: '1',
          values: ['10', '20', '30', '40'],
        ),
        initialIndex: 0,
      ),
      'core_value_editor_sheet_component.png',
    );
  });

  testWidgets('CoreValueEditorSheet single value renders one labelled field',
      (WidgetTester tester) async {
    await _expectGolden(
      tester,
      CoreValueEditorSheet.singleValue(
        title: 'Sheet size',
        label: 'Size',
        resultLabel: 'Add',
        initialValue: '48',
        unitOptions: const ['m', 'cm', 'mm'],
        unitGroupLabel: 'Unit',
        unit: 'cm',
      ),
      'core_value_editor_sheet_single_value.png',
    );
  });

  testWidgets('CoreValueEditorSheet single value renders in dark mode',
      (WidgetTester tester) async {
    await _expectGolden(
      tester,
      CoreValueEditorSheet.singleValue(
        title: 'Sheet size',
        label: 'Size',
        resultLabel: 'Add',
        initialValue: '48',
        unitOptions: const ['m', 'cm', 'mm'],
        unitGroupLabel: 'Unit',
        unit: 'cm',
      ),
      'core_value_editor_sheet_single_value_dark.png',
      dark: true,
    );
  });

  for (final dark in [false, true]) {
    testWidgets(
        'CoreValueEditorSheet shows a refused commit above the fields'
        '${dark ? ' in dark mode' : ''}', (WidgetTester tester) async {
      await _expectGolden(
        tester,
        CoreValueEditorSheet(
          titles: const ['Length', 'Width'],
          addSizeTitle: 'Add size',
          editSizeTitle: 'Edit size',
          resultLabel: 'Add',
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
          onSubmit: (_) async => CoreValueEditorError(
            title: 'Size not added',
            message: 'This size was not added. Try again.',
          ),
        ),
        'core_value_editor_sheet_submit_error${dark ? '_dark' : ''}.png',
        dark: dark,
        beforeShot: _type48By96AndTapAdd,
      );
    });

    testWidgets(
        'CoreValueEditorSheet dims Add and holds the fields while the app '
        'answers${dark ? ' in dark mode' : ''}', (WidgetTester tester) async {
      final answer = Completer<CoreValueEditorError?>();
      await _expectGolden(
        tester,
        CoreValueEditorSheet(
          titles: const ['Length', 'Width'],
          addSizeTitle: 'Add size',
          editSizeTitle: 'Edit size',
          resultLabel: 'Add',
          unitOptions: const ['m', 'cm', 'mm'],
          unitGroupLabel: 'Unit',
          onSubmit: (_) => answer.future,
        ),
        'core_value_editor_sheet_waiting${dark ? '_dark' : ''}.png',
        dark: dark,
        beforeShot: _type48By96AndTapAdd,
      );
    });
  }

  for (final dark in [false, true]) {
    testWidgets(
        'CoreValueEditorSheet renders a name field before the number field'
        '${dark ? ' in dark mode' : ''}', (WidgetTester tester) async {
      await _expectGolden(
        tester,
        const CoreValueEditorSheet(
          titles: ['Density'],
          addSizeTitle: 'Add material',
          editSizeTitle: 'Edit material',
          resultLabel: 'Add',
          nameLabel: 'Name',
        ),
        'core_value_editor_sheet_name_field${dark ? '_dark' : ''}.png',
        dark: dark,
        beforeShot: (tester) async {
          await tester.enterText(
            find.byKey(CoreValueEditorSheet.nameFieldKey),
            'topsoil',
          );
          await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
          await tester.pumpAndSettle();
          for (final digit in ['2', '0', '0', '0']) {
            await tester.tap(find.text(digit));
          }
          await tester.pumpAndSettle();
        },
      );
    });

    testWidgets(
        'CoreValueEditorSheet shows a refused name under the name field'
        '${dark ? ' in dark mode' : ''}', (WidgetTester tester) async {
      await _expectGolden(
        tester,
        CoreValueEditorSheet(
          titles: const ['Density'],
          addSizeTitle: 'Add material',
          editSizeTitle: 'Edit material',
          resultLabel: 'Add',
          nameLabel: 'Name',
          nameValidator: (name) => name.trim().isEmpty ? 'Type a name.' : null,
        ),
        'core_value_editor_sheet_name_refused${dark ? '_dark' : ''}.png',
        dark: dark,
        beforeShot: (tester) async {
          for (final digit in ['2', '0', '0', '0']) {
            await tester.tap(find.text(digit));
          }
          await tester.tap(find.text('Add'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
          await tester.pumpAndSettle();
        },
      );
    });
  }

  for (final dark in [false, true]) {
    testWidgets(
        'CoreValueEditorSheet keeps the name field in its normal look while '
        'the app answers${dark ? ' in dark mode' : ''}',
        (WidgetTester tester) async {
      final answer = Completer<CoreValueEditorError?>();
      await _expectGolden(
        tester,
        CoreValueEditorSheet(
          titles: const ['Density'],
          addSizeTitle: 'Add material',
          editSizeTitle: 'Edit material',
          resultLabel: 'Add',
          nameLabel: 'Name',
          onSubmit: (_) => answer.future,
        ),
        'core_value_editor_sheet_name_waiting${dark ? '_dark' : ''}.png',
        dark: dark,
        beforeShot: (tester) async {
          await tester.enterText(
            find.byKey(CoreValueEditorSheet.nameFieldKey),
            'topsoil',
          );
          await tester.tap(find.widgetWithText(CoreTextField, 'Density*'));
          await tester.pumpAndSettle();
          for (final digit in ['2', '0', '0', '0']) {
            await tester.tap(find.text(digit));
          }
          await tester.tap(find.text('Add'));
          await tester.pump(const Duration(milliseconds: 100));
        },
      );
    });
  }

  // The rate sheet in the design carries no unit row at all.
  testWidgets('CoreValueEditorSheet single value renders without a unit row',
      (WidgetTester tester) async {
    await _expectGolden(
      tester,
      CoreValueEditorSheet.singleValue(
        title: 'Rate (\$ per ft²)',
        label: 'Rate',
        resultLabel: 'Update',
        initialValue: '12.3',
      ),
      'core_value_editor_sheet_no_unit_row.png',
    );
  });
}
