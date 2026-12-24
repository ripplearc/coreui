import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../painted_pixels.dart';

/// The moving segment of CoreProgressBar (CA-1482) is painted in
/// buttonSurface on a lineLight track and meets 3:1 on both the track and
/// the page in both themes (WCAG 1.4.11). The ratios are the ones
/// `core_progress_bar.md` quotes, to two decimals.
void main() {
  const paintedBarKey = Key('painted_bar');
  const twoDecimals = 0.005;

  for (final (name, theme, segmentOnTrack, segmentOnPage, trackOnPage) in [
    ('light', CoreTheme.light(), 6.37, 7.53, 1.18),
    ('dark', CoreTheme.dark(), 4.05, 6.87, 1.70),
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
      final onTrack = contrast(colors.buttonSurface, colors.lineLight);
      final onPage = contrast(colors.buttonSurface, colors.pageBackground);
      expect(onTrack, greaterThanOrEqualTo(3));
      expect(onPage, greaterThanOrEqualTo(3));
      expect(onTrack, closeTo(segmentOnTrack, twoDecimals));
      expect(onPage, closeTo(segmentOnPage, twoDecimals));
      expect(contrast(colors.lineLight, colors.pageBackground),
          closeTo(trackOnPage, twoDecimals));
    });
  }
}
