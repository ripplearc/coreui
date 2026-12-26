import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  group('CoreInputChip', () {
    group('Rendering', () {
      testWidgets('renders label text', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(label: 'alice@example.com', onRemove: () {}),
            theme: CoreTheme.light(),
          ),
        );

        expect(find.text('alice@example.com'), findsOneWidget);
      });

      testWidgets('renders close icon when onRemove is provided', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(label: 'alice@example.com', onRemove: () {}),
            theme: CoreTheme.light(),
          ),
        );

        expect(find.byKey(CoreInputChip.removeButtonKey), findsOneWidget);
      });

      testWidgets('does not render remove button when onRemove is null', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(
            const CoreInputChip(label: 'alice@example.com'),
            theme: CoreTheme.light(),
          ),
        );

        expect(find.byKey(CoreInputChip.removeButtonKey), findsNothing);
      });
    });

    group('Remove interaction', () {
      testWidgets('calls onRemove when remove button is tapped', (tester) async {
        var removed = false;

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'alice@example.com',
              onRemove: () => removed = true,
            ),
            theme: CoreTheme.light(),
          ),
        );

        await tester.tap(find.byKey(CoreInputChip.removeButtonKey));
        await tester.pump();

        expect(removed, isTrue);
      });

      testWidgets('does not call onRemove when the label is tapped in the '
          'default mode', (tester) async {
        var removed = false;

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'alice@example.com',
              onRemove: () => removed = true,
            ),
            theme: CoreTheme.light(),
          ),
        );

        await tester.tap(find.text('alice@example.com'));
        await tester.pump();

        expect(removed, isFalse);
      });
    });

    group('Press and focus', () {
      Material fillOf(WidgetTester tester) =>
          tester.widget<Material>(find.byKey(CoreInputChip.fillKey));
      BorderSide sideOf(WidgetTester tester) =>
          (fillOf(tester).shape! as RoundedRectangleBorder).side;

      testWidgets(
          'holding the × shows the library press look, and the chip is grey '
          'again after release', (tester) async {
        final colors = CoreTheme.light().coreColors;
        var removed = 0;
        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'alice@example.com',
              onRemove: () => removed++,
            ),
            theme: CoreTheme.light(),
          ),
        );
        expect(fillOf(tester).color, colors.chipGrey);

        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(CoreInputChip.removeButtonKey)),
        );
        await tester.pump(kPressTimeout);
        expect(fillOf(tester).color, colors.pageBackground);
        expect(
          sideOf(tester),
          BorderSide(color: colors.lineDarkOutline, width: 1),
        );
        expect(
          find.byKey(CoreInputChip.fillKey),
          paints..drrect(color: colors.lineDarkOutline),
          reason: 'the outline is painted on the press frame, not faded in',
        );

        await gesture.up();
        await tester.pumpAndSettle();
        expect(fillOf(tester).color, colors.chipGrey);
        expect(sideOf(tester), BorderSide.none);
        expect(removed, 1);
      });

      for (final wholeChip in [false, true]) {
        testWidgets(
            'Tab focus draws a 2 dp lineHighlight border and Enter removes'
            '${wholeChip ? ', whole chip' : ', ×'}', (tester) async {
          final colors = CoreTheme.light().coreColors;
          var removed = 0;
          await tester.pumpWidget(
            buildTestApp(
              CoreInputChip(
                label: 'Jan 05, 2026',
                onRemove: () => removed++,
                removeOnChipTap: wholeChip,
              ),
              theme: CoreTheme.light(),
            ),
          );
          expect(sideOf(tester), BorderSide.none);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            sideOf(tester),
            BorderSide(color: colors.lineHighlight, width: 2),
          );
          expect(fillOf(tester).color, colors.chipGrey);

          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(removed, 1);
        });
      }

      testWidgets(
          'draws its label without the fallback text style when no '
          'Material is above it', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CoreTheme.light(),
            home: Center(
              child: CoreInputChip(label: 'alice@example.com', onRemove: () {}),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final paragraph = tester
            .renderObject<RenderParagraph>(find.text('alice@example.com'));
        expect(
          paragraph.text.style!.decorationStyle,
          isNot(TextDecorationStyle.double),
          reason: 'no yellow double underline',
        );
      });

      // The InkWell that reports press and focus leaves the tree when the ×
      // goes away or the mode switches, and it does not report the end of
      // either on its way out, so the chip must drop both looks itself.
      late StateSetter rebuild;
      Future<void> pumpChip(
        WidgetTester tester, {
        required VoidCallback? Function() onRemove,
        required bool Function() removeOnChipTap,
      }) =>
          tester.pumpWidget(
            buildTestApp(
              StatefulBuilder(builder: (context, setState) {
                rebuild = setState;
                return CoreInputChip(
                  label: 'Jan 05, 2026',
                  onRemove: onRemove(),
                  removeOnChipTap: removeOnChipTap(),
                );
              }),
              theme: CoreTheme.light(),
            ),
          );

      for (final wholeChip in [false, true]) {
        final mode = wholeChip ? 'whole chip' : '×';

        testWidgets(
            'a focused chip drops its focus border when onRemove becomes '
            'null, $mode', (tester) async {
          final colors = CoreTheme.light().coreColors;
          VoidCallback? onRemove = () {};
          await pumpChip(
            tester,
            onRemove: () => onRemove,
            removeOnChipTap: () => wholeChip,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            sideOf(tester),
            BorderSide(color: colors.lineHighlight, width: 2),
          );

          rebuild(() => onRemove = null);
          await tester.pump();

          expect(sideOf(tester), BorderSide.none);
          expect(fillOf(tester).color, colors.chipGrey);
        });

        testWidgets(
            'a held chip goes back to grey when onRemove becomes null, '
            '$mode', (tester) async {
          final colors = CoreTheme.light().coreColors;
          var removed = 0;
          VoidCallback? onRemove = () => removed++;
          await pumpChip(
            tester,
            onRemove: () => onRemove,
            removeOnChipTap: () => wholeChip,
          );
          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(CoreInputChip.removeButtonKey)),
          );
          await tester.pump(kPressTimeout);
          expect(fillOf(tester).color, colors.pageBackground);

          rebuild(() => onRemove = null);
          await tester.pump();
          await gesture.up();
          await tester.pumpAndSettle();

          expect(fillOf(tester).color, colors.chipGrey);
          expect(sideOf(tester), BorderSide.none);
          expect(removed, 0);
        });

        testWidgets(
            'a focused chip keeps its focus border when only the onRemove '
            'callback changes, $mode', (tester) async {
          final colors = CoreTheme.light().coreColors;
          VoidCallback? onRemove = () {};
          await pumpChip(
            tester,
            onRemove: () => onRemove,
            removeOnChipTap: () => wholeChip,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();

          rebuild(() => onRemove = () {});
          await tester.pump();

          expect(
            sideOf(tester),
            BorderSide(color: colors.lineHighlight, width: 2),
            reason: 'the same tap target still has focus',
          );
        });

        testWidgets(
            'switching removeOnChipTap from $wholeChip to ${!wholeChip} '
            'drops the focus border', (tester) async {
          final colors = CoreTheme.light().coreColors;
          var removeOnChipTap = wholeChip;
          await pumpChip(
            tester,
            onRemove: () => () {},
            removeOnChipTap: () => removeOnChipTap,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            sideOf(tester),
            BorderSide(color: colors.lineHighlight, width: 2),
          );

          rebuild(() => removeOnChipTap = !wholeChip);
          await tester.pump();

          expect(sideOf(tester), BorderSide.none);
          expect(fillOf(tester).color, colors.chipGrey);
        });
      }
    });

    // The × sits in a 48 dp minimum box. A parent with room to grow, such as
    // the Center of buildTestApp in a 600 dp tall view, must not stretch the
    // chip to its own height.
    for (final wholeChip in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
            'keeps its own height under a parent with room to grow, '
            '${wholeChip ? 'whole chip' : '×'}, text size $scale',
            (tester) async {
          await tester.pumpWidget(
            buildTestApp(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: CoreInputChip(
                  label: 'Jan 05, 2026',
                  onRemove: () {},
                  removeOnChipTap: wholeChip,
                ),
              ),
              theme: CoreTheme.light(),
            ),
          );

          final chip = tester.getSize(find.byType(CoreInputChip));
          final label = tester.getSize(find.text('Jan 05, 2026'));
          expect(chip.height, math.max(48.0, label.height));
        });
      }
    }

    group('Whole-chip tap-to-remove', () {
      testWidgets('calls onRemove when any part of the chip is tapped', (
        tester,
      ) async {
        var removed = false;

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'Jan 05, 2026',
              onRemove: () => removed = true,
              removeOnChipTap: true,
            ),
            theme: CoreTheme.light(),
          ),
        );

        await tester.tap(find.text('Jan 05, 2026'));
        await tester.pump();

        expect(removed, isTrue);
      });

      testWidgets(
          'holding the chip shows the library press look: a white fill and '
          'a 1 dp dark outline, grey again after release or cancel', (
        tester,
      ) async {
        final colors = CoreTheme.light().coreColors;
        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'Jan 05, 2026',
              onRemove: () {},
              removeOnChipTap: true,
            ),
            theme: CoreTheme.light(),
          ),
        );
        final fill = find.byKey(CoreInputChip.fillKey);
        Material material() => tester.widget<Material>(fill);
        BorderSide side() => (material().shape! as RoundedRectangleBorder).side;

        expect(material().color, colors.chipGrey);
        expect(side(), BorderSide.none);

        for (final release in ['up', 'cancel']) {
          final gesture = await tester.startGesture(tester.getCenter(fill));
          await tester.pump(kPressTimeout);

          expect(material().color, colors.pageBackground, reason: release);
          expect(
            side(),
            BorderSide(color: colors.lineDarkOutline, width: 1),
            reason: release,
          );

          release == 'up' ? await gesture.up() : await gesture.cancel();
          await tester.pumpAndSettle();
          expect(material().color, colors.chipGrey, reason: release);
          expect(side(), BorderSide.none, reason: release);
        }
      });

      testWidgets('still renders the close icon as the removal affordance', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'Jan 05, 2026',
              onRemove: () {},
              removeOnChipTap: true,
            ),
            theme: CoreTheme.light(),
          ),
        );

        expect(find.byKey(CoreInputChip.removeButtonKey), findsOneWidget);
      });

      testWidgets('exposes the whole chip as one semantic button labeled '
          'with removeSemanticLabel', (tester) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'Jan 05, 2026',
              onRemove: () {},
              removeOnChipTap: true,
              removeSemanticLabel: 'Clear date filter',
            ),
            theme: CoreTheme.light(),
          ),
        );

        expect(
          find.bySemanticsLabel('Clear date filter'),
          findsOneWidget,
        );
        // The close icon must not be a second, separately announced button.
        expect(find.bySemanticsLabel(RegExp('Remove')), findsNothing);

        handle.dispose();
      });

      testWidgets('keeps the tap region at the 48 dp minimum height', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'Jan 05, 2026',
              onRemove: () {},
              removeOnChipTap: true,
            ),
            theme: CoreTheme.light(),
          ),
        );

        expect(
          tester.getSize(find.byType(CoreInputChip)).height,
          greaterThanOrEqualTo(CoreSpacing.space12),
        );
      });

      testWidgets('has no effect while onRemove is null', (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            const CoreInputChip(
              label: 'Jan 05, 2026',
              removeOnChipTap: true,
            ),
            theme: CoreTheme.light(),
          ),
        );

        expect(find.byKey(CoreInputChip.removeButtonKey), findsNothing);
        expect(find.byType(InkWell), findsNothing);
      });
    });

    group('Semantics', () {
      testWidgets('remove button exposes button role and label', (tester) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(label: 'alice@example.com', onRemove: () {}),
            theme: CoreTheme.light(),
          ),
        );

        final node = tester.getSemantics(
          find.byKey(CoreInputChip.removeButtonKey),
        );
        expect(node.flagsCollection.isButton, isTrue);
        expect(node.label, contains('alice@example.com'));

        handle.dispose();
      });

      testWidgets('chip label is exposed as a container semantic node', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(label: 'alice@example.com', onRemove: () {}),
            theme: CoreTheme.light(),
          ),
        );

        final node = tester.getSemantics(find.byType(CoreInputChip));
        expect(node.label, contains('alice@example.com'));

        handle.dispose();
      });

      testWidgets('custom removeSemanticLabel replaces the default label', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'alice@example.com',
              onRemove: () {},
              removeSemanticLabel: 'Supprimer alice@example.com',
            ),
            theme: CoreTheme.light(),
          ),
        );

        final node = tester.getSemantics(
          find.byKey(CoreInputChip.removeButtonKey),
        );
        expect(node.flagsCollection.isButton, isTrue);
        expect(node.label.split('\n'), contains('Supprimer alice@example.com'));
        expect(node.label, isNot(contains('Remove alice@example.com')));

        handle.dispose();
      });

      testWidgets('default remove label is used when removeSemanticLabel is null', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(label: 'alice@example.com', onRemove: () {}),
            theme: CoreTheme.light(),
          ),
        );

        final node = tester.getSemantics(
          find.byKey(CoreInputChip.removeButtonKey),
        );
        expect(node.label.split('\n'), contains('Remove alice@example.com'));

        handle.dispose();
      });

      testWidgets('default remove label is used when removeSemanticLabel is empty', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'alice@example.com',
              onRemove: () {},
              removeSemanticLabel: '',
            ),
            theme: CoreTheme.light(),
          ),
        );

        final node = tester.getSemantics(
          find.byKey(CoreInputChip.removeButtonKey),
        );
        expect(node.label.split('\n'), contains('Remove alice@example.com'));

        handle.dispose();
      });

      testWidgets(
          'default remove label is used when removeSemanticLabel is only '
          'whitespace', (tester) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(
              label: 'alice@example.com',
              onRemove: () {},
              removeSemanticLabel: '   ',
            ),
            theme: CoreTheme.light(),
          ),
        );

        final node = tester.getSemantics(
          find.byKey(CoreInputChip.removeButtonKey),
        );
        expect(node.label.split('\n'), contains('Remove alice@example.com'));

        handle.dispose();
      });

      testWidgets('exactly one semantic button node exists (the remove button)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          buildTestApp(
            CoreInputChip(label: 'alice@example.com', onRemove: () {}),
            theme: CoreTheme.light(),
          ),
        );

        expect(
          find.bySemanticsLabel(RegExp('Remove alice@example.com')),
          findsOneWidget,
        );

        handle.dispose();
      });
    });
  });
}
