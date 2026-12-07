import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

/// The loading indicator at three sizes on the page, in both themes
/// (CA-1488).
void main() {
  setUpAll(() async {
    await loadFonts();
  });

  Future<void> pumpIndicators(WidgetTester tester, ThemeData theme) async {
    await tester.binding.setSurfaceSize(const Size(400, 200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: Scaffold(
          backgroundColor: theme.coreColors.pageBackground,
          body: const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoreLoadingIndicator(size: CoreSpacing.space10),
                SizedBox(width: CoreSpacing.space8),
                CoreLoadingIndicator(),
                SizedBox(width: CoreSpacing.space8),
                CoreLoadingIndicator(size: CoreSpacing.space32),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('CoreLoadingIndicator on the page - Light', (tester) async {
    await pumpIndicators(tester, CoreTheme.light());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/core_loading_indicator_light.png'),
    );
  });

  testWidgets('CoreLoadingIndicator on the page - Dark', (tester) async {
    await pumpIndicators(tester, CoreTheme.dark());

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/core_loading_indicator_dark.png'),
    );
  });
}
