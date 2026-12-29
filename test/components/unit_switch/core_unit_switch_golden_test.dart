import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import 'unit_switch_test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  Widget state(
    String title, {
    required List<CoreUnitOption> units,
    required int? selectedIndex,
    Key? key,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: CoreSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            CoreUnitSwitch(
              key: key,
              units: units,
              selectedIndex: selectedIndex,
              onChanged: (_) {},
              semanticsLabel: testUnitGroupLabel,
            ),
          ],
        ),
      );

  Future<void> expectStates(
    WidgetTester tester,
    ThemeData theme,
    String golden,
  ) async {
    const pressedKey = Key('pressed');
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = const Size(780, 1120);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: ThemeData(brightness: theme.brightness)
              .textTheme
              .apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: theme.coreColors.backgroundBlueLight,
          body: Padding(
            padding: const EdgeInsets.all(CoreSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                state('Keyboard focus on the checked unit',
                    units: testVolumeUnits, selectedIndex: 0),
                state('Second unit checked',
                    units: testVolumeUnits, selectedIndex: 1),
                state('Pressed',
                    key: pressedKey, units: testVolumeUnits, selectedIndex: 1),
                state('None checked',
                    units: testVolumeUnits, selectedIndex: null),
                state('Too wide', units: testAreaUnits, selectedIndex: 0),
                state('Too wide, last unit checked',
                    units: testAreaUnits, selectedIndex: 3),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    final press = await tester.press(
      find.descendant(of: find.byKey(pressedKey), matching: unitAt(0)),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(kPressTimeout);
    await tester.pump();

    await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
    await press.up();
    await tester.pump();
    debugDisableShadows = true;
  }

  testWidgets('CoreUnitSwitch states - Light', (tester) async {
    await expectStates(
        tester, CoreTheme.light(), 'goldens/core_unit_switch_light.png');
  });

  testWidgets('CoreUnitSwitch states - Dark', (tester) async {
    await expectStates(
        tester, CoreTheme.dark(), 'goldens/core_unit_switch_dark.png');
  });
}
