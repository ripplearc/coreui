import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

/// The loading indicator takes its colour from the theme and meets 3:1 on
/// the page in both themes (CA-1488, WCAG 1.4.11).
void main() {
  const paintedIndicatorKey = Key('painted_loading_indicator');
  const indicatorSize = CoreSpacing.space40;

  setUpAll(() async {
    await loadFonts();
  });

  double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final lighter = la > lb ? la : lb;
    final darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
  }

  int channel(double value) => (value * 255).round();

  Future<void> pumpIndicator(
    WidgetTester tester, {
    required ThemeData theme,
    Color? color,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Center(
          child: RepaintBoundary(
            key: paintedIndicatorKey,
            child: CoreLoadingIndicator(size: indicatorSize, color: color),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<List<(int, int, int, int)>> paintedPixels(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(paintedIndicatorKey),
    );
    final ByteData bytes = (await tester.runAsync<ByteData>(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!;
    }))!;
    return [
      for (var i = 0; i < bytes.lengthInBytes; i += 4)
        if (bytes.getUint8(i + 3) > 0)
          (
            bytes.getUint8(i),
            bytes.getUint8(i + 1),
            bytes.getUint8(i + 2),
            bytes.getUint8(i + 3),
          ),
    ];
  }

  (int, int, int, int) opaque(Color color) =>
      (channel(color.r), channel(color.g), channel(color.b), 255);

  List<Map<String, dynamic>> fillsInFile() {
    final file = File('assets/animations/loading.json');
    final layers = (jsonDecode(file.readAsStringSync())
        as Map<String, dynamic>)['layers'] as List<dynamic>;
    return [
      for (final layer in layers.cast<Map<String, dynamic>>())
        for (final shape
            in (layer['shapes'] as List).cast<Map<String, dynamic>>())
          for (final item in (shape['it'] as List).cast<Map<String, dynamic>>())
            if (item['ty'] == 'fl') item,
    ];
  }

  for (final (name, theme) in [
    ('light', CoreTheme.light()),
    ('dark', CoreTheme.dark()),
  ]) {
    testWidgets(
        'in the $name theme every solid pixel is iconDark, at least 3:1 on '
        'the page', (tester) async {
      await pumpIndicator(tester, theme: theme);

      final colors = theme.coreColors;
      final solid =
          (await paintedPixels(tester)).where((pixel) => pixel.$4 == 255);
      expect(solid, isNotEmpty);
      expect(solid, everyElement(opaque(colors.iconDark)),
          reason: 'every dot is recoloured, not only the first');
      expect(contrast(colors.iconDark, colors.pageBackground),
          greaterThanOrEqualTo(3));
    });
  }

  test(
      'in the light theme the token is the colour the animation file '
      'always had, so the light indicator does not change', () {
    final token = CoreTheme.light().coreColors.iconDark;

    for (final fill in fillsInFile()) {
      final fileColour = fill['c']['k'] as List<dynamic>;
      expect(
        [channel(token.r), channel(token.g), channel(token.b)],
        [for (final part in fileColour.take(3)) channel(part as double)],
      );
    }
  });

  test(
      'the five fills in the animation file are named, which the key path '
      'that recolours them needs', () {
    final fills = fillsInFile();

    expect(fills.length, 5);
    expect(fills.map((fill) => fill['nm']), everyElement('Fill'));
  });

  testWidgets('a colour passed in wins over the token', (tester) async {
    final passedIn = CoreTheme.light().coreColors.textSuccess;
    await pumpIndicator(tester, theme: CoreTheme.light(), color: passedIn);

    final pixels = await paintedPixels(tester);
    expect(pixels, contains(opaque(passedIn)));
    expect(
        pixels, isNot(contains(opaque(CoreTheme.light().coreColors.iconDark))));
  });

  testWidgets(
      'a colour that is 40% opaque paints dots that are 40% opaque, '
      'not solid ones', (tester) async {
    final faded = CoreTheme.light().coreColors.iconDark.withValues(alpha: 0.4);
    await pumpIndicator(tester, theme: CoreTheme.light(), color: faded);

    final strongest = (await paintedPixels(tester))
        .map((pixel) => pixel.$4)
        .reduce((a, b) => a > b ? a : b);
    expect(strongest, closeTo(channel(0.4), 1));
  });

  testWidgets(
      'under a plain dark theme without the CoreUI colours the dots take '
      'the iconDark of the dark CoreUI colours', (tester) async {
    await pumpIndicator(tester, theme: ThemeData.dark());

    expect(await paintedPixels(tester),
        contains(opaque(AppColorsExtension.createDark().iconDark)));
  });
}
