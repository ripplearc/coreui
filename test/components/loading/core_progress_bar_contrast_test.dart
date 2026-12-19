import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../painted_pixels.dart';

/// The moving segment of CoreProgressBar (CA-1482) is painted in
/// buttonSurface on a lineLight track and meets 3:1 on both the track and
/// the page in both themes (WCAG 1.4.11).
void main() {
  const paintedBarKey = Key('painted_bar');

  for (final (name, theme) in [
    ('light', CoreTheme.light()),
    ('dark', CoreTheme.dark()),
  ]) {
    testWidgets(
        'in the $name theme the moving part meets 3:1 on the track and the '
        'page', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Center(
            child: SizedBox(
              width: 320,
              child: RepaintBoundary(
                key: paintedBarKey,
                child: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: true),
                    child: const CoreProgressBar(semanticLabel: 'Searching'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final colors = theme.coreColors;
      final pixels = await paintedPixels(tester, paintedBarKey);
      expect(pixels, contains(opaque(colors.buttonSurface)));
      expect(pixels, contains(opaque(colors.lineLight)));
      expect(contrast(colors.buttonSurface, colors.lineLight),
          greaterThanOrEqualTo(3));
      expect(contrast(colors.buttonSurface, colors.pageBackground),
          greaterThanOrEqualTo(3));
    });
  }
}
