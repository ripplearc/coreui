import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

const _sceneKey = Key('scene');
const _screenWidth = 412.0;

ThemeData _theme({required bool dark}) =>
    (dark ? CoreTheme.dark() : CoreTheme.light()).copyWith(
      textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
    );

Widget _markupSheetChips() {
  Widget cell(Widget chip) => SizedBox(
        width:
            (_screenWidth - 2 * CoreSpacing.space4 - 2 * CoreSpacing.space2) /
                3,
        child: chip,
      );
  Widget chip(String label, {String? detail, bool selected = false}) => cell(
        CoreChoiceChip(
          key: ValueKey(label),
          label: label,
          detail: detail,
          selected: selected,
          onTap: () {},
        ),
      );
  Widget row(double runSpacing, List<Widget> chips) => Wrap(
        spacing: CoreSpacing.space2,
        runSpacing: runSpacing,
        children: chips,
      );

  return Padding(
    padding: const EdgeInsets.all(CoreSpacing.space4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CoreSpacing.space4,
      children: [
        row(CoreSpacing.space1, [
          chip('0%', selected: true),
          chip('10%'),
          chip('15%'),
          chip('20%'),
          chip(r'$ amount'),
          chip('Other %'),
        ]),
        row(CoreSpacing.space2, [
          chip('Materials', detail: '20%', selected: true),
          chip('Labor', detail: r'$200', selected: true),
          chip('Equipment', detail: '10%'),
        ]),
        row(CoreSpacing.space1, [
          cell(
            const CoreChoiceChip(label: '18%', selected: true, onTap: null),
          ),
          cell(
            const CoreChoiceChip(label: '20%', selected: false, onTap: null),
          ),
        ]),
      ],
    ),
  );
}

Future<void> _pumpScene(
  WidgetTester tester, {
  required bool dark,
  required double height,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(_screenWidth, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _theme(dark: dark),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: RepaintBoundary(
          key: _sceneKey,
          child: ColoredBox(
            color: (dark
                    ? AppColorsExtension.createDark()
                    : AppColorsExtension.create())
                .pageBackground,
            child: SingleChildScrollView(child: _markupSheetChips()),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  group('CoreChoiceChip Screenshot Tests', () {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('draws the Markup sheet chips ($theme)', (tester) async {
        await _pumpScene(tester, dark: dark, height: 320);

        await expectLater(
          find.byKey(_sceneKey),
          matchesGoldenFile('goldens/core_choice_chip_grid_$theme.png'),
        );
      });

      testWidgets('draws the pressed chip ($theme)', (tester) async {
        await _pumpScene(tester, dark: dark, height: 320);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(const ValueKey('10%'))),
        );
        await tester.pump(const Duration(milliseconds: 200));

        await expectLater(
          find.byKey(_sceneKey),
          matchesGoldenFile('goldens/core_choice_chip_pressed_$theme.png'),
        );
        await gesture.up();
      });

      testWidgets('draws the focus ring on a selected chip ($theme)', (
        tester,
      ) async {
        await _pumpScene(tester, dark: dark, height: 320);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        await expectLater(
          find.byKey(_sceneKey),
          matchesGoldenFile('goldens/core_choice_chip_focused_$theme.png'),
        );
      });
    }

    testWidgets('draws the chips at 200% text', (tester) async {
      await _pumpScene(tester, dark: false, height: 560, textScale: 2);

      await expectLater(
        find.byKey(_sceneKey),
        matchesGoldenFile('goldens/core_choice_chip_text_200.png'),
      );
    });
  });
}
