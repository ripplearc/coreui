import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

const List<BottomNavTab> _tabs = [
  BottomNavTab(icon: CoreIcons.home, label: 'Home'),
  BottomNavTab(icon: CoreIcons.calculate, label: 'Calculations'),
  BottomNavTab(icon: CoreIcons.cost, label: 'Estimation'),
  BottomNavTab(icon: CoreIcons.members, label: 'Members'),
];

const List<BottomNavTab> _tabs2 = [
  BottomNavTab(icon: CoreIcons.calculation, label: 'Calculations'),
  BottomNavTab(icon: CoreIcons.cost, label: 'Estimates'),
];

const List<BottomNavTab> _tabs3 = [
  BottomNavTab(icon: CoreIcons.home, label: 'Home'),
  BottomNavTab(icon: CoreIcons.calculate, label: 'Calculations'),
  BottomNavTab(icon: CoreIcons.cost, label: 'Estimation'),
];

class _Harness extends StatelessWidget {
  const _Harness({
    required this.selectedIndex,
  });

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.create();
    return MaterialApp(
      home: Scaffold(
        backgroundColor: colors.pageBackground,
        body: const SizedBox.shrink(),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: CoreBottomNavBar(
            tabs: _tabs,
            selectedIndex: selectedIndex,
            onTabSelected: (_) {},
            animationDuration: const Duration(milliseconds: 1),
            onActionButtonPressed: () {},
          ),
        ),
      ),
    );
  }
}

class _Harness2Tab extends StatelessWidget {
  const _Harness2Tab({required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.create();
    return MaterialApp(
      home: Scaffold(
        backgroundColor: colors.pageBackground,
        body: const SizedBox.shrink(),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: CoreBottomNavBar(
            tabs: _tabs2,
            selectedIndex: selectedIndex,
            onTabSelected: (_) {},
            animationDuration: const Duration(milliseconds: 1),
            onActionButtonPressed: () {},
          ),
        ),
      ),
    );
  }
}

class _Harness3Tab extends StatelessWidget {
  const _Harness3Tab({required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.create();
    return MaterialApp(
      home: Scaffold(
        backgroundColor: colors.pageBackground,
        body: const SizedBox.shrink(),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: CoreBottomNavBar(
            tabs: _tabs3,
            selectedIndex: selectedIndex,
            onTabSelected: (_) {},
            animationDuration: const Duration(milliseconds: 1),
            onActionButtonPressed: () {},
          ),
        ),
      ),
    );
  }
}

class _HarnessFullWidth extends StatelessWidget {
  const _HarnessFullWidth({required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.create();
    return MaterialApp(
      home: Scaffold(
        backgroundColor: colors.pageBackground,
        body: const SizedBox.shrink(),
        bottomNavigationBar: CoreBottomNavBar(
          tabs: _tabs,
          selectedIndex: selectedIndex,
          onTabSelected: (_) {},
          animationDuration: const Duration(milliseconds: 1),
          onActionButtonPressed: () {},
        ),
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  testWidgets('CoreBottomNavBar ', (tester) async {
    await tester.pumpWidget(const _Harness(selectedIndex: 0));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(CoreBottomNavBar),
      matchesGoldenFile('goldens/core_bottom_nav_bar_default.png'),
    );
  });

  testWidgets('CoreBottomNavBar 2-tab default', (tester) async {
    await tester.pumpWidget(const _Harness2Tab(selectedIndex: 0));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(CoreBottomNavBar),
      matchesGoldenFile('goldens/core_bottom_nav_bar_2tab_default.png'),
    );
  });

  testWidgets('CoreBottomNavBar 3-tab default', (tester) async {
    await tester.pumpWidget(const _Harness3Tab(selectedIndex: 0));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(CoreBottomNavBar),
      matchesGoldenFile('goldens/core_bottom_nav_bar_3tab_default.png'),
    );
  });

  // On narrow bars the side padding gives way first so every inactive tab
  // keeps 48 dp: about 1.8 dp at 360 dp, and none from 344 dp down.
  for (final (width, selectedIndex, name) in [
    (360.0, 0, '360_first_tab'),
    (360.0, _tabs.length - 1, '360_last_tab'),
    (328.0, 0, '328_first_tab'),
  ]) {
    testWidgets('CoreBottomNavBar $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_HarnessFullWidth(selectedIndex: selectedIndex));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(CoreBottomNavBar),
        matchesGoldenFile('goldens/core_bottom_nav_bar_$name.png'),
      );
    });
  }
}
