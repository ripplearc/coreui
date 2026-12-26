import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

ThemeData _createTestTheme() {
  return CoreTheme.light().copyWith(
    textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
  );
}

ThemeData _createDarkTestTheme() {
  return CoreTheme.dark().copyWith(
    textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Roboto'),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  group('CoreInputChip Screenshot Tests', () {
    const size = Size(390, 56);
    const ratio = 1.0;

    Future<void> pumpChip({
      required WidgetTester tester,
      required String label,
      required ThemeData theme,
      bool removeOnChipTap = false,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = ratio;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Material(
            child: Center(
              child: CoreInputChip(
                label: label,
                onRemove: () {},
                removeOnChipTap: removeOnChipTap,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('renders chip with short label', (tester) async {
      await pumpChip(tester: tester, label: 'Tag', theme: _createTestTheme());

      await expectLater(
        find.byType(CoreInputChip),
        matchesGoldenFile('goldens/core_input_chip_short_label.png'),
      );
    });

    testWidgets('renders chip with email label', (tester) async {
      await pumpChip(
        tester: tester,
        label: 'alice@example.com',
        theme: _createTestTheme(),
      );

      await expectLater(
        find.byType(CoreInputChip),
        matchesGoldenFile('goldens/core_input_chip_email_label.png'),
      );
    });

    testWidgets('renders chip with short label – dark theme', (tester) async {
      await pumpChip(
        tester: tester,
        label: 'Tag',
        theme: _createDarkTestTheme(),
      );

      await expectLater(
        find.byType(CoreInputChip),
        matchesGoldenFile('goldens/core_input_chip_short_label_dark.png'),
      );
    });

    testWidgets('renders chip with email label – dark theme', (tester) async {
      await pumpChip(
        tester: tester,
        label: 'alice@example.com',
        theme: _createDarkTestTheme(),
      );

      await expectLater(
        find.byType(CoreInputChip),
        matchesGoldenFile('goldens/core_input_chip_email_label_dark.png'),
      );
    });

    for (final dark in [false, true]) {
      final suffix = dark ? '_dark' : '';
      final theme = dark ? _createDarkTestTheme() : _createTestTheme();

      testWidgets(
          'renders the whole-chip remove at rest${dark ? ' – dark theme' : ''}',
          (tester) async {
        await pumpChip(
          tester: tester,
          label: 'Jan 05, 2026',
          theme: theme,
          removeOnChipTap: true,
        );

        await expectLater(
          find.byType(CoreInputChip),
          matchesGoldenFile('goldens/core_input_chip_whole_chip$suffix.png'),
        );
      });

      testWidgets(
          'renders the whole-chip remove while held, the library press look'
          '${dark ? ' – dark theme' : ''}', (tester) async {
        await pumpChip(
          tester: tester,
          label: 'Jan 05, 2026',
          theme: theme,
          removeOnChipTap: true,
        );
        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(CoreInputChip.fillKey)),
        );
        await tester.pump(kPressTimeout);
        // Held past the 200 ms a theme tint would take to fade in.
        await tester.pump(const Duration(milliseconds: 300));

        await expectLater(
          find.byType(CoreInputChip),
          matchesGoldenFile(
            'goldens/core_input_chip_whole_chip_pressed$suffix.png',
          ),
        );
        await gesture.up();
        await tester.pumpAndSettle();
      });

      testWidgets(
          'renders the × while held, the library press look'
          '${dark ? ' – dark theme' : ''}', (tester) async {
        await pumpChip(tester: tester, label: 'Tag', theme: theme);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(CoreInputChip.removeButtonKey)),
        );
        await tester.pump(kPressTimeout);
        // Held past the 200 ms a theme tint would take to fade in.
        await tester.pump(const Duration(milliseconds: 300));

        await expectLater(
          find.byType(CoreInputChip),
          matchesGoldenFile(
              'goldens/core_input_chip_remove_pressed$suffix.png'),
        );
        await gesture.up();
        await tester.pumpAndSettle();
      });

      testWidgets(
          'renders the × with keyboard focus, the library Highlight look'
          '${dark ? ' – dark theme' : ''}', (tester) async {
        await pumpChip(tester: tester, label: 'Tag', theme: theme);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        // Past the 200 ms a theme focus tint would take to fade in.
        await tester.pump(const Duration(milliseconds: 300));

        await expectLater(
          find.byType(CoreInputChip),
          matchesGoldenFile(
              'goldens/core_input_chip_remove_focused$suffix.png'),
        );
      });
    }
  });
}
