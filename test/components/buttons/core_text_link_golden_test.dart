import 'package:flutter/gestures.dart';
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

const _pressedKey = Key('pressed_link');

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  // One row per state, laid out like the Verify screen's Rate row: the price
  // at the start and the link at the end of a 48 dp row. The link shares the
  // row, so at large text it wraps instead of pushing the price out.
  Widget rateRow(ThemeData theme, String state, Widget link) {
    final typography = theme.coreTypography;
    final colors = theme.coreColors;
    return Row(
      children: [
        Expanded(
          child: Text(
            state,
            style: typography.bodyLargeRegular.copyWith(
              color: colors.textHeadline,
            ),
          ),
        ),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: link,
          ),
        ),
      ],
    );
  }

  Future<void> pumpStates(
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
            body: Padding(
              padding: const EdgeInsets.all(CoreSpacing.space5),
              child: Column(
                spacing: CoreSpacing.space4,
                children: [
                  rateRow(
                    theme,
                    'Focused',
                    CoreTextLink(label: 'Save as my default', onPressed: () {}),
                  ),
                  rateRow(
                    theme,
                    'Pressed',
                    CoreTextLink(
                      key: _pressedKey,
                      label: 'Save as my default',
                      onPressed: () {},
                    ),
                  ),
                  rateRow(
                    theme,
                    'Rest',
                    CoreTextLink(label: 'Save as my default', onPressed: () {}),
                  ),
                  rateRow(
                    theme,
                    'Disabled',
                    const CoreTextLink(
                      label: 'Save as my default',
                      onPressed: null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }

  for (final (name, theme) in [
    ('light', CoreTheme.light()),
    ('dark', CoreTheme.dark()),
  ]) {
    testWidgets('CoreTextLink states - $name', (tester) async {
      await pumpStates(tester, theme, size: const Size(412, 300));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_pressedKey)),
      );
      await tester.pump(kPressTimeout);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_text_link_states_$name.png'),
      );
      await gesture.up();
    });

    testWidgets('CoreTextLink at 200 % text on 320 dp - $name', (tester) async {
      await pumpStates(
        tester,
        theme,
        size: const Size(320, 760),
        textScale: 2,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_pressedKey)),
      );
      await tester.pump(kPressTimeout);

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_text_link_text_scale_2_$name.png'),
      );
      await gesture.up();
    });
  }
}
