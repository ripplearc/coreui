import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

void _ignoreKey(KeyType _) {}

void _ignoreDigit(DigitType _) {}

void _ignoreUnit(UnitType _) {}

void _ignoreOperator(OperatorType _) {}

void _ignoreControl(ControlAction _) {}

void _ignoreUnitSystem(UnitSystem _) {}

void _ignoreResult() {}

void _ignoreGroup(GroupNameType _) {}

class _ReorderingKeyboardHost extends StatefulWidget {
  const _ReorderingKeyboardHost({required this.initialGroups});

  final List<FunctionGroup> initialGroups;

  @override
  State<_ReorderingKeyboardHost> createState() =>
      _ReorderingKeyboardHostState();
}

class _ReorderingKeyboardHostState extends State<_ReorderingKeyboardHost> {
  late List<FunctionGroup> groups = List.of(widget.initialGroups);
  final List<(int, int)> reorders = [];

  void reorderInPlace(int oldIndex, int newIndex) {
    setState(() => groups.insert(newIndex, groups.removeAt(oldIndex)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CoreKeyboard(
        currentGroup: groups.first.name,
        allGroups: groups,
        onDigitPressed: _ignoreDigit,
        onUnitSelected: _ignoreUnit,
        onOperatorPressed: _ignoreOperator,
        onControlAction: _ignoreControl,
        onResultTapped: _ignoreResult,
        onGroupSelected: (_) {},
        onKeyTapped: _ignoreKey,
        onUnitSystemChanged: _ignoreUnitSystem,
        onGroupsReordered: (oldIndex, newIndex) {
          reorders.add((oldIndex, newIndex));
          setState(() {
            final next = List.of(groups);
            next.insert(newIndex, next.removeAt(oldIndex));
            groups = next;
          });
        },
        reorderSemanticsLabelBuilder: (label) => 'Reorder $label',
      ),
    );
  }
}

void main() {
  group('CoreKeyboard group swipe', () {
    const basic = GroupNameType(id: 'basic', label: 'Basic Geometry');
    const materials = GroupNameType(id: 'materials', label: 'Materials');
    const trig = GroupNameType(id: 'trig', label: 'Trigonometry');

    List<FunctionGroup> swipeGroups({VoidCallback? onArea}) => [
          FunctionGroup(
            name: basic,
            keys: [
              KeyType(
                groupName: 'basic',
                id: 'Area',
                label: 'Area',
                action: onArea,
              ),
            ],
          ),
          const FunctionGroup(
            name: materials,
            keys: [KeyType(groupName: 'materials', id: 'Wood', label: 'Wood')],
          ),
          const FunctionGroup(
            name: trig,
            keys: [KeyType(groupName: 'trig', id: 'sin', label: 'sin')],
          ),
        ];

    Widget buildKeyboard({
      required GroupNameType current,
      required List<FunctionGroup> groups,
      required ValueChanged<GroupNameType> onGroupSelected,
      ValueChanged<KeyType> onKeyTapped = _ignoreKey,
    }) {
      return MaterialApp(
        theme: CoreTheme.light(),
        home: Scaffold(
          body: CoreKeyboard(
            currentGroup: current,
            allGroups: groups,
            onDigitPressed: _ignoreDigit,
            onUnitSelected: _ignoreUnit,
            onOperatorPressed: _ignoreOperator,
            onControlAction: _ignoreControl,
            onResultTapped: _ignoreResult,
            onGroupSelected: onGroupSelected,
            onKeyTapped: onKeyTapped,
            onUnitSystemChanged: _ignoreUnitSystem,
          ),
        ),
      );
    }

    Future<void> setViewport(WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
    }

    testWidgets('swipe left selects the next group exactly once',
        (tester) async {
      await setViewport(tester);
      final selected = <GroupNameType>[];
      await tester.pumpWidget(buildKeyboard(
        current: basic,
        groups: swipeGroups(),
        onGroupSelected: selected.add,
      ));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(FunctionKeyTile).first,
          const Offset(-CoreSpacing.space40, 0));
      await tester.pumpAndSettle();

      expect(selected, [materials]);
    });

    testWidgets('swipe right selects the previous group, wrapping at the start',
        (tester) async {
      await setViewport(tester);
      final selected = <GroupNameType>[];
      await tester.pumpWidget(buildKeyboard(
        current: basic,
        groups: swipeGroups(),
        onGroupSelected: selected.add,
      ));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(FunctionKeyTile).first,
          const Offset(CoreSpacing.space40, 0));
      await tester.pumpAndSettle();

      expect(selected, [trig]);
    });

    testWidgets('swipe left wraps from the last group to the first',
        (tester) async {
      await setViewport(tester);
      final selected = <GroupNameType>[];
      await tester.pumpWidget(buildKeyboard(
        current: trig,
        groups: swipeGroups(),
        onGroupSelected: selected.add,
      ));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(FunctionKeyTile).first,
          const Offset(-CoreSpacing.space40, 0));
      await tester.pumpAndSettle();

      expect(selected, [basic]);
    });

    testWidgets('a tap on a function key never counts as a swipe',
        (tester) async {
      await setViewport(tester);
      final selected = <GroupNameType>[];
      final tapped = <KeyType>[];
      await tester.pumpWidget(buildKeyboard(
        current: basic,
        groups: swipeGroups(),
        onGroupSelected: selected.add,
        onKeyTapped: tapped.add,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Area'));
      await tester.pumpAndSettle();

      expect(tapped.map((k) => k.id), ['Area']);
      expect(selected, isEmpty);
    });

    testWidgets('a swipe that starts on a key cancels the key tap',
        (tester) async {
      await setViewport(tester);
      final selected = <GroupNameType>[];
      final tapped = <KeyType>[];
      var areaActions = 0;
      await tester.pumpWidget(buildKeyboard(
        current: basic,
        groups: swipeGroups(onArea: () => areaActions++),
        onGroupSelected: selected.add,
        onKeyTapped: tapped.add,
      ));
      await tester.pumpAndSettle();

      await tester.drag(
          find.text('Area'), const Offset(-CoreSpacing.space40, 0));
      await tester.pumpAndSettle();

      expect(selected, [materials]);
      expect(tapped, isEmpty);
      expect(areaActions, 0);
    });

    testWidgets('a drag shorter than the threshold is ignored', (tester) async {
      await setViewport(tester);
      final selected = <GroupNameType>[];
      await tester.pumpWidget(buildKeyboard(
        current: basic,
        groups: swipeGroups(),
        onGroupSelected: selected.add,
      ));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(FunctionKeyTile).first,
          const Offset(-CoreSpacing.space7, 0));
      await tester.pumpAndSettle();

      expect(selected, isEmpty);
      expect(CoreKeyboard.groupSwipeThreshold, CoreSpacing.space16);
    });

    testWidgets('a single group has nothing to swipe to', (tester) async {
      await setViewport(tester);
      final selected = <GroupNameType>[];
      await tester.pumpWidget(buildKeyboard(
        current: basic,
        groups: [swipeGroups().first],
        onGroupSelected: selected.add,
      ));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(FunctionKeyTile).first,
          const Offset(-CoreSpacing.space40, 0));
      await tester.pumpAndSettle();

      expect(selected, isEmpty);
    });
  });

  group('CoreKeyboard View all sheet reorder', () {
    const basic = GroupNameType(id: 'basic', label: 'Basic Geometry');
    const materials = GroupNameType(id: 'materials', label: 'Materials');
    const trig = GroupNameType(id: 'trig', label: 'Trigonometry');
    const groups = [
      FunctionGroup(
        name: basic,
        keys: [KeyType(groupName: 'basic', id: 'Area', label: 'Area')],
      ),
      FunctionGroup(
        name: materials,
        keys: [KeyType(groupName: 'materials', id: 'Wood', label: 'Wood')],
      ),
      FunctionGroup(
        name: trig,
        keys: [KeyType(groupName: 'trig', id: 'sin', label: 'sin')],
      ),
    ];

    Finder sheetHeaders() => find.descendant(
          of: find.byType(CoreFunctionKeyBottomSheet),
          matching: find.textContaining(' group'),
        );

    testWidgets(
        'forwards onGroupsReordered and the handle label, and re-renders '
        'the open sheet once the consumer reorders', (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1800, 3000);

      await tester.pumpWidget(MaterialApp(
        theme: CoreTheme.light(),
        home: const _ReorderingKeyboardHost(initialGroups: groups),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View all'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('Reorder Basic Geometry')),
          findsOneWidget);
      expect(
        tester.widgetList<Text>(sheetHeaders()).map((t) => t.data).toList(),
        ['Basic Geometry group', 'Materials group', 'Trigonometry group'],
      );

      final dragHandles = find.byWidgetPredicate(
        (widget) => widget is Icon && widget.icon == Icons.drag_indicator,
      );
      expect(dragHandles, findsNWidgets(3));
      await tester.drag(
          dragHandles.first, const Offset(0, CoreSpacing.space64 * 2));
      await tester.pumpAndSettle();

      final host = tester.state<_ReorderingKeyboardHostState>(
          find.byType(_ReorderingKeyboardHost));
      expect(host.reorders, [(0, 2)]);
      expect(
        tester.widgetList<Text>(sheetHeaders()).map((t) => t.data).toList(),
        ['Materials group', 'Trigonometry group', 'Basic Geometry group'],
        reason: 'the sheet is still open and shows the consumer\'s new order',
      );
    });

    testWidgets(
        're-renders the open sheet when the same list is reordered in place',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1800, 3000);

      await tester.pumpWidget(MaterialApp(
        theme: CoreTheme.light(),
        home: const _ReorderingKeyboardHost(initialGroups: groups),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View all'));
      await tester.pumpAndSettle();

      final host = tester.state<_ReorderingKeyboardHostState>(
          find.byType(_ReorderingKeyboardHost));
      host.reorderInPlace(0, 2);
      await tester.pumpAndSettle();

      expect(
        tester.widgetList<Text>(sheetHeaders()).map((t) => t.data).toList(),
        ['Materials group', 'Trigonometry group', 'Basic Geometry group'],
        reason: 'a reorder applied to the same list instance from outside the '
            'sheet still refreshes it while open',
      );
    });
  });

  group('CoreKeyboard', () {
    final testGroups = [
      FunctionGroup(
        name:
            const GroupNameType(id: "Basic Geometry", label: "Basic Geometry"),
        keys: [
          KeyType(
              groupName: 'Basic Geometry',
              id: 'Area',
              label: 'Area',
              action: () {}),
          KeyType(
              groupName: 'Basic Geometry',
              id: 'Perimeter',
              label: 'Perimeter',
              action: () {}),
        ],
      ),
    ];

    testWidgets('renders keyboard with all required components',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light().copyWith(
            textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
          ),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(CoreKeyboard), findsOneWidget);
    });

    testWidgets('calls onDigitPressed when digit button is tapped',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      DigitType? pressedDigit;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (digit) => pressedDigit = digit,
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(pressedDigit, equals(DigitType.one));
    });

    testWidgets('calls onOperatorPressed when operator button is tapped',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      OperatorType? pressedOperator;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (op) => pressedOperator = op,
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final operatorButton = find.byType(CoreOperatorButton).first;
      if (operatorButton.evaluate().isNotEmpty) {
        await tester.tap(operatorButton);
        await tester.pumpAndSettle();
        expect(pressedOperator, equals(OperatorType.percent));
      }
    });

    testWidgets('calls onResultTapped when result button is tapped',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      bool resultTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () => resultTapped = true,
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final resultButton = find.text('=');
      if (resultButton.evaluate().isNotEmpty) {
        await tester.tap(resultButton);
        await tester.pumpAndSettle();
        expect(resultTapped, isTrue);
      }
    });

    testWidgets('displays correct unit buttons for imperial system',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
              currentUnitSystem: UnitSystem.imperial,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Yards'), findsWidgets);
      expect(find.text('Feet'), findsWidgets);
      expect(find.text('Inch'), findsWidgets);
    });

    testWidgets('displays correct unit buttons for metric system',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
              currentUnitSystem: UnitSystem.metric,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('M'), findsWidgets);
      expect(find.text('CM'), findsWidgets);
      expect(find.text('MM'), findsWidgets);
    });

    testWidgets('handles empty function groups gracefully', (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      // "Empty" here means the group carries no keys, which is what this
      // test exercises. The id stays real: it is the group's identity, and
      // GroupNameType now rejects an empty one.
      final emptyGroups = [
        const FunctionGroup(
          name: GroupNameType(id: "Empty", label: ""),
          keys: [],
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(id: "Empty", label: ""),
              allGroups: emptyGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(CoreKeyboard), findsOneWidget);
    });

    testWidgets('toggles collapsed state when drag handle is tapped',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(CoreDigitInput), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Keyboard drag handle'));
      await tester.pumpAndSettle();

      final sizeTransitionCollapsed =
          tester.widget<SizeTransition>(find.byType(SizeTransition));
      expect(sizeTransitionCollapsed.sizeFactor.value, 0.0);

      await tester.tap(find.bySemanticsLabel('Keyboard drag handle'));
      await tester.pumpAndSettle();

      final sizeTransitionExpanded =
          tester.widget<SizeTransition>(find.byType(SizeTransition));
      expect(sizeTransitionExpanded.sizeFactor.value, 1.0);
    });

    testWidgets(
        'pressing the drag handle paints a splash above the keyboard '
        'background', (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      final pageBackground = AppColorsExtension.create().pageBackground;

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final handle = find.descendant(
        of: find.bySemanticsLabel('Keyboard drag handle'),
        matching: find.byType(InkWell),
      );
      final gesture = await tester.startGesture(tester.getCenter(handle));
      addTearDown(gesture.removePointer);
      await tester.pump(const Duration(milliseconds: 100));

      final inkLayer = Material.of(tester.element(handle)) as RenderObject;
      expect(inkLayer, paints..rect());

      final background = tester.renderObject(find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == pageBackground,
      ));
      var isAboveBackground = false;
      for (RenderObject? node = inkLayer; node != null; node = node.parent) {
        if (identical(node, background)) isAboveBackground = true;
      }
      expect(isAboveBackground, isTrue,
          reason: 'the splash must be painted inside the keyboard background, '
              'not on a Material behind it');

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('sub-threshold drag does not collapse keyboard',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(CoreDigitInput), findsWidgets);

      // _verticalThreshold is 2.0. To test sub-threshold drags without triggering a tap,
      // we must break the touch slop (18.0) using small increments.
      final TestGesture gesture = await tester.startGesture(
          tester.getCenter(find.bySemanticsLabel('Keyboard drag handle')));
      for (int i = 0; i < 30; i++) {
        await gesture.moveBy(const Offset(0, 1.0));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byType(CoreDigitInput), findsWidgets);
    });

    testWidgets('calls onCollapseChanged when keyboard collapse status changes',
        (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      bool? isCollapsed;
      int callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: const GroupNameType(
                  id: "Basic Geometry", label: "Basic Geometry"),
              allGroups: testGroups,
              onDigitPressed: (_) {},
              onUnitSelected: (_) {},
              onOperatorPressed: (_) {},
              onControlAction: (_) {},
              onResultTapped: () {},
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onUnitSystemChanged: (_) {},
              onCollapseChanged: (val) {
                isCollapsed = val;
                callCount++;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(isCollapsed, isNull);

      await tester.tap(find.bySemanticsLabel('Keyboard drag handle'));
      await tester.pumpAndSettle();

      expect(isCollapsed, isTrue);
      expect(callCount, equals(1));

      await tester.tap(find.bySemanticsLabel('Keyboard drag handle'));
      await tester.pumpAndSettle();

      expect(isCollapsed, isFalse);
      expect(callCount, equals(2));
    });
  });

  group('CoreKeyboard test keys', () {
    const basic = GroupNameType(id: 'basic', label: 'Basic Geometry');
    final groups = [
      const FunctionGroup(
        name: basic,
        keys: [
          KeyType(groupName: 'basic', id: 'Area', label: 'Area'),
          KeyType(
            groupName: 'basic',
            id: 'Length',
            label: 'Length',
            testKey: ValueKey('calc_key_length'),
          ),
        ],
      ),
    ];

    Future<void> pumpKeyboard(
      WidgetTester tester, {
      UnitSystem unitSystem = UnitSystem.imperial,
      ValueChanged<DigitType> onDigitPressed = _ignoreDigit,
      ValueChanged<KeyType> onKeyTapped = _ignoreKey,
    }) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: basic,
              allGroups: groups,
              onDigitPressed: onDigitPressed,
              onUnitSelected: _ignoreUnit,
              onOperatorPressed: _ignoreOperator,
              onControlAction: _ignoreControl,
              onResultTapped: _ignoreResult,
              onGroupSelected: (_) {},
              onKeyTapped: onKeyTapped,
              onUnitSystemChanged: _ignoreUnitSystem,
              currentUnitSystem: unitSystem,
            ),
          ),
        ),
      );
    }

    testWidgets('every key is found by its stable key', (tester) async {
      await pumpKeyboard(tester);

      for (final digit in DigitType.values) {
        expect(find.byKey(digit.testKey), findsOneWidget, reason: digit.name);
      }
      for (final operator in OperatorType.values) {
        expect(find.byKey(operator.testKey), findsOneWidget,
            reason: operator.name);
      }
      for (final action in [
        ControlAction.clearAll,
        ControlAction.delete,
        ControlAction.paren,
      ]) {
        expect(find.byKey(action.testKey), findsOneWidget, reason: action.name);
      }
      expect(find.byKey(const ValueKey('calc_key_moreOptions')), findsNothing);
      for (final unit in [
        UnitType.yards,
        UnitType.feet,
        UnitType.inch,
        UnitType.divideSymbol,
      ]) {
        expect(find.byKey(unit.testKey), findsOneWidget, reason: unit.name);
      }
      expect(find.byKey(CoreResultButton.testKey), findsOneWidget);
      expect(find.byKey(const ValueKey('calc_key_Area')), findsOneWidget);
      expect(find.byKey(const ValueKey('calc_key_length')), findsOneWidget,
          reason: 'KeyType.testKey wins over the id default');
      expect(find.byKey(const ValueKey('calc_key_Length')), findsNothing);
    });

    testWidgets('the metric system keys its units the same way',
        (tester) async {
      await pumpKeyboard(tester, unitSystem: UnitSystem.metric);

      for (final unit in [
        UnitType.meter,
        UnitType.centimeter,
        UnitType.millimeter,
      ]) {
        expect(find.byKey(unit.testKey), findsOneWidget, reason: unit.name);
      }
      expect(find.byKey(UnitType.feet.testKey), findsNothing);
    });

    testWidgets('a tap through the key fires the callback', (tester) async {
      final digits = <DigitType>[];
      final keys = <String>[];
      await pumpKeyboard(
        tester,
        onDigitPressed: digits.add,
        onKeyTapped: (key) => keys.add(key.id),
      );

      await tester.tap(find.byKey(DigitType.seven.testKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('calc_key_Area')));
      await tester.pumpAndSettle();

      expect(digits, [DigitType.seven]);
      expect(keys, ['Area']);
    });
  });

  group('CoreKeyboard bracket key', () {
    const basic = GroupNameType(id: 'basic', label: 'Basic Geometry');
    const groups = [
      FunctionGroup(
        name: basic,
        keys: [KeyType(groupName: 'basic', id: 'Area', label: 'Area')],
      ),
    ];

    Future<void> pumpKeyboard(
      WidgetTester tester, {
      required ValueChanged<ControlAction> onControlAction,
      VoidCallback onResultTapped = _ignoreResult,
      bool parenEnabled = true,
      bool resultEnabled = true,
      String? parenSemanticLabel,
      String? parenSemanticHint,
    }) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreKeyboard(
              currentGroup: basic,
              allGroups: groups,
              onDigitPressed: _ignoreDigit,
              onUnitSelected: _ignoreUnit,
              onOperatorPressed: _ignoreOperator,
              onControlAction: onControlAction,
              onResultTapped: onResultTapped,
              onGroupSelected: (_) {},
              onKeyTapped: _ignoreKey,
              onUnitSystemChanged: _ignoreUnitSystem,
              parenEnabled: parenEnabled,
              resultEnabled: resultEnabled,
              parenSemanticLabel: parenSemanticLabel,
              parenSemanticHint: parenSemanticHint,
            ),
          ),
        ),
      );
    }

    testWidgets('parenSemanticLabel and parenSemanticHint name the bracket key',
        (tester) async {
      await pumpKeyboard(
        tester,
        onControlAction: (_) {},
        parenSemanticLabel: 'Touche parenthèse',
        parenSemanticHint: 'Ouvre une parenthèse',
      );

      final paren = tester
          .getSemantics(find.byKey(ControlAction.paren.testKey))
          .getSemanticsData();
      expect(paren.label, contains('Touche parenthèse'));
      expect(paren.label, isNot(contains('Bracket button')));
      expect(paren.hint, 'Ouvre une parenthèse');
      final clearAll = tester
          .getSemantics(find.byKey(ControlAction.clearAll.testKey))
          .getSemanticsData();
      expect(clearAll.label, contains('Clear all button'));
    });

    testWidgets('the bracket key keeps its English label when none is passed',
        (tester) async {
      await pumpKeyboard(tester, onControlAction: (_) {});

      final paren = tester
          .getSemantics(find.byKey(ControlAction.paren.testKey))
          .getSemanticsData();
      expect(paren.label, contains('Bracket button'));
      expect(paren.hint, 'Opens a bracket; the next press closes it');
    });

    testWidgets('sits bottom-left, left of the zero key, and sends paren',
        (tester) async {
      final actions = <ControlAction>[];
      await pumpKeyboard(tester, onControlAction: actions.add);

      final paren = tester.getRect(find.byKey(ControlAction.paren.testKey));
      final zero = tester.getRect(find.byKey(DigitType.zero.testKey));
      expect(paren.right, lessThan(zero.left));
      expect(paren.top, zero.top);
      expect(find.text('( )'), findsOneWidget);

      await tester.tap(find.byKey(ControlAction.paren.testKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ControlAction.paren.testKey));
      await tester.pumpAndSettle();

      expect(actions, [ControlAction.paren, ControlAction.paren]);
      expect(find.text('( )'), findsOneWidget);
    });

    testWidgets('parenEnabled false silences the bracket key alone',
        (tester) async {
      final actions = <ControlAction>[];
      await pumpKeyboard(
        tester,
        onControlAction: actions.add,
        parenEnabled: false,
      );

      await tester.tap(find.byKey(ControlAction.paren.testKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ControlAction.clearAll.testKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ControlAction.delete.testKey));
      await tester.pumpAndSettle();

      expect(actions, [ControlAction.clearAll, ControlAction.delete]);
      expect(find.text('( )'), findsOneWidget);
    });

    testWidgets('resultEnabled false silences the result key alone',
        (tester) async {
      final actions = <ControlAction>[];
      var results = 0;
      await pumpKeyboard(
        tester,
        onControlAction: actions.add,
        onResultTapped: () => results++,
        resultEnabled: false,
      );

      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ControlAction.delete.testKey));
      await tester.pumpAndSettle();

      expect(results, 0);
      expect(actions, [ControlAction.delete]);
      expect(find.text('='), findsOneWidget);
    });

    testWidgets('the result key answers again once resultEnabled is back',
        (tester) async {
      var results = 0;
      await pumpKeyboard(
        tester,
        onControlAction: (_) {},
        onResultTapped: () => results++,
        resultEnabled: false,
      );
      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pumpAndSettle();
      expect(results, 0);

      await pumpKeyboard(
        tester,
        onControlAction: (_) {},
        onResultTapped: () => results++,
      );
      await tester.tap(find.byKey(CoreResultButton.testKey));
      await tester.pumpAndSettle();

      expect(results, 1);
    });
  });
  group('CoreKeyboard drag handle', () {
    const basic = GroupNameType(id: 'basic', label: 'Basic Geometry');
    const materials = GroupNameType(id: 'materials', label: 'Materials');
    const groups = [
      FunctionGroup(
        name: basic,
        keys: [KeyType(groupName: 'basic', id: 'Area', label: 'Area')],
      ),
      FunctionGroup(
        name: materials,
        keys: [KeyType(groupName: 'materials', id: 'Wood', label: 'Wood')],
      ),
    ];
    Finder handle() => find.bySemanticsLabel('Keyboard drag handle');

    Future<void> pumpKeyboard(
      WidgetTester tester, {
      ValueChanged<GroupNameType> onGroupSelected = _ignoreGroup,
    }) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      await tester.pumpWidget(MaterialApp(
        theme: CoreTheme.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: CoreKeyboard(
              currentGroup: basic,
              allGroups: groups,
              onDigitPressed: _ignoreDigit,
              onUnitSelected: _ignoreUnit,
              onOperatorPressed: _ignoreOperator,
              onControlAction: _ignoreControl,
              onResultTapped: _ignoreResult,
              onGroupSelected: onGroupSelected,
              onKeyTapped: _ignoreKey,
              onUnitSystemChanged: _ignoreUnitSystem,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Offset belowKeyboardTop(WidgetTester tester, double dx, double dy) =>
        tester.getTopLeft(find.byType(CoreKeyboard)) + Offset(dx, dy);

    double sizeFactor(WidgetTester tester) => tester
        .widget<SizeTransition>(find.byType(SizeTransition))
        .sizeFactor
        .value;

    testWidgets('draws the flat bar 8 dp under the top, open and collapsed',
        (tester) async {
      await pumpKeyboard(tester);

      for (final state in ['open', 'collapsed']) {
        final bar = tester.getRect(find.byKey(CoreDragHandle.barKey));
        final top = tester.getTopLeft(find.byType(CoreKeyboard)).dy;
        expect(bar.size, const Size(32, 4), reason: state);
        expect(bar.top - top, 8, reason: state);
        await tester.tap(handle());
        await tester.pumpAndSettle();
      }
    });

    testWidgets(
        'a collapsed keyboard is 48 dp high, and a tap 47 dp down '
        'opens it', (tester) async {
      await pumpKeyboard(tester);
      await tester.tap(handle());
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(CoreKeyboard)).height, 48);
      await tester.tapAt(belowKeyboardTop(tester, 100, 47));
      await tester.pumpAndSettle();

      expect(sizeFactor(tester), 1.0);
    });

    testWidgets('a tap 40 dp down, on the group name, collapses the keyboard',
        (tester) async {
      await pumpKeyboard(tester);

      await tester.tapAt(belowKeyboardTop(tester, 20, 40));
      await tester.pumpAndSettle();

      expect(sizeFactor(tester), 0.0);
    });

    testWidgets('a drag down that starts 40 dp down collapses the keyboard',
        (tester) async {
      await pumpKeyboard(tester);

      await tester.flingFrom(
        belowKeyboardTop(tester, 20, 40),
        const Offset(0, 100),
        1000,
      );
      await tester.pumpAndSettle();

      expect(sizeFactor(tester), 0.0);
    });

    testWidgets(
        'with an empty group, a key under the handle area keeps its '
        'tap', (tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      final actions = <ControlAction>[];
      await tester.pumpWidget(MaterialApp(
        theme: CoreTheme.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: CoreKeyboard(
              currentGroup: basic,
              allGroups: const [FunctionGroup(name: basic, keys: [])],
              onDigitPressed: _ignoreDigit,
              onUnitSelected: _ignoreUnit,
              onOperatorPressed: _ignoreOperator,
              onControlAction: actions.add,
              onResultTapped: _ignoreResult,
              onGroupSelected: _ignoreGroup,
              onKeyTapped: _ignoreKey,
              onUnitSystemChanged: _ignoreUnitSystem,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final clear = tester.getRect(find.byKey(ControlAction.clearAll.testKey));
      final top = tester.getTopLeft(find.byType(CoreKeyboard)).dy;
      expect(clear.top - top, lessThan(47));

      await tester.tapAt(Offset(clear.center.dx, top + 47));
      await tester.pumpAndSettle();

      expect(actions, [ControlAction.clearAll]);
      expect(sizeFactor(tester), 1.0);
    });

    testWidgets('View all, under the handle area, still opens its sheet',
        (tester) async {
      await pumpKeyboard(tester);

      await tester.tap(find.bySemanticsLabel('View all function keys'));
      await tester.pumpAndSettle();

      expect(find.byType(CoreFunctionKeyBottomSheet), findsOneWidget);
      expect(sizeFactor(tester), 1.0);
    });

    Future<void> openViewAll(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('View all function keys'));
      await tester.pumpAndSettle();
    }

    testWidgets('a tap on the View all sheet handle closes the sheet',
        (tester) async {
      await pumpKeyboard(tester);
      await openViewAll(tester);

      final sheet = find.byType(CoreFunctionKeyBottomSheet);
      await tester.tapAt(tester.getCenter(find.descendant(
        of: sheet,
        matching: find.byKey(CoreDragHandle.barKey),
      )));
      await tester.pumpAndSettle();

      expect(sheet, findsNothing);
    });

    testWidgets('the View all sheet opens and closes by its handle twice',
        (tester) async {
      await pumpKeyboard(tester);
      final sheet = find.byType(CoreFunctionKeyBottomSheet);

      for (var round = 1; round <= 2; round++) {
        await openViewAll(tester);
        expect(sheet, findsOneWidget, reason: 'round $round');
        await tester.tapAt(tester.getCenter(find.descendant(
          of: sheet,
          matching: find.byKey(CoreDragHandle.barKey),
        )));
        await tester.pumpAndSettle();
        expect(sheet, findsNothing, reason: 'round $round');
      }
    });

    testWidgets(
        'a tap 47 dp under the View all sheet top, in the middle, '
        'closes the sheet', (tester) async {
      await pumpKeyboard(tester);
      await openViewAll(tester);

      final sheet = find.byType(CoreFunctionKeyBottomSheet);
      await tester.tapAt(tester.getRect(sheet).topCenter + const Offset(0, 47));
      await tester.pumpAndSettle();

      expect(sheet, findsNothing);
    });

    testWidgets('a swipe that starts in the handle area still changes group',
        (tester) async {
      final selected = <GroupNameType>[];
      await pumpKeyboard(tester, onGroupSelected: selected.add);

      await tester.dragFrom(
        belowKeyboardTop(tester, 100, 40),
        const Offset(-CoreSpacing.space40, 0),
      );
      await tester.pumpAndSettle();

      expect(selected, [materials]);
      expect(sizeFactor(tester), 1.0);
    });

    testWidgets(
        'the press band is backgroundGrayMid, so the mark stays '
        'readable', (tester) async {
      await pumpKeyboard(tester);

      final ink = tester.widget<InkWell>(
        find.descendant(of: handle(), matching: find.byType(InkWell)),
      );
      final colors = AppColorsExtension.create();
      expect(ink.highlightColor, colors.backgroundGrayMid);
      expect(ink.splashColor, colors.backgroundGrayMid);
    });

    testWidgets('Tab focus draws the focus ring and no grey band',
        (tester) async {
      await pumpKeyboard(tester);
      expect(find.byKey(CoreDragHandle.focusRingKey), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(find.byKey(CoreDragHandle.focusRingKey), findsOneWidget);
      final ink = tester.widget<InkWell>(
        find.descendant(of: handle(), matching: find.byType(InkWell)),
      );
      expect(ink.focusColor, AppColorsExtension.create().transparent);
    });
  });

  group('CoreKeyboard – large text and no Material', () {
    // The package's Roboto, so label sizes are a phone's, not square glyphs.
    setUpAll(() async {
      final roboto = FontLoader('packages/ripplearc_coreui/Roboto');
      for (final weight in ['Regular', 'Medium', 'Bold']) {
        roboto.addFont(rootBundle.load('test/assets/fonts/Roboto-$weight.ttf'));
      }
      await roboto.load();
    });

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
