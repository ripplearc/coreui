// File: test/components/navigation/core_bottom_nav_bar_test.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/a11y_guidelines.dart';
import '../../utils/press_pixels.dart';

const _tabs = <BottomNavTab>[
  BottomNavTab(icon: CoreIcons.home, label: 'Home'),
  BottomNavTab(icon: CoreIcons.calculate, label: 'Calculations'),
  BottomNavTab(icon: CoreIcons.cost, label: 'Estimation'),
  BottomNavTab(icon: CoreIcons.members, label: 'Members'),
];

const _tabs2 = <BottomNavTab>[
  BottomNavTab(icon: CoreIcons.calculation, label: 'Calculations'),
  BottomNavTab(icon: CoreIcons.cost, label: 'Estimates'),
];

class _Harness extends StatelessWidget {
  const _Harness({
    required this.child,
  });

  final Widget child;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: CoreTheme.light(),
      home: Scaffold(
        body: Center(
          child: child,
        ),
      ),
    );
  }
}

Future<void> _mount(
  WidgetTester tester, {
  required int selectedIndex,
  List<BottomNavTab> tabs = _tabs,
  VoidCallback? onAction,
  ValueChanged<int>? onTabSelected,
  String? actionButtonSemanticLabel,
}) async {
  await tester.pumpWidget(
    _Harness(
      child: CoreBottomNavBar(
        tabs: tabs,
        selectedIndex: selectedIndex,
        onTabSelected: onTabSelected ?? (_) {},
        onActionButtonPressed: onAction,
        actionButtonSemanticLabel: actionButtonSemanticLabel,
      ),
    ),
  );
  await tester.pump();
}

(double, double) _pillTopAndBottomAtSlotCentre(BoundaryShot shot, Rect slot) {
  // Every row whose colour at the slot's centre differs from the bar's, at the
  // slot's top row, is the pill's, its anti-aliased edge rows included.
  final halfPixel = 0.5 / shot.pixelRatio;
  final x = slot.center.dx;
  final bar = shot.argbAt(Offset(x, slot.top + halfPixel));
  var top = slot.top + halfPixel;
  while (shot.argbAt(Offset(x, top)) == bar) {
    top += 2 * halfPixel;
  }
  var bottom = slot.bottom - halfPixel;
  while (shot.argbAt(Offset(x, bottom)) == bar) {
    bottom -= 2 * halfPixel;
  }
  return (top - halfPixel, bottom + halfPixel);
}

void main() {
  setUpAll(() async {
    try {
      await loadFonts();
    } catch (_) {}
    // The tab label asks for the package font; without it the test draws
    // square glyphs, so label widths would not match a real phone.
    await (FontLoader('packages/ripplearc_coreui/Roboto')
          ..addFont(rootBundle.load('test/assets/fonts/Roboto-Medium.ttf')))
        .load();
  });

  group('CoreBottomNavBar – API contract', () {
    test('asserts on fewer than 2 tabs', () {
      expect(
        () => CoreBottomNavBar(
          tabs: const [BottomNavTab(icon: CoreIcons.home, label: 'Home')],
          selectedIndex: 0,
          onTabSelected: (_) {},
        ),
        throwsAssertionError,
      );
    });

    test('asserts on more than 4 tabs', () {
      expect(
        () => CoreBottomNavBar(
          tabs: List.filled(
            5,
            const BottomNavTab(icon: CoreIcons.home, label: 'Home'),
          ),
          selectedIndex: 0,
          onTabSelected: (_) {},
        ),
        throwsAssertionError,
      );
    });
  });

  group('CoreBottomNavBar – rendering', () {
    testWidgets('renders with CoreTheme.light() and shows only active label', (tester) async {
      await _mount(tester, selectedIndex: 0);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Calculations'), findsNothing);
      expect(find.text('Estimation'), findsNothing);
      expect(find.text('Members'), findsNothing);
    });

    testWidgets('renders 4 tabs + trailing action button', (tester) async {
      await _mount(tester, selectedIndex: 0);

      expect(find.byType(CoreIconWidget), findsNWidgets(5));
    });

    testWidgets('2-tab: shows only active label', (tester) async {
      await tester.pumpWidget(
        _Harness(
          child: CoreBottomNavBar(
            tabs: _tabs2,
            selectedIndex: 0,
            onTabSelected: (_) {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Calculations'), findsOneWidget);
      expect(find.text('Estimates'), findsNothing);
    });

    testWidgets('2-tab: renders 2 tab icons + trailing action button', (tester) async {
      await tester.pumpWidget(
        _Harness(
          child: CoreBottomNavBar(
            tabs: _tabs2,
            selectedIndex: 0,
            onTabSelected: (_) {},
            onActionButtonPressed: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CoreIconWidget), findsNWidgets(3));
    });
  });

  group('CoreBottomNavBar – interactions', () {
    testWidgets('tapping a tab calls onTabSelected with correct index', (tester) async {
      int? tapped;
      await _mount(tester, selectedIndex: 0, onTabSelected: (i) => tapped = i);

      await tester.tap(find.byKey(CoreBottomNavBar.tabInkLayerKey(2)));
      await tester.pumpAndSettle();

      expect(tapped, 2);
    });

    // The bar is dark and the active tab sits on the pill. Each tab draws its
    // ink on its own layer above both, so the press can be seen on every tab,
    // the active one included.
    for (var index = 0; index < _tabs.length; index++) {
      testWidgets(
          'pressing tab $index draws ink on its layer above the bar'
          '${index == 1 ? ' and the pill' : ''}', (tester) async {
        await _mount(tester, selectedIndex: 1);
        final inkLayer = find.byKey(CoreBottomNavBar.tabInkLayerKey(index));
        expect(inkLayer, isNot(paints..rrect()));

        final gesture = await tester.startGesture(tester.getCenter(inkLayer));
        await tester.pump(kPressTimeout);

        expect(inkLayer, paints..rrect());
        await gesture.up();
        await tester.pumpAndSettle();
      });
    }

    // Each tab's slot is at least 48 dp wide; the whole slot takes the touch,
    // not only the part inside its padding.
    for (var index = 0; index < _tabs.length; index++) {
      testWidgets('a tap 1 dp inside either edge of tab $index selects it',
          (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(750, 1334);
        addTearDown(tester.view.reset);
        final tapped = <int>[];
        await _mount(tester, selectedIndex: 1, onTabSelected: tapped.add);
        final slot = tester.getRect(find.bySemanticsLabel(_tabs[index].label));
        expect(
          slot.width,
          greaterThanOrEqualTo(
              kMinInteractiveDimension - precisionErrorTolerance),
        );

        await tester.tapAt(slot.centerLeft + const Offset(1, 0));
        await tester.tapAt(slot.centerRight - const Offset(1, 0));
        await tester.pump();

        expect(tapped, [index, index]);
      });
    }

    // The slot is taller than the pill, and the whole slot takes the touch,
    // but the press is drawn at the pill's height on every tab, so it stays
    // inside the bar's visible shape.
    for (final tabs in [_tabs2, _tabs.sublist(0, 3), _tabs]) {
      for (final MapEntry(key: themeName, value: theme) in {
        'light': CoreTheme.light(),
        'dark': CoreTheme.dark(),
      }.entries) {
        for (final index in {0, 1, tabs.length - 1}) {
          testWidgets(
              'holding tab $index of ${tabs.length} draws its press only at '
              "the pill's height, $themeName", (tester) async {
            tester.view.devicePixelRatio = 2;
            tester.view.physicalSize = const Size(750, 1334);
            addTearDown(tester.view.reset);
            const shotKey = Key('bottom_nav_shot');
            await tester.pumpWidget(
              RepaintBoundary(
                key: shotKey,
                child: MaterialApp(
                  theme: theme,
                  home: Scaffold(
                    body: Center(
                      child: CoreBottomNavBar(
                        tabs: tabs,
                        selectedIndex: 1,
                        onTabSelected: (_) {},
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final shot = find.byKey(shotKey);
            final atRest = await BoundaryShot.take(tester, shot);
            final (pillTop, pillBottom) = _pillTopAndBottomAtSlotCentre(
              atRest,
              tester.getRect(find.byKey(CoreBottomNavBar.tabInkLayerKey(1))),
            );
            final slot = tester
                .getRect(find.byKey(CoreBottomNavBar.tabInkLayerKey(index)));
            expect(pillBottom - pillTop, lessThan(slot.height - 4),
                reason: 'the pill is shorter than the slot');

            final gesture = await tester.startGesture(slot.center);
            var changed = 0;
            for (final step in [0, 50, 50, 100, 100]) {
              await tester.pump(Duration(milliseconds: step));
              final held = await BoundaryShot.take(tester, shot);
              final pressed = held.changedFrom(atRest);
              changed += pressed.length;
              // A pixel on the slot's edge is anti-aliased: it counts as
              // inside when any part of it is inside.
              final halfPixel = 0.5 / held.pixelRatio;
              final outside = pressed
                  .where((p) =>
                      p.dy < pillTop ||
                      p.dy > pillBottom ||
                      p.dx + halfPixel < slot.left ||
                      p.dx - halfPixel > slot.right)
                  .toList();
              expect(
                outside,
                isEmpty,
                reason: '${outside.length} px drawn above or below the pill '
                    'rows ($pillTop to $pillBottom) or outside the slot',
              );
            }
            expect(changed, greaterThan(0), reason: 'the press shows');
            await gesture.up();
            await tester.pumpAndSettle();
          });
        }
      }
    }

    testWidgets('trailing action button invokes callback', (tester) async {
      bool fired = false;
      await _mount(tester, selectedIndex: 0, onAction: () => fired = true);

      final trailing = find.byType(CoreIconWidget).last;
      await tester.tap(trailing);
      await tester.pumpAndSettle();

      expect(fired, isTrue);
    });

    testWidgets('2-tab: tapping second tab calls onTabSelected(1)', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        _Harness(
          child: CoreBottomNavBar(
            tabs: _tabs2,
            selectedIndex: 0,
            onTabSelected: (i) => tapped = i,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(CoreBottomNavBar.tabInkLayerKey(1)));
      await tester.pumpAndSettle();

      expect(tapped, 1);
    });
  });

  group('CoreBottomNavBar – semantics', () {
    testWidgets('custom label appears on trailing button semantics node', (tester) async {
      final handle = tester.ensureSemantics();

      await _mount(
        tester,
        selectedIndex: 0,
        onAction: () {},
        actionButtonSemanticLabel: 'Calculator',
      );

      final node = tester.getSemantics(find.bySemanticsLabel('Calculator'));
      expect(node.label, 'Calculator');
      expect(node.flagsCollection.isButton, isTrue);

      handle.dispose();
    });

    testWidgets('no custom semantics label when actionButtonSemanticLabel is null', (tester) async {
      final handle = tester.ensureSemantics();

      await _mount(tester, selectedIndex: 0, onAction: () {});

      expect(find.bySemanticsLabel('Calculator'), findsNothing);

      handle.dispose();
    });

    for (final tabs in [_tabs, _tabs2]) {
      testWidgets(
          '${tabs.length}-tab: a screen reader double tap selects each tab',
          (tester) async {
        final handle = tester.ensureSemantics();
        try {
          final selected = <int>[];
          await _mount(
            tester,
            selectedIndex: 0,
            tabs: tabs,
            onTabSelected: selected.add,
          );

          for (var index = 0; index < tabs.length; index++) {
            final node =
                tester.getSemantics(find.bySemanticsLabel(tabs[index].label));
            expect(
                node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
            tester.semantics.tap(find.semantics.byLabel(tabs[index].label));
            await tester.pump();
          }

          expect(selected, List.generate(tabs.length, (i) => i));
        } finally {
          handle.dispose();
        }
      });
    }

    testWidgets('a screen reader double tap presses the action button once',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        var presses = 0;
        await _mount(
          tester,
          selectedIndex: 0,
          onAction: () => presses++,
          actionButtonSemanticLabel: 'Calculator',
        );

        final node = tester.getSemantics(find.bySemanticsLabel('Calculator'));
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        tester.semantics.tap(find.semantics.byLabel('Calculator'));
        await tester.pump();

        expect(presses, 1);
      } finally {
        handle.dispose();
      }
    });

    testWidgets(
        'an action button with no label has no name, and a screen reader '
        'double tap still presses it', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        var presses = 0;
        await _mount(tester, selectedIndex: 0, onAction: () => presses++);

        final node = tester.getSemantics(find.byWidgetPredicate(
          (widget) =>
              widget is CoreIconWidget && widget.icon == CoreIcons.calculator,
        ));
        expect(node.label, '');
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        tester.semantics.tap(find.semantics.byPredicate(
          (candidate) => candidate.id == node.id,
        ));
        await tester.pump();

        expect(presses, 1);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('the action button with no callback has no tap action',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await _mount(
          tester,
          selectedIndex: 0,
          actionButtonSemanticLabel: 'Calculator',
        );

        final node = tester.getSemantics(find.bySemanticsLabel('Calculator'));
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      } finally {
        handle.dispose();
      }
    });
  });

  group('CoreBottomNavBar – narrow screens', () {
    for (final width in [320.0, 360.0, 375.0]) {
      for (final selected in [0, _tabs.length - 1]) {
        testWidgets(
            '${width.toInt()} dp, tab $selected selected: every inactive tab '
            'is at least 48 dp', (tester) async {
          final handle = tester.ensureSemantics();
          try {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = Size(width, 667);
            addTearDown(tester.view.reset);
            await _mount(tester, selectedIndex: selected, onAction: () {});

            final active = tester
                .getSemantics(find.bySemanticsLabel(_tabs[selected].label));
            for (final tab in _tabs.where((t) => t != _tabs[selected])) {
              final node =
                  tester.getSemantics(find.bySemanticsLabel(tab.label));
              // Same float slack as Flutter's own tap-target guideline.
              expect(
                  node.rect.width,
                  greaterThanOrEqualTo(
                      kMinInteractiveDimension - precisionErrorTolerance),
                  reason: tab.label);
              expect(active.rect.width, greaterThan(node.rect.width));
            }
            expect(tester.takeException(), isNull);
          } finally {
            handle.dispose();
          }
        });
      }
    }
  });

  group('CoreBottomNavBar – narrow screens, active label', () {
    for (final width in [360.0, 375.0, 393.0]) {
      for (var selected = 0; selected < _tabs.length; selected++) {
        testWidgets(
            '${width.toInt()} dp: the active label '
            '"${_tabs[selected].label}" is not cut', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 667);
          addTearDown(tester.view.reset);
          await _mount(tester, selectedIndex: selected, onAction: () {});

          final label = tester
              .renderObject<RenderParagraph>(find.text(_tabs[selected].label));
          expect(
              label.size.width,
              greaterThanOrEqualTo(
                  label.getMaxIntrinsicWidth(double.infinity)));
        });
      }
    }
  });

  group('CoreBottomNavBar – accessibility', () {
    testWidgets(
        'meets tap target, label and contrast guidelines for tabs and action button', (tester) async {
      await setupA11yTest(tester);
      await _mount(tester, selectedIndex: 0);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreBottomNavBar(
          tabs: _tabs,
          selectedIndex: 0,
          onTabSelected: (_) {},
          onActionButtonPressed: null,
        ),
        find.byType(CoreBottomNavBar),
      );
    });

    testWidgets('2-tab: meets tap target, label and contrast guidelines', (tester) async {
      await setupA11yTest(tester);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreBottomNavBar(
          tabs: _tabs2,
          selectedIndex: 0,
          onTabSelected: (_) {},
          onActionButtonPressed: null,
        ),
        find.byType(CoreBottomNavBar),
      );
    });

    testWidgets('trailing button with label meets tap target and label guidelines', (tester) async {
      await setupA11yTest(tester);

      await expectMeetsTapTargetAndLabelGuidelinesForEachTheme(
        tester,
        (theme) => CoreBottomNavBar(
          tabs: _tabs,
          selectedIndex: 0,
          onTabSelected: (_) {},
          onActionButtonPressed: () {},
          actionButtonSemanticLabel: 'Calculator',
        ),
        find.byType(CoreBottomNavBar),
      );
    });
  });

  group('CoreBottomNavBar – large text', () {
    // The package's Roboto, so label widths are a phone's, not square glyphs.
    setUpAll(() async {
      final roboto = FontLoader('packages/ripplearc_coreui/Roboto');
      for (final weight in ['Regular', 'Medium', 'Bold']) {
        roboto.addFont(rootBundle.load('test/assets/fonts/Roboto-$weight.ttf'));
      }
      await roboto.load();
    });

    Future<void> mountAt(
      WidgetTester tester, {
      required double scale,
      required List<BottomNavTab> tabs,
      required int selectedIndex,
      bool boldText = false,
      double? letterSpacingOverride,
      double? wordSpacingOverride,
    }) async {
      tester.view.physicalSize = const Size(360, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(360, 640),
            textScaler: TextScaler.linear(scale),
            boldText: boldText,
            letterSpacingOverride: letterSpacingOverride,
            wordSpacingOverride: wordSpacingOverride,
          ),
          child: _Harness(
            child: CoreBottomNavBar(
              tabs: tabs,
              selectedIndex: selectedIndex,
              onTabSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    RenderParagraph labelOf(WidgetTester tester, String label) =>
        tester.renderObject<RenderParagraph>(find.text(label));

    for (final boldText in [false, true]) {
      for (final scale in [1.5, 2.0]) {
        for (final tabs in [_tabs2, _tabs.take(3).toList(), _tabs]) {
          testWidgets(
              "the active tab's label is never cut"
              '${boldText ? ' with bold text' : ''}, at text size $scale '
              'with ${tabs.length} tabs', (tester) async {
            for (var index = 0; index < tabs.length; index++) {
              await mountAt(
                tester,
                scale: scale,
                tabs: tabs,
                selectedIndex: index,
                boldText: boldText,
              );
              final paragraph = labelOf(tester, tabs[index].label);
              expect(
                paragraph.getMaxIntrinsicWidth(double.infinity),
                lessThanOrEqualTo(paragraph.size.width + 0.5),
                reason: '"${tabs[index].label}" fits its tab',
              );
              expect(tester.takeException(), isNull);
            }
          });
        }
      }
    }

    const tabsWithSpaces = <BottomNavTab>[
      BottomNavTab(icon: CoreIcons.home, label: 'Home'),
      BottomNavTab(icon: CoreIcons.calculation, label: 'Saved costs'),
      BottomNavTab(icon: CoreIcons.cost, label: 'Cost book'),
    ];
    for (final tabs in [
      _tabs2,
      _tabs.take(3).toList(),
      _tabs,
      tabsWithSpaces,
    ]) {
      testWidgets(
          "the active tab's label is never cut with the system's letter and "
          'word spacing, at text size 2.0 with ${tabs.length} tabs '
          '(${tabs.map((tab) => tab.label).join(', ')})', (tester) async {
        for (var index = 0; index < tabs.length; index++) {
          await mountAt(
            tester,
            scale: 2.0,
            tabs: tabs,
            selectedIndex: index,
            letterSpacingOverride: 2,
            wordSpacingOverride: 4,
          );
          final paragraph = labelOf(tester, tabs[index].label);
          expect(
            paragraph.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(paragraph.size.width + 0.5),
            reason: '"${tabs[index].label}" fits its tab',
          );
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets(
        'when the letter spacing alone is wider than the tab, the label keeps '
        'the text size', (tester) async {
      await mountAt(
        tester,
        scale: 2.0,
        tabs: _tabs,
        selectedIndex: 1,
        letterSpacingOverride: 20,
      );
      expect(
        labelOf(tester, 'Calculations').textScaler,
        const TextScaler.linear(2.0),
        reason: 'no font size fits, so it is not shrunk to nothing',
      );
      expect(tester.takeException(), isNull);
    });

    const longLabel = 'Calculations history';
    const tabsWithLongLabel = <BottomNavTab>[
      BottomNavTab(icon: CoreIcons.home, label: 'Home'),
      BottomNavTab(icon: CoreIcons.calculate, label: longLabel),
      BottomNavTab(icon: CoreIcons.cost, label: 'Estimation'),
      BottomNavTab(icon: CoreIcons.members, label: 'Members'),
    ];

    double drawnFontSize(RenderParagraph paragraph) =>
        paragraph.textScaler.scale(paragraph.text.style!.fontSize!);

    for (final scale in [1.0, 2.0]) {
      testWidgets(
          'a label too long for its tab even at 10 dp is drawn at 10 dp and '
          'its end fades, at text size $scale', (tester) async {
        await mountAt(
          tester,
          scale: scale,
          tabs: tabsWithLongLabel,
          selectedIndex: 1,
        );
        final paragraph = labelOf(tester, longLabel);
        expect(drawnFontSize(paragraph), moreOrLessEquals(10));
        expect(
          paragraph.getMaxIntrinsicWidth(double.infinity),
          greaterThan(paragraph.size.width + 0.5),
          reason: 'the label is wider than its room',
        );
        expect(paragraph.overflow, TextOverflow.fade);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
        'with a letter spacing of 5 at text size 2.0 the label is drawn at '
        '10 dp', (tester) async {
      await mountAt(
        tester,
        scale: 2.0,
        tabs: _tabs,
        selectedIndex: 1,
        letterSpacingOverride: 5,
      );
      expect(
        drawnFontSize(labelOf(tester, 'Calculations')),
        moreOrLessEquals(10),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'the 10 dp minimum never draws a label larger than the text size',
        (tester) async {
      await mountAt(
        tester,
        scale: 0.75,
        tabs: tabsWithLongLabel,
        selectedIndex: 1,
        letterSpacingOverride: 1,
      );
      final paragraph = labelOf(tester, longLabel);
      final textSize = 0.75 * paragraph.text.style!.fontSize!;
      expect(textSize, lessThan(10), reason: 'the text size is under 10 dp');
      expect(
        paragraph.getMaxIntrinsicWidth(double.infinity),
        greaterThan(paragraph.size.width + 0.5),
        reason: 'the label does not fit at the text size',
      );
      expect(drawnFontSize(paragraph), moreOrLessEquals(textSize));
    });

    testWidgets(
        'a label too long at its own size that fits above 10 dp fills its tab',
        (tester) async {
      await mountAt(tester, scale: 2.0, tabs: _tabs, selectedIndex: 1);
      final paragraph = labelOf(tester, 'Calculations');
      expect(drawnFontSize(paragraph), greaterThan(10));
      expect(
        paragraph.getMaxIntrinsicWidth(double.infinity),
        inInclusiveRange(
          paragraph.constraints.maxWidth - 1,
          paragraph.constraints.maxWidth + 0.5,
        ),
        reason: 'it is drawn at the largest size that fits',
      );
    });

    testWidgets('at text size 1.0 the label keeps its size', (tester) async {
      await mountAt(tester, scale: 1.0, tabs: _tabs, selectedIndex: 1);
      expect(
        labelOf(tester, 'Calculations').textScaler,
        TextScaler.noScaling,
        reason: 'the label fits, so it takes the text size as it is',
      );
    });

    testWidgets('at text size 2.0 the label still grows, up to its tab',
        (tester) async {
      await mountAt(tester, scale: 1.0, tabs: _tabs2, selectedIndex: 1);
      final atOne = labelOf(tester, 'Estimates').size.height;
      await mountAt(tester, scale: 2.0, tabs: _tabs2, selectedIndex: 1);
      expect(labelOf(tester, 'Estimates').size.height, greaterThan(atOne));
    });
  });
}
