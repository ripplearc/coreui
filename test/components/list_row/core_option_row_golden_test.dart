import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

ThemeData _withRoboto(ThemeData base) {
  return base.copyWith(
    textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
  );
}

void _noop() {}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  final themes = {
    'light': _withRoboto(CoreTheme.light()),
    'dark': _withRoboto(CoreTheme.dark()),
  };

  Future<void> pumpRows(
    WidgetTester tester,
    ThemeData theme,
    Size size,
    List<Widget> rows, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: Scaffold(
          backgroundColor: theme.coreColors.pageBackground,
          body: Column(mainAxisSize: MainAxisSize.min, children: rows),
        ),
      ),
    );
    await tester.pump();
  }

  for (final MapEntry(key: mode, value: theme) in themes.entries) {
    testWidgets(
        'Option row default, selected, no description, disabled - $mode',
        (tester) async {
      await pumpRows(tester, theme, const Size(412, 216), const [
        CoreOptionRow(
          label: 'gal',
          description: 'Gallon',
          selected: false,
          onSelected: _noop,
        ),
        CoreOptionRow(
          label: 'qt',
          description: 'Quart',
          selected: true,
          onSelected: _noop,
        ),
        CoreOptionRow(
          label: 'Each',
          selected: false,
          onSelected: _noop,
        ),
        CoreOptionRow(
          label: 'L',
          description: 'Litre',
          selected: false,
          enabled: false,
          onSelected: _noop,
        ),
      ]);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_option_row_$mode.png'),
      );
    });

    testWidgets('Option row pressed - $mode', (tester) async {
      await pumpRows(tester, theme, const Size(412, 54), const [
        CoreOptionRow(
          label: 'gal',
          description: 'Gallon',
          selected: false,
          onSelected: _noop,
        ),
      ]);
      final gesture =
          await tester.startGesture(tester.getCenter(find.text('gal')));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_option_row_pressed_$mode.png'),
      );
      await gesture.up();
    });

    testWidgets('Option row focused - $mode', (tester) async {
      await pumpRows(tester, theme, const Size(412, 54), const [
        CoreOptionRow(
          label: 'gal',
          description: 'Gallon',
          selected: true,
          onSelected: _noop,
        ),
      ]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_option_row_focused_$mode.png'),
      );
    });

    testWidgets('Option row long texts at 320 dp and 2.0 text - $mode',
        (tester) async {
      await pumpRows(
        tester,
        theme,
        const Size(320, 380),
        const [
          CoreOptionRow(
            label: 'yd³',
            description: 'Cubic yard',
            selected: true,
            onSelected: _noop,
          ),
          CoreOptionRow(
            label: 'Board foot',
            description: 'Lumber volume, 144 cubic inches',
            selected: false,
            onSelected: _noop,
          ),
        ],
        textScale: 2,
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_option_row_large_text_$mode.png'),
      );
    });
  }
}
