import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets(
      'a long receipt action wraps between words and the receipt grows taller',
      (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<double> receiptHeightWith(String actionLabel) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light().copyWith(
            textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
          ),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 900),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: Toast.receipt(
                  description: 'Line deleted',
                  actionLabel: actionLabel,
                  onAction: () {},
                  onClose: () {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      return tester.getSize(find.byType(Toast)).height;
    }

    const label = 'Put the line back now';
    final shortHeight = await receiptHeightWith('Undo');
    final longHeight = await receiptHeightWith(label);

    expect(longHeight, greaterThan(shortHeight));
    final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
    expect(
      paragraph.size.height,
      paragraph.getMaxIntrinsicHeight(paragraph.size.width),
    );
    for (final word in RegExp(r'\S+').allMatches(label)) {
      final tops = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
          )
          .map((box) => box.top)
          .toSet();
      expect(tops, hasLength(1), reason: word[0]);
    }
  });
}
