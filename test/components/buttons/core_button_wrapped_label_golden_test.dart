import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

void main() {
  setUpAll(loadFonts);

  for (final (name, theme) in [
    ('light', CoreTheme.light()),
    ('dark', CoreTheme.dark()),
  ]) {
    testWidgets('CoreButton wrapped label - $name', (tester) async {
      tester.view.physicalSize = const Size(232, 560) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      const label = 'Save this rate as my default';
      final icon = CoreIconWidget(
        icon: CoreIcons.add,
        color: theme.coreColors.buttonSurface,
      );
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme.copyWith(
            textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(CoreSpacing.space4),
              child: Column(
                spacing: CoreSpacing.space4,
                children: [
                  CoreButton(label: label, onPressed: () {}),
                  CoreButton(
                    label: label,
                    variant: CoreButtonVariant.secondary,
                    icon: icon,
                    onPressed: () {},
                  ),
                  CoreButton(
                    label: label,
                    variant: CoreButtonVariant.secondary,
                    icon: icon,
                    trailing: true,
                    onPressed: () {},
                  ),
                  CoreButton(
                    label: label,
                    size: CoreButtonSize.small,
                    onPressed: () {},
                  ),
                  CoreButton(
                    label: label,
                    centerAlign: false,
                    onPressed: () {},
                  ),
                  CoreButton(
                    label: 'Continue with Google',
                    variant: CoreButtonVariant.social,
                    icon: const CoreIconWidget(
                      icon: CoreIcons.google,
                      size: CoreIconSize.size24,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/core_button_wrapped_label_$name.png'),
      );
    });
  }
}
