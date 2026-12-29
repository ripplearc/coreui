import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';
import 'package:ripplearc_coreui/src/components/display_area/dependent_key_label.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';
import 'display_area_test_helpers.dart';

/// A dependent key drawn as text with an icon, with no box and no border: the
/// price and the waste under a cost (CA-1633, "Where the pills go").
void main() {
  const answer = r'$240,000.00';
  const priceText = r'$15.00/ft²';
  const priceKey = Key('price');
  const wasteKey = Key('waste');
  final price = find.byKey(priceKey);
  final waste = find.byKey(wasteKey);
  final pressedLayer = find.byKey(DependentKeyLabel.pressedLayerKey);
  final focusRing = find.byKey(DependentKeyLabel.focusRingKey);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  void ignoreTap() {}

  CoreDependentKeyData textLabel({
    Key? key,
    String label = '',
    String value = '',
    CoreDependentKeyKind kind = CoreDependentKeyKind.editable,
    VoidCallback? onPressed,
    String? semanticsLabel,
    String? semanticsHint,
  }) =>
      CoreDependentKeyData(
        label: label,
        value: value,
        kind: kind,
        look: CoreDependentKeyLook.textLabel,
        semanticsLabel: semanticsLabel,
        semanticsHint: semanticsHint,
        testKey: key,
        onPressed: onPressed,
      );

  CoreDisplayArea displayOf(List<CoreDependentKeyData> dependentKeys) =>
      CoreDisplayArea(
        closeSemanticLabel: testCloseSemanticLabel,
        historyPlaceholder: testHistoryPlaceholder,
        label: 'Cost',
        value: answer,
        dependentKeys: dependentKeys,
        chipsList: const [
          CoreCalculatorChip(
            value: '200ft',
            type: CoreCalculatorChipType.editable,
          ),
          CoreCalculatorChip(
            value: '80ft',
            type: CoreCalculatorChipType.editable,
          ),
        ],
      );

  Future<void> pumpDisplay(
    WidgetTester tester,
    List<CoreDependentKeyData> dependentKeys, {
    ThemeData? theme,
    double textScale = 1,
    double pixelRatio = 1,
    double height = 500,
  }) async {
    tester.view.devicePixelRatio = pixelRatio;
    tester.view.physicalSize = Size(412, height) * pixelRatio;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final base = theme ?? CoreTheme.light();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: base.copyWith(
          textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
        ),
        home: Scaffold(
          backgroundColor: base.coreColors.pageBackground,
          body: displayOf(dependentKeys),
        ),
      ),
    );
  }

  AppColorsExtension colorsOf(WidgetTester tester) =>
      AppColorsExtension.of(tester.element(find.byType(CoreDisplayArea)));

  Finder iconIn(Finder dependentKey) =>
      find.descendant(of: dependentKey, matching: find.byType(CoreIconWidget));

  /// The words of a label, each with its weight and colour.
  List<(String, FontWeight?, Color?)> wordsOf(
    WidgetTester tester,
    Finder dependentKey,
  ) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.descendant(of: dependentKey, matching: find.byType(Text)),
        matching: find.byType(RichText),
      ),
    );
    final words = <(String, FontWeight?, Color?)>[];
    void collect(InlineSpan span, TextStyle? inherited) {
      if (span is! TextSpan) return;
      final style = inherited?.merge(span.style) ?? span.style;
      final text = span.text;
      if (text != null && text.isNotEmpty) {
        words.add((text, style?.fontWeight, style?.color));
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        collect(child, style);
      }
    }

    collect(paragraph.text, null);
    return words;
  }

  test('a dependent key is a pill unless it asks for another look', () {
    const dependentKey = CoreDependentKeyData(
      label: 'Rate',
      value: '1',
      kind: CoreDependentKeyKind.editable,
    );

    expect(dependentKey.look, CoreDependentKeyLook.pill);
  });

  testWidgets(
      'a text label and a pill stand in one row, and only the pill is '
      'a button with a box', (tester) async {
    await pumpDisplay(tester, [
      const CoreDependentKeyData(
        label: 'Rate',
        value: priceText,
        kind: CoreDependentKeyKind.editable,
        testKey: priceKey,
      ),
      textLabel(key: wasteKey, label: 'Waste', value: '7%'),
    ]);

    expect(tester.widget(price), isA<CoreButton>());
    expect(
      find.descendant(of: waste, matching: find.byType(DecoratedBox)),
      findsNothing,
    );
    expect(tester.getCenter(price).dy, tester.getCenter(waste).dy);
  });

  testWidgets(
      'the price and Add waste stand under the answer at its right '
      'end, 8 dp apart, in tap boxes 48 dp tall', (tester) async {
    await pumpDisplay(tester, [
      textLabel(key: priceKey, value: priceText, onPressed: ignoreTap),
      textLabel(key: wasteKey, label: 'Add waste', onPressed: ignoreTap),
    ]);

    final priceBox = tester.getRect(price);
    final wasteBox = tester.getRect(waste);
    final answerBox = tester.getRect(find.text(answer));
    expect(wasteBox.left - priceBox.right, CoreSpacing.space2);
    expect(wasteBox.right, answerBox.right);
    expect(priceBox.top, greaterThanOrEqualTo(answerBox.bottom));
    expect(priceBox.height, 48);
    expect(wasteBox.height, 48);
  });

  testWidgets(
      'the words start 4 dp inside the label, and the 20 dp pencil is '
      '4 dp after them and 4 dp before its end', (tester) async {
    await pumpDisplay(tester, [
      textLabel(key: priceKey, value: priceText, onPressed: ignoreTap),
    ]);

    final box = tester.getRect(price);
    final words = tester.getRect(
      find.descendant(of: price, matching: find.byType(Text)),
    );
    final pencil = tester.getRect(iconIn(price));
    expect(words.left - box.left, CoreSpacing.space1);
    expect(pencil.left - words.right, CoreSpacing.space1);
    expect(box.right - pencil.right, CoreSpacing.space1);
    expect(pencil.size, const Size.square(20));
  });

  testWidgets('a very short label still has a tap box 48 dp wide', (
    tester,
  ) async {
    await pumpDisplay(tester, [
      textLabel(
        key: priceKey,
        value: '1',
        kind: CoreDependentKeyKind.offer,
        onPressed: ignoreTap,
      ),
    ]);

    expect(tester.getSize(price), const Size(48, 48));
  });

  for (final (name, theme) in [
    ('light', CoreTheme.light()),
    ('dark', CoreTheme.dark()),
  ]) {
    testWidgets(
        '$name: the name is regular and the value semibold in the '
        'headline colour, and the pencil has the dark icon colour', (
      tester,
    ) async {
      await pumpDisplay(
        tester,
        [
          textLabel(
            key: wasteKey,
            label: 'Waste',
            value: '7%',
            onPressed: ignoreTap,
          ),
        ],
        theme: theme,
      );

      final colors = colorsOf(tester);
      expect(wordsOf(tester, waste), [
        ('Waste: ', FontWeight.w400, colors.textHeadline),
        ('7%', FontWeight.w600, colors.textHeadline),
      ]);
      final pencil = tester.widget<CoreIconWidget>(iconIn(waste));
      expect(pencil.icon, CoreIcons.edit);
      expect(pencil.color, colors.iconDark);
    });

    testWidgets(
        '$name: a label with nothing to call is grey, ignores a tap '
        'and shows no press', (tester) async {
      await pumpDisplay(
        tester,
        [textLabel(key: wasteKey, label: 'Waste', value: '7%')],
        theme: theme,
      );

      final colors = colorsOf(tester);
      expect(wordsOf(tester, waste), [
        ('Waste: ', FontWeight.w400, colors.textDisable),
        ('7%', FontWeight.w600, colors.textDisable),
      ]);
      expect(
        tester.widget<CoreIconWidget>(iconIn(waste)).color,
        colors.iconGrayLight,
      );
      final press = await tester.startGesture(tester.getCenter(waste));
      await tester.pump(kPressTimeout);
      expect(pressedLayer, findsNothing);
      await press.up();
      final semantics = tester.getSemantics(waste).getSemanticsData();
      expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(semantics.hasAction(ui.SemanticsAction.tap), isFalse);
    });

    testWidgets(
        '$name: a press shows an 8% layer 44 dp tall until the finger '
        'lifts', (tester) async {
      await pumpDisplay(
        tester,
        [textLabel(key: priceKey, value: priceText, onPressed: ignoreTap)],
        theme: theme,
      );
      expect(pressedLayer, findsNothing);

      final press = await tester.startGesture(tester.getCenter(price));
      await tester.pump(kPressTimeout);

      final layer = tester.widget<ColoredBox>(
        find.descendant(of: pressedLayer, matching: find.byType(ColoredBox)),
      );
      final colors = colorsOf(tester);
      final layerColor =
          name == 'dark' ? colors.textHeadline : colors.backgroundDarkGray;
      expect(layer.color, layerColor.withValues(alpha: 0.08));
      expect(tester.getSize(pressedLayer).height, 44);
      expect(tester.getCenter(pressedLayer), tester.getCenter(price));

      await press.up();
      await tester.pump();
      expect(pressedLayer, findsNothing);
    });

    testWidgets('DisplayArea text labels Golden Test - $name', (tester) async {
      await pumpDisplay(
        tester,
        [
          textLabel(key: priceKey, value: priceText, onPressed: ignoreTap),
          textLabel(key: wasteKey, label: 'Add waste', onPressed: ignoreTap),
        ],
        theme: theme,
        pixelRatio: 2,
        height: CoreSpacing.space57,
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/display_area_text_labels_$name.png'),
      );
    });
  }

  testWidgets(
      'DisplayArea text labels, pressed, disabled and the other kinds '
      'Golden Test', (tester) async {
    await pumpDisplay(
      tester,
      [
        textLabel(label: 'Waste', value: '7%'),
        textLabel(
          key: wasteKey,
          label: 'Shown as',
          value: 'in/12in',
          kind: CoreDependentKeyKind.toggle,
          onPressed: ignoreTap,
        ),
        textLabel(
          label: 'Read as',
          value: '38°30′',
          kind: CoreDependentKeyKind.offer,
          onPressed: ignoreTap,
        ),
      ],
      pixelRatio: 2,
      height: CoreSpacing.space57,
    );
    final press = await tester.startGesture(tester.getCenter(waste));
    await tester.pump(kPressTimeout);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/display_area_text_labels_states_light.png'),
    );
    await press.up();
  });

  testWidgets('a name with no value has no colon and is regular', (
    tester,
  ) async {
    await pumpDisplay(tester, [
      textLabel(key: wasteKey, label: 'Add waste', onPressed: ignoreTap),
    ]);

    expect(wordsOf(tester, waste), [
      ('Add waste', FontWeight.w400, colorsOf(tester).textHeadline),
    ]);
    expect(tester.getSemantics(waste).label, 'Add waste');
  });

  testWidgets('a pill with no value keeps its colon', (tester) async {
    await pumpDisplay(tester, [
      const CoreDependentKeyData(
        label: 'Waste',
        value: '',
        kind: CoreDependentKeyKind.editable,
        testKey: wasteKey,
      ),
    ]);

    expect(tester.getSemantics(waste).label, 'Waste: ');
  });

  testWidgets(
      'a toggle shows the swap icon, and an offer has no icon and no '
      'colon', (tester) async {
    await pumpDisplay(tester, [
      textLabel(
        key: priceKey,
        label: 'Shown as',
        value: 'in/12in',
        kind: CoreDependentKeyKind.toggle,
      ),
      textLabel(
        key: wasteKey,
        label: 'Read as',
        value: '38°30′',
        kind: CoreDependentKeyKind.offer,
      ),
    ]);

    expect(
      tester.widget<CoreIconWidget>(iconIn(price)).icon,
      CoreIcons.swapHorizontal,
    );
    expect(iconIn(waste), findsNothing);
    expect(
      [for (final word in wordsOf(tester, waste)) word.$1],
      ['Read as ', '38°30′'],
    );
  });

  testWidgets('a tap anywhere in the 48 dp box calls its own label once', (
    tester,
  ) async {
    final tapped = <String>[];
    await pumpDisplay(tester, [
      textLabel(
        key: priceKey,
        value: priceText,
        onPressed: () => tapped.add('price'),
      ),
      textLabel(
        key: wasteKey,
        label: 'Add waste',
        onPressed: () => tapped.add('waste'),
      ),
    ]);

    await tester.tapAt(tester.getTopLeft(price) + const Offset(1, 1));
    await tester.tapAt(tester.getBottomRight(waste) - const Offset(1, 1));

    expect(tapped, ['price', 'waste']);
  });

  testWidgets(
      'a swipe that starts on a label scrolls the row, calls nothing '
      'and clears the press', (tester) async {
    var taps = 0;
    await pumpDisplay(tester, [
      for (final name in ['Sheet size', 'Piece size', 'Spacing', 'Waste'])
        textLabel(
          key: Key(name),
          label: name,
          value: '48in x 96in',
          onPressed: () => taps++,
        ),
    ]);
    final last = find.byKey(const Key('Waste'));
    expect(tester.getRect(last).right, tester.getRect(find.text(answer)).right);

    final swipe = await tester.startGesture(tester.getCenter(last));
    await tester.pump(kPressTimeout);
    expect(pressedLayer, findsOneWidget);
    await swipe.moveBy(const Offset(60, 0));
    await swipe.moveBy(const Offset(60, 0));
    await tester.pump();

    expect(pressedLayer, findsNothing);
    await swipe.up();
    expect(
      tester.getRect(last).right,
      greaterThan(tester.getRect(find.text(answer)).right),
    );
    expect(taps, 0);
  });

  testWidgets(
      'a label that is disabled while a finger holds it drops the '
      'press and calls nothing, and shows no press when it is enabled again', (
    tester,
  ) async {
    var taps = 0;
    List<CoreDependentKeyData> keys({required bool isEnabled}) => [
          textLabel(
            key: priceKey,
            value: priceText,
            onPressed: isEnabled ? () => taps++ : null,
          ),
        ];
    await pumpDisplay(tester, keys(isEnabled: true));
    final press = await tester.startGesture(tester.getCenter(price));
    await tester.pump(kPressTimeout);
    expect(pressedLayer, findsOneWidget);

    await pumpDisplay(tester, keys(isEnabled: false));
    expect(pressedLayer, findsNothing);
    await press.up();
    await pumpDisplay(tester, keys(isEnabled: true));

    expect(pressedLayer, findsNothing);
    expect(taps, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a focused label that is disabled loses its ring', (
    tester,
  ) async {
    await pumpDisplay(tester, [
      textLabel(key: priceKey, value: priceText, onPressed: ignoreTap),
    ]);
    for (var stop = 0; stop < 10 && focusRing.evaluate().isEmpty; stop++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(focusRing, findsOneWidget);

    await pumpDisplay(tester, [textLabel(key: priceKey, value: priceText)]);
    await tester.pump();

    expect(focusRing, findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (name, key) in [
    ('Enter', LogicalKeyboardKey.enter),
    ('Space', LogicalKeyboardKey.space),
  ]) {
    testWidgets(
        'Tab reaches the label, shows a ring inside it, and $name '
        'calls it', (tester) async {
      var taps = 0;
      await pumpDisplay(tester, [
        textLabel(key: wasteKey, label: 'Waste', value: '7%'),
        textLabel(key: priceKey, value: priceText, onPressed: () => taps++),
      ]);
      expect(focusRing, findsNothing);

      for (var stop = 0; stop < 10 && focusRing.evaluate().isEmpty; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      expect(find.descendant(of: price, matching: focusRing), findsOneWidget);
      expect(tester.getSize(focusRing).width, tester.getSize(price).width);
      expect(tester.getSize(focusRing).height, 44);
      final ring = tester.widget<DecoratedBox>(
        find.descendant(of: focusRing, matching: find.byType(DecoratedBox)),
      );
      expect(
        (ring.decoration as BoxDecoration).border,
        Border.all(color: colorsOf(tester).outlineFocus, width: 3),
      );
      await tester.sendKeyEvent(key);
      expect(taps, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusRing, findsNothing);
    });
  }

  testWidgets('Enter on the web calls the label', (tester) async {
    var taps = 0;
    await pumpDisplay(tester, [
      textLabel(key: priceKey, value: priceText, onPressed: () => taps++),
    ]);

    Actions.invoke(
      tester.element(find.descendant(of: price, matching: find.byType(Text))),
      const ButtonActivateIntent(),
    );

    expect(taps, 1);
  });

  testWidgets(
      'a screen reader hears one button with the words and the hint, '
      'and its tap calls the label', (tester) async {
    var taps = 0;
    await pumpDisplay(tester, [
      textLabel(
        key: wasteKey,
        label: 'Waste',
        value: '7%',
        semanticsHint: 'Edits the waste',
        onPressed: () => taps++,
      ),
    ]);

    final node = tester.getSemantics(waste);
    expect(
      node,
      matchesSemantics(
        label: 'Waste: 7%',
        hint: 'Edits the waste',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    tester.semantics.tap(find.semantics.byLabel('Waste: 7%'));
    expect(taps, 1);
  });

  testWidgets('semanticsLabel replaces what a screen reader hears', (
    tester,
  ) async {
    await pumpDisplay(tester, [
      textLabel(
        key: priceKey,
        value: priceText,
        semanticsLabel: '15 dollars per square foot',
      ),
    ]);

    expect(tester.getSemantics(price).label, '15 dollars per square foot');
  });

  testWidgets('without a testKey the label takes the key of its place', (
    tester,
  ) async {
    await pumpDisplay(tester, [
      textLabel(value: priceText),
      textLabel(label: 'Add waste'),
    ]);

    expect(
      tester.getRect(find.byKey(CoreDisplayArea.dependentKeyTestKey(0))).right,
      lessThan(
        tester.getRect(find.byKey(CoreDisplayArea.dependentKeyTestKey(1))).left,
      ),
    );
  });

  testWidgets('at three times the text size the label grows and is not cut', (
    tester,
  ) async {
    await pumpDisplay(
      tester,
      [textLabel(key: priceKey, value: priceText, onPressed: ignoreTap)],
      textScale: 3,
    );

    final words = tester.getRect(
      find.descendant(of: price, matching: find.byType(Text)),
    );
    expect(words.height, 60);
    expect(tester.getRect(price).top, lessThanOrEqualTo(words.top));
    expect(tester.getRect(price).bottom, greaterThanOrEqualTo(words.bottom));
    expect(tester.takeException(), isNull);
  });

  for (final (name, key) in [('price', priceKey), ('waste', wasteKey)]) {
    testWidgets(
        'the $name label meets the tap, label and contrast guidelines '
        'in both themes', (tester) async {
      await setupA11yTest(tester);
      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => displayOf([
          textLabel(key: priceKey, value: priceText, onPressed: ignoreTap),
          textLabel(key: wasteKey, label: 'Add waste', onPressed: ignoreTap),
        ]),
        find.byKey(key),
        // The display's close icon is 40 dp. The label's own 48 dp box is
        // measured above.
        checkTapTargetSize: false,
      );
    });
  }
}
