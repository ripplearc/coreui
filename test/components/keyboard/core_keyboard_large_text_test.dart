import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

void _ignoreKey(KeyType _) {}

void _ignoreDigit(DigitType _) {}

void _ignoreUnit(UnitType _) {}

void _ignoreOperator(OperatorType _) {}

void _ignoreControl(ControlAction _) {}

void _ignoreUnitSystem(UnitSystem _) {}

void _ignoreResult() {}

void main() {
  group('CoreKeyboard – large text and no Material', () {
    setUpAll(loadPackageRoboto);

    const basic = GroupNameType(id: 'Basic Geometry', label: 'Basic Geometry');
    const keyTypes = [
      CoreDigitInput,
      CoreOperatorButton,
      CoreUnitButton,
      CoreControlButton,
      CoreResultButton,
    ];

    Future<void> pumpKeyboard(
      WidgetTester tester, {
      double textScale = 1,
      bool withMaterial = true,
    }) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const ui.Size(360, 800) * 3;
      addTearDown(tester.view.reset);
      final keyboard = Align(
        alignment: Alignment.bottomCenter,
        child: CoreKeyboard(
          currentGroup: basic,
          allGroups: const [
            FunctionGroup(
              name: basic,
              keys: [
                KeyType(groupName: 'Basic Geometry', id: 'Area', label: 'Area'),
              ],
            ),
          ],
          onDigitPressed: _ignoreDigit,
          onUnitSelected: _ignoreUnit,
          onOperatorPressed: _ignoreOperator,
          onControlAction: _ignoreControl,
          onResultTapped: _ignoreResult,
          onGroupSelected: (_) {},
          onKeyTapped: _ignoreKey,
          onUnitSystemChanged: _ignoreUnitSystem,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: withMaterial ? Scaffold(body: keyboard) : keyboard,
        ),
      );
      await tester.pumpAndSettle();
    }

    // Every key label, with the key it sits on.
    List<(String, Finder, Rect)> keyLabels(WidgetTester tester) => [
          for (final type in keyTypes)
            for (final key in find.byType(type).evaluate())
              for (final text in find
                  .descendant(
                    of: find.byElementPredicate((e) => e == key),
                    matching: find.byType(RichText),
                  )
                  .evaluate())
                (
                  (text.widget as RichText).text.toPlainText(),
                  find.byElementPredicate((e) => e == text),
                  tester.getRect(find.byElementPredicate((e) => e == key)),
                ),
        ];

    testWidgets(
        'CoreKeyboard draws its labels without the fallback style when no '
        'Material is above it', (tester) async {
      await pumpKeyboard(tester, withMaterial: false);

      final fallback = find
          .descendant(
            of: find.byType(CoreKeyboard),
            matching: find.byType(RichText),
          )
          .evaluate()
          .map((e) => (e.widget as RichText).text)
          .where((text) {
            final style = text.style;
            return style != null &&
                style.decorationStyle == TextDecorationStyle.double;
          })
          .map((text) => text.toPlainText())
          .toList();
      expect(fallback, isEmpty);
      expect(tester.takeException(), isNull);
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('every key label fits its key at text size $scale',
          (tester) async {
        await pumpKeyboard(tester, textScale: scale);

        for (final state in ['open', 'collapsed']) {
          final labels = keyLabels(tester);
          expect(labels.length, greaterThan(15), reason: state);
          for (final (label, text, key) in labels) {
            final paragraph = tester.renderObject<RenderParagraph>(text);
            expect(
              paragraph.getMinIntrinsicHeight(paragraph.size.width),
              lessThanOrEqualTo(paragraph.size.height + 0.5),
              reason: '$state: "$label" is not cut',
            );
            expect(
              key.inflate(0.5).contains(tester.getRect(text).topLeft) &&
                  key.inflate(0.5).contains(tester.getRect(text).bottomRight),
              isTrue,
              reason: '$state: "$label" stays inside its key',
            );
          }
          expect(tester.takeException(), isNull, reason: state);
          await tester.tap(find.byType(CoreDragHandle));
          await tester.pumpAndSettle();
        }
      });
    }

    testWidgets('at text size 1.0 every key label keeps its size',
        (tester) async {
      await pumpKeyboard(tester);

      for (final (label, text, _) in keyLabels(tester)) {
        final paragraph = tester.renderObject<RenderParagraph>(text);
        expect(
          tester.getRect(text).width,
          closeTo(paragraph.size.width, 0.01),
          reason: '"$label" is drawn at its own size',
        );
      }
    });
  });
}
