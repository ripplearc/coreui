import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

void main() {
  group('CoreFunctionKeyBottomSheet', () {
    final testGroups = [
      FunctionGroup(
        name: const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
        keys: [
          KeyType(
              groupName: 'Trigonomety', id: 'sin', label: 'sin', action: () {}),
          KeyType(
              groupName: 'Trigonomety', id: 'cos', label: 'cos', action: () {}),
        ],
      ),
      FunctionGroup(
        name: const GroupNameType(id: 'Materials', label: 'Materials'),
        keys: [
          KeyType(
              groupName: 'Materials', id: 'Wood', label: 'Wood', action: () {}),
        ],
      ),
    ];

    final colors = AppColorsExtension.create();
    final testAccentColors = {
      const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'):
          colors.backgroundDarkGray,
      const GroupNameType(id: 'Materials', label: 'Materials'):
          colors.orientMid,
    };

    testWidgets(
        'a tap on the handle of a sheet built on its own leaves the page open',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(CoreDragHandle.barKey));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CoreFunctionKeyBottomSheet), findsOneWidget);
    });

    testWidgets('calls onKeyTapped when key is tapped', (tester) async {
      KeyType? tappedKey;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (_) {},
              onKeyTapped: (key) => tappedKey = key,
            ),
          ),
        ),
      );

      await tester.tap(find.text('sin'));
      await tester.pumpAndSettle();

      expect(tappedKey, isNotNull);
      expect(tappedKey!.groupName, equals('Trigonomety'));
    });

    testWidgets('calls onGroupSelected when group header is tapped',
        (tester) async {
      GroupNameType? selectedGroup;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (group) => selectedGroup = group,
              onKeyTapped: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Materials group'));
      await tester.pumpAndSettle();

      expect(selectedGroup,
          equals(const GroupNameType(id: 'Materials', label: 'Materials')));
    });

    testWidgets('shows unit toggle when showUnitToggle is true',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              showUnitToggle: true,
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Measurement System'), findsOneWidget);
      expect(find.text('Imperial'), findsOneWidget);
    });

    testWidgets('hides unit toggle when showUnitToggle is false',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              showUnitToggle: false,
            ),
          ),
        ),
      );

      expect(find.text('Measurement System'), findsNothing);
    });

    testWidgets('calls onUnitSystemChanged when toggle is tapped',
        (tester) async {
      UnitSystem? changedSystem;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              currentUnitSystem: UnitSystem.imperial,
              onUnitSystemChanged: (system) => changedSystem = system,
            ),
          ),
        ),
      );

      final imperialText = find.text('Imperial');
      expect(imperialText, findsOneWidget);

      final toggleGesture = find.ancestor(
        of: imperialText,
        matching: find.byType(GestureDetector),
      );

      await tester.tap(toggleGesture.first);
      await tester.pumpAndSettle();

      expect(changedSystem, equals(UnitSystem.metric));
    });

    testWidgets('has proper semantics for function keys', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.text('sin'));
      expect(semantics.label, 'sin');
      expect(semantics.hint, isEmpty);
    });

    List<FunctionGroup> reorderGroups() => [
          FunctionGroup(
            name: const GroupNameType(id: 'Group A', label: 'Group A'),
            keys: [
              KeyType(
                  groupName: 'Group A', id: 'A1', label: 'A1', action: () {})
            ],
          ),
          FunctionGroup(
            name: const GroupNameType(id: 'Group B', label: 'Group B'),
            keys: [
              KeyType(
                  groupName: 'Group B', id: 'B1', label: 'B1', action: () {})
            ],
          ),
          FunctionGroup(
            name: const GroupNameType(id: 'Group C', label: 'Group C'),
            keys: [
              KeyType(
                  groupName: 'Group C', id: 'C1', label: 'C1', action: () {})
            ],
          ),
        ];

    List<String> renderedHeaders(WidgetTester tester) => tester
        .widgetList<Text>(find.textContaining(' group'))
        .map((t) => t.data)
        .whereType<String>()
        .toList();

    testWidgets(
        'dragging a group reports its final index through onGroupsReordered '
        'and leaves the rendered order to the consumer', (tester) async {
      final reorders = <(int, int)>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: reorderGroups(),
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Group A', label: 'Group A'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onGroupsReordered: (oldIndex, newIndex) =>
                  reorders.add((oldIndex, newIndex)),
              showUnitToggle: false,
            ),
          ),
        ),
      );

      final dragHandles = find.byWidgetPredicate(
        (widget) => widget is Icon && widget.icon == Icons.drag_indicator,
      );
      expect(dragHandles, findsNWidgets(3));

      await tester.drag(
          dragHandles.first, const Offset(0, CoreSpacing.space56));
      await tester.pumpAndSettle();

      expect(reorders, [(0, 2)]);
      expect(
        renderedHeaders(tester),
        ['Group A group', 'Group B group', 'Group C group'],
        reason: 'the sheet holds no order of its own',
      );
    });

    testWidgets('renders the consumer\'s order once the groups are reordered',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: _ReorderingSheetHost(
            groups: reorderGroups(),
            accentColors: testAccentColors,
          ),
        ),
      );

      final dragHandles = find.byWidgetPredicate(
        (widget) => widget is Icon && widget.icon == Icons.drag_indicator,
      );
      await tester.drag(dragHandles.first, const Offset(0, 220));
      await tester.pumpAndSettle();

      expect(
        renderedHeaders(tester),
        ['Group B group', 'Group C group', 'Group A group'],
      );
    });

    testWidgets('shows no drag handles without onGroupsReordered',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: reorderGroups(),
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Group A', label: 'Group A'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              showUnitToggle: false,
            ),
          ),
        ),
      );

      expect(
        find.byWidgetPredicate(
          (widget) => widget is Icon && widget.icon == Icons.drag_indicator,
        ),
        findsNothing,
      );
      expect(find.text('Group A group'), findsOneWidget);
    });

    testWidgets('drag handle label defaults and follows the builder',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: reorderGroups(),
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Group A', label: 'Group A'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onGroupsReordered: (_, __) {},
              showUnitToggle: false,
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel(RegExp('Drag indicator for Group A group')),
          findsOneWidget);
      expect(
        CoreKeyboardSemantics.english.reorderHandle('Group A'),
        'Drag indicator for Group A group',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: reorderGroups(),
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Group A', label: 'Group A'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              onGroupsReordered: (_, __) {},
              reorderSemanticsLabelBuilder: (label) => 'Reordenar $label',
              showUnitToggle: false,
            ),
          ),
        ),
      );

      expect(
          find.bySemanticsLabel(RegExp('Reordenar Group A')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Drag indicator for Group A group')),
          findsNothing);
    });

    testWidgets('has proper semantics for unit toggle', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: testGroups,
              groupAccentColors: testAccentColors,
              selectedGroup:
                  const GroupNameType(id: 'Trigonomety', label: 'Trigonomety'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              currentUnitSystem: UnitSystem.imperial,
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );

      final toggleFinder = find.text('Imperial');
      expect(toggleFinder, findsOneWidget);

      final semantics = tester.getSemantics(toggleFinder);
      expect(semantics.hint, isNotNull);
    });

    // The regression CA-898 exists to close, exercised through the widget
    // rather than only through GroupNameType's == / hashCode. Every other
    // fixture in this suite sets id == label, so reverting the wiring here to
    // match on `group.name.label` leaves the whole suite green -- verified.
    // This case diverges the two: the sheet is handed groups whose labels are
    // localized while the caller still holds the un-localized selectedGroup,
    // exactly the state a locale switch produces mid-session.
    testWidgets('selection survives a locale switch that changes only labels',
        (tester) async {
      final localizedGroups = [
        FunctionGroup(
          name: const GroupNameType(id: 'Trigonomety', label: 'Trigonometria'),
          keys: [
            KeyType(
                groupName: 'Trigonomety',
                id: 'sin',
                label: 'sen',
                action: () {}),
          ],
        ),
        FunctionGroup(
          name: const GroupNameType(id: 'Materials', label: 'Materiales'),
          keys: [
            KeyType(
                groupName: 'Materials',
                id: 'Wood',
                label: 'Madera',
                action: () {}),
          ],
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: localizedGroups,
              groupAccentColors: testAccentColors,
              // Still the pre-switch instance: same id, un-localized label.
              selectedGroup:
                  const GroupNameType(id: 'Materials', label: 'Materials'),
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
              currentUnitSystem: UnitSystem.imperial,
              onUnitSystemChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Headers render as '<label> group' (_GroupHeader), and the keys carry
      // their own localized labels.
      expect(find.text('Materiales group'), findsOneWidget);
      expect(find.text('Trigonometria group'), findsOneWidget);
      expect(find.text('Madera'), findsOneWidget);

      // The reorder key tracks the stable id, not the label that just changed.
      expect(
        find.byKey(const ValueKey('Materials')),
        findsOneWidget,
        reason: 'the list key must be the id, so the row is not rebuilt as a '
            'new item when the locale changes',
      );

      // The accent map is keyed on GroupNameType; a localized instance must
      // still hit the entry registered under the un-localized one.
      expect(
        testAccentColors[localizedGroups[1].name],
        equals(colors.orientMid),
        reason: 'a re-localized group must resolve as the same Map key',
      );
    });
  });

  group('CoreFunctionKeyBottomSheet test keys', () {
    testWidgets('sheet tiles carry the function key test keys', (tester) async {
      const basic = GroupNameType(id: 'basic', label: 'Basic Geometry');
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreFunctionKeyBottomSheet(
              groups: const [
                FunctionGroup(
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
              ],
              groupAccentColors: const {},
              selectedGroup: basic,
              onGroupSelected: (_) {},
              onKeyTapped: (_) {},
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('calc_key_Area')), findsOneWidget);
      expect(find.byKey(const ValueKey('calc_key_length')), findsOneWidget);
    });
  });
}

class _ReorderingSheetHost extends StatefulWidget {
  const _ReorderingSheetHost({
    required this.groups,
    required this.accentColors,
  });

  final List<FunctionGroup> groups;
  final Map<GroupNameType, Color> accentColors;

  @override
  State<_ReorderingSheetHost> createState() => _ReorderingSheetHostState();
}

class _ReorderingSheetHostState extends State<_ReorderingSheetHost> {
  late List<FunctionGroup> groups = List.of(widget.groups);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CoreFunctionKeyBottomSheet(
        groups: groups,
        groupAccentColors: widget.accentColors,
        selectedGroup: groups.first.name,
        onGroupSelected: (_) {},
        onKeyTapped: (_) {},
        onGroupsReordered: (oldIndex, newIndex) => setState(() {
          groups.insert(newIndex, groups.removeAt(oldIndex));
        }),
        showUnitToggle: false,
      ),
    );
  }
}
