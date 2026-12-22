import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

void main() {
  const defaultKey = Key('default_button');
  const pressedKey = Key('pressed_button');
  const disabledKey = Key('disabled_button');

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  Widget button(Key key, {VoidCallback? onTap}) => CoreStandardIconButton(
        key: key,
        icon: CoreIcons.history,
        onTap: onTap,
        semanticLabel: 'History',
      );

  // Left to right: Focus, Default, Press, Disable.
  Future<void> pumpStates(WidgetTester tester, ThemeData theme) async {
    tester.view.physicalSize = const Size(560, 160);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: Scaffold(
          backgroundColor: theme.coreColors.backgroundBlueLight,
          body: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              button(const Key('focused_button'), onTap: () {}),
              button(defaultKey, onTap: () {}),
              button(pressedKey, onTap: () {}),
              button(disabledKey),
            ],
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    final press = await tester.startGesture(
      tester.getCenter(find.byKey(pressedKey)),
      kind: PointerDeviceKind.mouse,
    );
    addTearDown(press.cancel);
    await tester.pump(kPressTimeout);
    expect(find.byKey(CoreStandardIconButton.focusRingKey), findsOneWidget);
  }

  testWidgets('CoreStandardIconButton Visual Regression - Light',
      (WidgetTester tester) async {
    await pumpStates(tester, CoreTheme.light());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/core_standard_icon_button_light.png'),
    );
  });

  testWidgets('CoreStandardIconButton Visual Regression - Dark',
      (WidgetTester tester) async {
    await pumpStates(tester, CoreTheme.dark());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/core_standard_icon_button_dark.png'),
    );
  });
}
