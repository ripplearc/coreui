import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import 'display_area_test_helpers.dart';

void main() {
  group('DisplayArea Widget Tests', () {
    testWidgets('renders DisplayArea with correct dimensions and decoration',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light().copyWith(
            textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
          ),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
            ),
          ),
        ),
      );

      final displayAreaFinder = find.byType(CoreDisplayArea);
      expect(displayAreaFinder, findsOneWidget);

      final container = tester.widget<Container>(
        find
            .descendant(
              of: displayAreaFinder,
              matching: find.byType(Container),
            )
            .first,
      );

      final decoration = container.decoration as BoxDecoration;
      final colors = AppColorsExtension.of(tester.element(displayAreaFinder));
      final size = tester.getSize(find.byType(CoreDisplayArea));
      expect(size.height, CoreSpacing.space57);
      expect(size.width,
          tester.view.physicalSize.width / tester.view.devicePixelRatio);
      expect(decoration.color, colors.backgroundBlueLight);

      final borderRadius = decoration.borderRadius as BorderRadius;
      expect(
          borderRadius.bottomLeft, const Radius.circular(CoreSpacing.space7));
      expect(
          borderRadius.bottomRight, const Radius.circular(CoreSpacing.space7));
    });

    testWidgets('triggers onClose when close icon is tapped',
        (WidgetTester tester) async {
      bool closed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              onClose: () => closed = true,
            ),
          ),
        ),
      );

      final closeIconFinder = find.byType(CoreIconWidget);
      expect(closeIconFinder, findsOneWidget);

      await tester.tap(closeIconFinder);
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });

    testWidgets('renders history chips when chipsList is provided',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: [
                CoreCalculatorChip(
                  label: 'Length',
                  value: '16ft 14in',
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: 'Length',
                  value: '16ft 14in',
                  type: CoreCalculatorChipType.active,
                ),
                CoreCalculatorChip(
                  label: 'Length',
                  value: '16ft 14in',
                  type: CoreCalculatorChipType.disabled,
                ),
              ],
            ),
          ),
        ),
      );

      final chipFinder = find.byType(CoreCalculatorChip);
      expect(chipFinder, findsNWidgets(3));
    });

    testWidgets('announces the provided closeSemanticLabel on the close icon',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: 'Cerrar',
              historyPlaceholder: 'Aqui aparecera lo que escribas',
            ),
          ),
        ),
      );

      // Deliberately non-English: proves the string is threaded through to the
      // icon rather than a hardcoded default being announced.
      expect(find.bySemanticsLabel('Cerrar'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('shows custom historyPlaceholder text when chipsList is empty',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: 'Enter a value to begin',
            ),
          ),
        ),
      );

      expect(find.byType(CoreCalculatorChip), findsNothing);
      expect(find.text('Enter a value to begin'), findsOneWidget);
    });

    testWidgets('renders chips with correct text content',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: [
                CoreCalculatorChip(
                  label: 'Width',
                  value: '10ft',
                  type: CoreCalculatorChipType.editable,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Width'), findsOneWidget);
      expect(find.text('10ft'), findsOneWidget);
    });

    testWidgets('renders SingleChildScrollView for scrollable chips',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: [
                CoreCalculatorChip(
                  label: 'Item 1',
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: 'Item 2',
                  type: CoreCalculatorChipType.active,
                ),
                CoreCalculatorChip(
                  label: 'Item 3',
                  type: CoreCalculatorChipType.disabled,
                ),
                CoreCalculatorChip(
                  label: 'Item 4',
                  type: CoreCalculatorChipType.editable,
                ),
              ],
            ),
          ),
        ),
      );

      final scrollFinder = find
          .descendant(
            of: find.byType(CoreDisplayArea),
            matching: find.byType(SingleChildScrollView),
          )
          .last;
      expect(scrollFinder, findsOneWidget);

      final scrollWidget = tester.widget<SingleChildScrollView>(scrollFinder);
      expect(scrollWidget.reverse, isTrue);

      final wrapFinder = find.descendant(
        of: scrollFinder,
        matching: find.byWidgetPredicate((widget) => widget is Wrap),
      );
      expect(wrapFinder, findsOneWidget);
    });
    testWidgets('renders the provided label text', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Total Output',
            ),
          ),
        ),
      );

      expect(find.text('Total Output'), findsOneWidget);
    });

    testWidgets('displays typing indicator when isTyping is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Total Output',
              isTyping: true,
            ),
          ),
        ),
      );

      expect(find.byType(CoreWritingDots), findsOneWidget);
    });

    testWidgets('hides typing indicator when isTyping is false',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Total Output',
              isTyping: false,
            ),
          ),
        ),
      );

      expect(find.byType(CoreWritingDots), findsNothing);
    });

    testWidgets('renders the provided value text', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              value: '123.45',
            ),
          ),
        ),
      );

      expect(find.text('123.45'), findsOneWidget);
    });
    testWidgets('does not render value when value is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
            ),
          ),
        ),
      );

      expect(find.text('null'), findsNothing);
    });

    testWidgets('renders error title when hasError is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              value: '123.45',
              hasError: true,
              errorTitle: 'Custom Error',
            ),
          ),
        ),
      );

      expect(find.text('123.45'), findsNothing);
      expect(find.text('Custom Error'), findsOneWidget);
    });

    testWidgets('renders error message chip when hasError is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: [
                CoreCalculatorChip(
                  label: 'Width',
                  value: '10ft',
                  type: CoreCalculatorChipType.editable,
                ),
              ],
              hasError: true,
              errorMessage: 'Dimension Error',
            ),
          ),
        ),
      );

      expect(find.text('Width'), findsOneWidget);
      expect(find.text('Dimension Error'), findsOneWidget);
    });

    testWidgets('error message chip is NOT rendered when chipsList is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: [],
              hasError: true,
              errorMessage: 'Dimension Error',
            ),
          ),
        ),
      );

      expect(find.text(testHistoryPlaceholder), findsOneWidget);
      expect(find.text('Dimension Error'), findsNothing);
    });

    testWidgets('shows value if errorTitle is empty even when hasError is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              value: '123.45',
              hasError: true,
              errorTitle: '',
            ),
          ),
        ),
      );

      expect(find.text('123.45'), findsOneWidget);
    });

    testWidgets('does not show error chip if errorMessage is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: [
                CoreCalculatorChip(
                  label: 'Width',
                  type: CoreCalculatorChipType.editable,
                ),
              ],
              hasError: true,
              errorMessage: '',
            ),
          ),
        ),
      );

      expect(find.text('Width'), findsOneWidget);
    });
    testWidgets(
        'deprecated adapter renders one pill when label or value is provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              dependentKeyLabel: 'O.C',
              dependentKeyValue: '16in',
            ),
          ),
        ),
      );

      expect(find.textContaining('O.C: ', findRichText: true), findsOneWidget);
      expect(find.textContaining('16in', findRichText: true), findsOneWidget);
    });

    testWidgets(
        'deprecated adapter formats the label with a colon automatically',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              dependentKeyLabel: 'O.C',
            ),
          ),
        ),
      );
      expect(find.textContaining('O.C: ', findRichText: true), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              dependentKeyLabel: 'O.C:',
            ),
          ),
        ),
      );
      expect(find.textContaining('O.C: ', findRichText: true), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              dependentKeyLabel: 'O.C: ',
            ),
          ),
        ),
      );
      expect(find.textContaining('O.C: ', findRichText: true), findsOneWidget);
    });

    testWidgets('deprecated adapter triggers onPressedDependentKey when tapped',
        (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              dependentKeyLabel: 'O.C',
              onPressedDependentKey: () => pressed = true,
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(CoreButton);
      expect(buttonFinder, findsOneWidget);

      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();
      expect(pressed, isTrue);
    });

    testWidgets('performs 2-stage expansion when chipsList length <= 5',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Length',
              value: '16ft 14in',
              dependentKeys: [
                CoreDependentKeyData(
                  label: 'O.C',
                  value: '16in',
                  kind: CoreDependentKeyKind.editable,
                ),
              ],
              chipsList: [
                CoreCalculatorChip(
                  label: 'Length',
                  value: '16ft 14in',
                  type: CoreCalculatorChipType.editable,
                ),
                CoreCalculatorChip(
                  label: 'Width',
                  value: '10ft',
                  type: CoreCalculatorChipType.active,
                ),
              ],
              previousSessions: [
                CoreHistorySessionData(
                  dateLabel: 'May 27, 2025',
                  value: '2700ft³',
                  chipsList: [
                    CoreCalculatorChip(
                      label: 'Length',
                      value: '16ft 14in',
                      type: CoreCalculatorChipType.editable,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(
          find.byKey(const Key('display_area_previous_section')), findsNothing);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('display_area_previous_section')),
          findsOneWidget);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();

      final historyPanel = find.byKey(const Key('display_area_history_panel'));
      expect(historyPanel, findsOneWidget);
    });

    testWidgets('performs 3-stage expansion when chipsList length > 5',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Length',
              value: '16ft 14in',
              dependentKeys: [
                CoreDependentKeyData(
                  label: 'O.C',
                  value: '16in',
                  kind: CoreDependentKeyKind.editable,
                ),
              ],
              chipsList: [
                CoreCalculatorChip(
                    label: '1', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '2', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '3', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '4', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '5', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '6', type: CoreCalculatorChipType.active),
              ],
              previousSessions: [
                CoreHistorySessionData(
                  dateLabel: 'May 27, 2025',
                  value: '2700ft³',
                  chipsList: [
                    CoreCalculatorChip(
                      label: 'Length',
                      value: '16ft 14in',
                      type: CoreCalculatorChipType.editable,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(
          find.byKey(const Key('display_area_previous_section')), findsNothing);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(
          find.byKey(const Key('display_area_previous_section')), findsNothing);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('display_area_previous_section')),
          findsOneWidget);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
    });

    testWidgets('collapses when swiping up', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Length',
              value: '16ft 14in',
              dependentKeys: [
                CoreDependentKeyData(
                  label: 'O.C',
                  value: '16in',
                  kind: CoreDependentKeyKind.editable,
                ),
              ],
              chipsList: [
                CoreCalculatorChip(
                    label: '1', type: CoreCalculatorChipType.active),
              ],
              previousSessions: [
                CoreHistorySessionData(
                  dateLabel: 'May 27, 2025',
                  value: '2700ft³',
                  chipsList: [
                    CoreCalculatorChip(
                      label: 'Length',
                      value: '16ft 14in',
                      type: CoreCalculatorChipType.editable,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('display_area_previous_section')),
          findsOneWidget);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, -200), 1000);
      await tester.pumpAndSettle();
      expect(
          find.byKey(const Key('display_area_previous_section')), findsNothing);
    });

    testWidgets('calls onStageChanged with correct stages',
        (WidgetTester tester) async {
      final stages = <DisplayAreaStage>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Length',
              value: '16ft 14in',
              dependentKeys: const [
                CoreDependentKeyData(
                  label: 'O.C',
                  value: '16in',
                  kind: CoreDependentKeyKind.editable,
                ),
              ],
              chipsList: [
                const CoreCalculatorChip(
                  label: 'Length',
                  value: '16ft 14in',
                  type: CoreCalculatorChipType.editable,
                ),
              ],
              onStageChanged: (stage) => stages.add(stage),
              previousSessions: [
                const CoreHistorySessionData(
                  dateLabel: 'Previous',
                  chipsList: [],
                  value: '100',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();

      expect(
          stages,
          containsAllInOrder([
            DisplayAreaStage.expandedPrevious,
            DisplayAreaStage.fullScreen,
          ]));
    });

    testWidgets(
        'N8: Full swipe-up reversal path (fullScreen -> expandedPrevious -> collapsed)',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              chipsList: [
                CoreCalculatorChip(
                    label: '1', type: CoreCalculatorChipType.active),
              ],
              previousSessions: [
                CoreHistorySessionData(
                  dateLabel: 'May 27, 2025',
                  value: '2700ft³',
                  chipsList: [],
                ),
              ],
            ),
          ),
        ),
      );

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();

      expect(
          find.byKey(const Key('display_area_history_panel')), findsOneWidget);
      final size = tester.getSize(find.byType(CoreDisplayArea));
      expect(size.height, greaterThanOrEqualTo(600));

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, -200), 1000);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('display_area_previous_section')),
          findsOneWidget);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, -200), 1000);
      await tester.pumpAndSettle();
      expect(
          find.byKey(const Key('display_area_previous_section')), findsNothing);
      expect(tester.getSize(find.byType(CoreDisplayArea)).height,
          CoreSpacing.space57);
    });

    testWidgets(
        'N9: previousSessions = [] edge case (close tap fires CollapseEvent)',
        (WidgetTester tester) async {
      bool closed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              onClose: () => closed = true,
              chipsList: const [
                CoreCalculatorChip(
                    label: '1', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '2', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '3', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '4', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '5', type: CoreCalculatorChipType.active),
                CoreCalculatorChip(
                    label: '6', type: CoreCalculatorChipType.active),
              ],
              previousSessions: const [],
            ),
          ),
        ),
      );

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();

      final closeIconFinder = find.byType(CoreIconWidget);
      expect(closeIconFinder, findsOneWidget);

      await tester.tap(closeIconFinder);
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });
  });

  group('CoreDisplayArea dependent keys', () {
    const rate = CoreDependentKeyData(
      label: 'Rate',
      value: '\$14.5/sheet',
      kind: CoreDependentKeyKind.editable,
    );
    const waste = CoreDependentKeyData(
      label: 'Waste',
      value: '10%',
      kind: CoreDependentKeyKind.editable,
    );
    const shownAs = CoreDependentKeyData(
      label: 'Shown as',
      value: 'in/12in',
      kind: CoreDependentKeyKind.toggle,
    );
    const offer = CoreDependentKeyData(
      label: 'Re-input 38.30° as',
      value: '38°30′',
      kind: CoreDependentKeyKind.offer,
    );

    Widget host(
      List<CoreDependentKeyData> keys, {
      String? value,
      TextDirection textDirection = TextDirection.ltr,
    }) {
      return MaterialApp(
        theme: CoreTheme.light(),
        home: Directionality(
          textDirection: textDirection,
          child: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              value: value,
              dependentKeys: keys,
            ),
          ),
        ),
      );
    }

    Finder iconFinder(CoreIconData icon) => find.byWidgetPredicate(
          (widget) => widget is CoreIconWidget && widget.icon == icon,
        );

    testWidgets('renders every pill with its label and value',
        (WidgetTester tester) async {
      await tester.pumpWidget(host(const [rate, waste], value: '\$84.25'));

      expect(find.byType(CoreButton), findsNWidgets(2));
      expect(find.textContaining('Rate: ', findRichText: true), findsOneWidget);
      expect(find.textContaining('\$14.5/sheet', findRichText: true),
          findsOneWidget);
      expect(
          find.textContaining('Waste: ', findRichText: true), findsOneWidget);
      expect(find.textContaining('10%', findRichText: true), findsOneWidget);
    });

    testWidgets('every pill draws the hairline border',
        (WidgetTester tester) async {
      final colors = AppColorsExtension.create();
      await tester
          .pumpWidget(host(const [rate, shownAs, offer], value: '\$84.25'));

      final pills = tester.widgetList<CoreButton>(find.byType(CoreButton));
      expect(pills.length, 3);
      for (final pill in pills) {
        expect(pill.variant, CoreButtonVariant.secondary);
        expect(pill.borderColor, colors.lineMid);
        expect(pill.borderWidth, CoreButton.hairlineBorderWidth);
      }
    });

    testWidgets('shows the value section for pills alone',
        (WidgetTester tester) async {
      await tester.pumpWidget(host(const [rate]));

      expect(find.byType(CoreButton), findsOneWidget);
    });

    testWidgets('editable and toggle pills carry their trailing icons',
        (WidgetTester tester) async {
      await tester.pumpWidget(host(const [rate, shownAs, offer]));

      expect(iconFinder(CoreIcons.edit), findsOneWidget);
      expect(iconFinder(CoreIcons.swapHorizontal), findsOneWidget);
      expect(find.byType(CoreButton), findsNWidgets(3));
      expect(
        find.descendant(
          of: find.byType(CoreButton).last,
          matching: find.byType(CoreIconWidget),
        ),
        findsNothing,
        reason: 'an offer has no trailing icon',
      );
    });

    testWidgets('offer labels are joined with a space, not a colon',
        (WidgetTester tester) async {
      await tester.pumpWidget(host(const [offer, shownAs]));

      expect(find.textContaining('Re-input 38.30° as ', findRichText: true),
          findsOneWidget);
      expect(find.textContaining('Re-input 38.30° as: ', findRichText: true),
          findsNothing);
      expect(find.textContaining('Shown as: ', findRichText: true),
          findsOneWidget);
    });

    testWidgets('each pill fires its own onPressed',
        (WidgetTester tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(host([
        CoreDependentKeyData(
          label: 'Rate',
          value: '\$14.5/sheet',
          kind: CoreDependentKeyKind.editable,
          onPressed: () => pressed.add('rate'),
        ),
        CoreDependentKeyData(
          label: 'Waste',
          value: '10%',
          kind: CoreDependentKeyKind.editable,
          onPressed: () => pressed.add('waste'),
        ),
      ]));

      await tester.tap(find.byType(CoreButton).last);
      await tester.pumpAndSettle();
      expect(pressed, ['waste']);

      await tester.tap(find.byType(CoreButton).first);
      await tester.pumpAndSettle();
      expect(pressed, ['waste', 'rate']);
    });

    testWidgets('a pill without onPressed is disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(host(const [rate]));

      final semantics = tester.getSemantics(find.byType(CoreButton));
      expect(semantics.flagsCollection.isEnabled, ui.Tristate.isFalse);
    });

    testWidgets('anchors the trailing pill in view and scrolls the rest in',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(host(const [rate, waste, shownAs, offer]));
      await tester.pumpAndSettle();

      final width = tester.getSize(find.byType(CoreDisplayArea)).width;
      final lastPill = tester.getRect(find.byType(CoreButton).last);
      final firstPill = tester.getRect(find.byType(CoreButton).first);
      expect(lastPill.right, lessThanOrEqualTo(width));
      expect(firstPill.left, lessThan(0),
          reason: 'the leading pill starts off-screen when the row overflows');

      await tester.drag(find.byType(CoreButton).last,
          const Offset(CoreSpacing.space64 * 5, 0));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(CoreButton).first).left,
          greaterThanOrEqualTo(0));
    });

    testWidgets('anchors the trailing pill at the end edge in RTL',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(host(
        const [rate, waste, shownAs, offer],
        textDirection: TextDirection.rtl,
      ));
      await tester.pumpAndSettle();

      final width = tester.getSize(find.byType(CoreDisplayArea)).width;
      final lastPill = tester.getRect(find.byType(CoreButton).last);
      final firstPill = tester.getRect(find.byType(CoreButton).first);
      expect(lastPill.left, greaterThanOrEqualTo(0),
          reason: 'the trailing pill anchors at the end edge, the left in RTL');
      expect(firstPill.right, greaterThan(width),
          reason: 'the leading pill starts off-screen to the right');

      await tester.drag(find.byType(CoreButton).last,
          const Offset(-CoreSpacing.space64 * 5, 0));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(CoreButton).first).right,
          lessThanOrEqualTo(width));
    });

    test('resolvedDependentKeys appends the deprecated single pill', () {
      const area = CoreDisplayArea(
        closeSemanticLabel: testCloseSemanticLabel,
        historyPlaceholder: testHistoryPlaceholder,
        dependentKeys: [rate],
        dependentKeyLabel: 'O.C',
        dependentKeyValue: '16in',
      );

      final resolved = area.resolvedDependentKeys;
      expect(resolved.length, 2);
      expect(resolved.first, same(rate));
      expect(resolved.last.label, 'O.C');
      expect(resolved.last.value, '16in');
      expect(resolved.last.kind, CoreDependentKeyKind.editable);
    });

    test('resolvedDependentKeys is empty without either source', () {
      const area = CoreDisplayArea(
        closeSemanticLabel: testCloseSemanticLabel,
        historyPlaceholder: testHistoryPlaceholder,
      );
      expect(area.resolvedDependentKeys, isEmpty);
    });
  });

  group('CoreDisplayArea dependent key test keys', () {
    Widget host(List<CoreDependentKeyData> keys) => MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              value: '\$84.25',
              dependentKeys: keys,
            ),
          ),
        );

    testWidgets('pills carry calc_dep_pill_<index> by default',
        (WidgetTester tester) async {
      await tester.pumpWidget(host(const [
        CoreDependentKeyData(
          label: 'Rate',
          value: '\$14.5/sheet',
          kind: CoreDependentKeyKind.editable,
        ),
        CoreDependentKeyData(
          label: 'Waste',
          value: '10%',
          kind: CoreDependentKeyKind.editable,
        ),
      ]));

      expect(
          find.byKey(CoreDisplayArea.dependentKeyTestKey(0)), findsOneWidget);
      expect(find.byKey(const ValueKey('calc_dep_pill_1')), findsOneWidget);
      expect(
        tester
            .widget<CoreButton>(
                find.byKey(CoreDisplayArea.dependentKeyTestKey(1)))
            .semanticsLabel,
        'Waste: 10%',
      );
    });

    testWidgets('CoreDependentKeyData.testKey overrides the default and taps',
        (WidgetTester tester) async {
      var pressed = false;
      await tester.pumpWidget(host([
        CoreDependentKeyData(
          label: 'Sheet size',
          value: '48in × 94.49in',
          kind: CoreDependentKeyKind.editable,
          testKey: const ValueKey('calc_dep_pill_sheet_size'),
          onPressed: () => pressed = true,
        ),
      ]));

      expect(find.byKey(const ValueKey('calc_dep_pill_sheet_size')),
          findsOneWidget);
      expect(find.byKey(CoreDisplayArea.dependentKeyTestKey(0)), findsNothing);

      await tester.tap(find.byKey(const ValueKey('calc_dep_pill_sheet_size')));
      await tester.pumpAndSettle();
      expect(pressed, isTrue);
    });
  });

  CoreHistorySessionData session({
    String? id,
    String dateLabel = 'May 27, 2025',
    String value = '2700ft³',
    VoidCallback? onChipTap,
    CoreCalculatorChipType chipType = CoreCalculatorChipType.editable,
  }) {
    return CoreHistorySessionData(
      id: id,
      dateLabel: dateLabel,
      value: value,
      chipsList: [
        CoreCalculatorChip(
          label: 'Length',
          value: '16ft 14in',
          type: chipType,
          onTap: onChipTap,
        ),
      ],
    );
  }

  Widget buildArea({
    required List<CoreHistorySessionData> sessions,
    ValueChanged<String>? onTapped,
  }) {
    return MaterialApp(
      theme: CoreTheme.light(),
      home: Scaffold(
        body: CoreDisplayArea(
          closeSemanticLabel: testCloseSemanticLabel,
          historyPlaceholder: testHistoryPlaceholder,
          label: 'Length',
          value: '16ft 14in',
          previousSessions: sessions,
          onPreviousSessionTapped: onTapped,
          restoreSemanticsLabel:
              onTapped == null ? null : testRestoreSemanticsLabel,
        ),
      ),
    );
  }

  Future<void> revealPreviousSessions(WidgetTester tester) async {
    await tester.fling(
        find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('display_area_previous_section')), findsOneWidget);
  }

  group('CoreDisplayArea previous-session restore', () {
    testWidgets('reports the id of the session that was tapped',
        (WidgetTester tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        buildArea(
          sessions: [session(id: 'session-1')],
          onTapped: tapped.add,
        ),
      );
      await revealPreviousSessions(tester);

      await tester.tap(
        find.byKey(const Key('display_area_previous_session_session-1')),
      );
      await tester.pumpAndSettle();

      expect(tapped, ['session-1']);
    });

    testWidgets('a chip inside a restorable card cannot steal the tap',
        (WidgetTester tester) async {
      final tapped = <String>[];
      var chipTaps = 0;
      await tester.pumpWidget(
        buildArea(
          sessions: [session(id: 'session-1', onChipTap: () => chipTaps++)],
          onTapped: tapped.add,
        ),
      );
      await revealPreviousSessions(tester);

      final chip = find.descendant(
        of: find.byKey(const Key('display_area_previous_session_session-1')),
        matching: find.byType(CoreCalculatorChip),
      );
      expect(chip, findsOneWidget);

      // warnIfMissed is off because the miss is the point: the chip sits
      // under an IgnorePointer, so the card's InkWell takes the tap. Without
      // it the chip wins the gesture arena and most of the card goes dead.
      await tester.tap(chip, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(tapped, ['session-1']);
      expect(chipTaps, 0);
    });

    testWidgets('a session without an id reports nothing and is not a button',
        (WidgetTester tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        buildArea(sessions: [session()], onTapped: tapped.add),
      );
      await revealPreviousSessions(tester);

      await tester.tap(find.text('2700ft³'));
      await tester.pumpAndSettle();

      expect(tapped, isEmpty);
      // CoreCalculatorChip brings its own InkWell, so the card's absence is
      // asserted on the semantics rather than on the widget type.
      final semantics = tester.getSemantics(find.text('2700ft³'));
      expect(semantics.flagsCollection.isButton, isFalse);
    });

    testWidgets('an empty id counts as no id', (WidgetTester tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        buildArea(sessions: [session(id: '')], onTapped: tapped.add),
      );
      await revealPreviousSessions(tester);

      await tester.tap(find.text('2700ft³'));
      await tester.pumpAndSettle();

      // Reporting '' hands the consumer a value it cannot look up.
      expect(tapped, isEmpty);
      final semantics = tester.getSemantics(find.text('2700ft³'));
      expect(semantics.flagsCollection.isButton, isFalse);
    });

    testWidgets('a card can be restored from the keyboard',
        (WidgetTester tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        buildArea(sessions: [session(id: 'session-1')], onTapped: tapped.add),
      );
      await revealPreviousSessions(tester);

      // The card is an InkWell so that keyboard, D-pad and switch users can
      // reach it. An opaque GestureDetector passes every other test here.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(tapped, ['session-1']);
    });

    testWidgets('a chip inside a restorable card is not a keyboard stop',
        (WidgetTester tester) async {
      final tapped = <String>[];
      var chipTaps = 0;
      await tester.pumpWidget(
        buildArea(
          sessions: [session(id: 'session-1', onChipTap: () => chipTaps++)],
          onTapped: tapped.add,
        ),
      );
      await revealPreviousSessions(tester);

      // IgnorePointer stops the touch but not the focus: a chip carrying its
      // own onTap stays a focus stop unless ExcludeFocus removes it, and a
      // keyboard user tabbing through the cards would run a past session's
      // chip action.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
      }

      expect(tapped, ['session-1', 'session-1', 'session-1']);
      expect(chipTaps, 0);
    });

    testWidgets('a chip inside a restorable card is not its own semantics node',
        (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildArea(
          sessions: [session(id: 'session-1', onChipTap: () {})],
          onTapped: (_) {},
        ),
      );
      await revealPreviousSessions(tester);

      // ExcludeFocus takes the chip off the tab order but leaves its
      // semantics alone: without MergeSemantics a screen reader still lands
      // on a nested node flagged as an enabled button that answers nothing.
      final card = tester.getSemantics(
        find.byKey(const Key('display_area_previous_session_session-1')),
      );
      expect(card.mergeAllDescendantsIntoThisNode, isTrue);
      // Merged, not dropped: the chip's text is still announced with the
      // card. The merged text lives in the node's data, not in its own label.
      expect(card.getSemanticsData().label, contains('Length, 16ft 14in'));
      handle.dispose();
    });

    // MergeSemantics folds the chip's node into the card's, and merging
    // unions flags: a disabled chip handed the whole card its disabled state,
    // so a screen reader announced a working Restore button as unavailable.
    // The showcase draws every past-session chip disabled, and the other
    // tests here use an editable chip or none, so nothing caught it.
    testWidgets('a disabled chip does not disable the card that holds it',
        (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildArea(
          sessions: [
            session(id: 'session-1', chipType: CoreCalculatorChipType.disabled)
          ],
          onTapped: (_) {},
        ),
      );
      await revealPreviousSessions(tester);

      final card = tester
          .getSemantics(
            find.byKey(const Key('display_area_previous_session_session-1')),
          )
          .getSemanticsData();
      expect(card.flagsCollection.isButton, isTrue);
      expect(card.flagsCollection.isEnabled, ui.Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('sessions sharing an empty id are tolerated',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildArea(
          sessions: [
            session(id: '', value: '100'),
            session(id: '', value: '200'),
          ],
          onTapped: (_) {},
        ),
      );
      await revealPreviousSessions(tester);

      // An empty id is no id, so two of them are two plain cards. Asserting
      // on them would reject a caller whose backend spells "no id" as ''.
      expect(tester.takeException(), isNull);
    });

    testWidgets('a card is inert when no callback is given',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildArea(sessions: [session(id: 'session-1')]));
      await revealPreviousSessions(tester);

      expect(
        find.byKey(const Key('display_area_previous_session_session-1')),
        findsNothing,
      );
    });

    testWidgets('a tappable card is announced as a button',
        (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildArea(sessions: [session(id: 'session-1')], onTapped: (_) {}),
      );
      await revealPreviousSessions(tester);

      final semantics = tester.getSemantics(
        find.byKey(const Key('display_area_previous_session_session-1')),
      );
      expect(semantics.label, contains(testRestoreSemanticsLabel));
      expect(semantics.flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('sessions sharing an id are rejected',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildArea(
          sessions: [
            session(id: 'dup', value: '100'),
            session(id: 'dup', value: '200'),
          ],
          onTapped: (_) {},
        ),
      );
      await revealPreviousSessions(tester);

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('a restorable card needs no Material from its host',
        (WidgetTester tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          // Deliberately no Scaffold: opting into the callback must not make
          // the display area demand an ink surface it never needed before.
          home: CoreDisplayArea(
            closeSemanticLabel: testCloseSemanticLabel,
            historyPlaceholder: testHistoryPlaceholder,
            label: 'Length',
            value: '16ft 14in',
            previousSessions: [session(id: 'session-1')],
            onPreviousSessionTapped: tapped.add,
            restoreSemanticsLabel: testRestoreSemanticsLabel,
          ),
        ),
      );
      await revealPreviousSessions(tester);

      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byKey(const Key('display_area_previous_session_session-1')),
      );
      await tester.pumpAndSettle();

      expect(tapped, ['session-1']);
    });

    testWidgets('sessions sharing an id are tolerated when nothing reads them',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildArea(
          sessions: [
            session(id: 'dup', value: '100'),
            session(id: 'dup', value: '200'),
          ],
        ),
      );
      await revealPreviousSessions(tester);

      expect(tester.takeException(), isNull);
    });

    test('a tappable card must carry a semantics label', () {
      expect(
        () => CoreDisplayArea(
          closeSemanticLabel: testCloseSemanticLabel,
          historyPlaceholder: testHistoryPlaceholder,
          onPreviousSessionTapped: (_) {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('a card with an empty label stays a plain card',
        (WidgetTester tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              label: 'Length',
              value: '16ft 14in',
              // The constructor assert passes an empty string, and asserts are
              // gone in release. A button announced only by the date and value
              // it already reads out is worse than the plain card.
              restoreSemanticsLabel: '',
              onPreviousSessionTapped: tapped.add,
              previousSessions: [session(id: 'session-1')],
            ),
          ),
        ),
      );
      await revealPreviousSessions(tester);

      expect(
        find.byKey(const Key('display_area_previous_session_session-1')),
        findsNothing,
      );
      await tester.tap(find.text('2700ft³'));
      await tester.pumpAndSettle();
      expect(tapped, isEmpty);
    });
  });

  group('CoreDisplayArea empty tape trailing slot', () {
    const pillKey = Key('units_pill');
    const pill = SizedBox(
      key: pillKey,
      width: CoreSpacing.space20,
      height: CoreSpacing.space8,
    );

    Future<void> pumpArea(
      WidgetTester tester, {
      String placeholder = testHistoryPlaceholder,
      List<CoreCalculatorChip> chips = const [],
      List<CoreHistorySessionData> previousSessions = const [],
      void Function(DisplayAreaStage stage)? onStageChanged,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: placeholder,
              chipsList: chips,
              previousSessions: previousSessions,
              onStageChanged: onStageChanged,
              emptyTapeTrailing: pill,
            ),
          ),
        ),
      );
    }

    testWidgets('renders the widget at the end of the placeholder row',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await pumpArea(tester);

      expect(find.byKey(pillKey), findsOneWidget);
      final pillRect = tester.getRect(find.byKey(pillKey));
      final textRect = tester.getRect(find.text(testHistoryPlaceholder));
      final areaRect = tester.getRect(find.byType(CoreDisplayArea));
      expect(pillRect.right, areaRect.right - CoreSpacing.space4);
      expect(textRect.right, pillRect.left - CoreSpacing.space2,
          reason: 'the placeholder takes every dp left before the widget, so '
              'the widget sits at the end edge and not after the text');
    });

    testWidgets('a CoreButton pill is centred on the close icon',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      const oneLine = 'Empty';

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: oneLine,
              emptyTapeTrailing: CoreButton(
                key: pillKey,
                size: CoreButtonSize.small,
                variant: CoreButtonVariant.secondary,
                fullWidth: false,
                semanticsLabel: 'System of units: Imperial',
                onPressed: () {},
                child: const Text('Imperial'),
              ),
            ),
          ),
        ),
      );

      final pillRect = tester.getRect(find.byKey(pillKey));
      final iconRect = tester.getRect(find.byType(CoreIconWidget));
      final areaRect = tester.getRect(find.byType(CoreDisplayArea));
      final textRect = tester.getRect(find.text(oneLine));
      expect(pillRect.height, CoreSpacing.space12,
          reason: 'a small CoreButton brings its own 48 dp hit area');
      expect(pillRect.center.dy, iconRect.center.dy);
      expect(textRect.center.dy, iconRect.center.dy,
          reason: 'a one-line placeholder stays centred on the close icon');
      expect(pillRect.right, areaRect.right - CoreSpacing.space4);
    });

    testWidgets(
        'a widget taller than 48 dp starts at the top of the row and the '
        'close icon stays centred on the first 48 dp',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: 'Empty',
              emptyTapeTrailing: SizedBox(
                key: pillKey,
                width: CoreSpacing.space16,
                height: CoreSpacing.space16,
              ),
            ),
          ),
        ),
      );

      final pillRect = tester.getRect(find.byKey(pillKey));
      final iconRect = tester.getRect(find.byType(CoreIconWidget));
      expect(pillRect.height, CoreSpacing.space16);
      expect(pillRect.top, iconRect.center.dy - CoreSpacing.space6,
          reason: 'the widget starts at the row top, and the close icon is '
              'centred 24 dp below it on the first 48 dp, not on the widget');
    });

    testWidgets('is left out once the tape has a chip',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await pumpArea(
        tester,
        chips: const [
          CoreCalculatorChip(
            label: 'Length',
            value: '16ft',
            type: CoreCalculatorChipType.editable,
          ),
        ],
      );

      expect(find.byKey(pillKey), findsNothing);
    });

    testWidgets('leaves with the close row in expandedPrevious and fullScreen',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      final stages = <DisplayAreaStage>[];

      await pumpArea(
        tester,
        onStageChanged: stages.add,
        previousSessions: const [
          CoreHistorySessionData(
            dateLabel: 'May 27, 2025',
            value: '2700ft³',
            chipsList: [],
          ),
        ],
      );
      expect(find.byKey(pillKey), findsOneWidget);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(stages.last, DisplayAreaStage.expandedPrevious);
      expect(find.byKey(pillKey), findsNothing);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
      expect(stages.last, DisplayAreaStage.fullScreen);
      expect(find.byKey(pillKey), findsNothing);

      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, -200), 1000);
      await tester.pumpAndSettle();
      expect(stages.last, DisplayAreaStage.expandedPrevious);
      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, -200), 1000);
      await tester.pumpAndSettle();
      expect(stages.last, DisplayAreaStage.collapsed);
      expect(find.byKey(pillKey), findsOneWidget);
    });

    testWidgets(
        'at phone width a long placeholder wraps beside the widget, which '
        'keeps its width at the end edge', (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const ui.Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      const long = 'Here will show what you type, every chip of the tape in '
          'the order you typed it';

      await pumpArea(tester);
      final shortHeight = tester.getSize(find.text(testHistoryPlaceholder));
      await pumpArea(tester, placeholder: long);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final pillRect = tester.getRect(find.byKey(pillKey));
      final textRect = tester.getRect(find.text(long));
      final areaRect = tester.getRect(find.byType(CoreDisplayArea));
      expect(pillRect.width, CoreSpacing.space20);
      expect(pillRect.right, areaRect.right - CoreSpacing.space4);
      expect(textRect.right, pillRect.left - CoreSpacing.space2);
      expect(textRect.height, greaterThan(shortHeight.height));
    });

    testWidgets(
        'at phone width with text at twice the size the placeholder wraps '
        'beside the widget and nothing overflows', (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const ui.Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: MediaQuery.withClampedTextScaling(
              minScaleFactor: 2,
              maxScaleFactor: 2,
              child: CoreDisplayArea(
                closeSemanticLabel: testCloseSemanticLabel,
                historyPlaceholder: testHistoryPlaceholder,
                emptyTapeTrailing: CoreButton(
                  key: pillKey,
                  size: CoreButtonSize.small,
                  variant: CoreButtonVariant.secondary,
                  fullWidth: false,
                  semanticsLabel: 'System of units: Imperial',
                  onPressed: () {},
                  child: const Text('Imperial'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final pillRect = tester.getRect(find.byKey(pillKey));
      final textRect = tester.getRect(find.text(testHistoryPlaceholder));
      final iconRect = tester.getRect(find.byType(CoreIconWidget));
      final areaRect = tester.getRect(find.byType(CoreDisplayArea));
      expect(pillRect.right, areaRect.right - CoreSpacing.space4);
      expect(textRect.right, pillRect.left - CoreSpacing.space2);
      expect(textRect.left, greaterThan(iconRect.right));
      expect(textRect.height, greaterThan(pillRect.height));
    });

    testWidgets('the row is unchanged without a widget',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: const Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
            ),
          ),
        ),
      );

      final iconRect = tester.getRect(find.byType(CoreIconWidget));
      final textRect = tester.getRect(find.text(testHistoryPlaceholder));
      expect(textRect.left, greaterThan(iconRect.right));
      expect(find.byKey(pillKey), findsNothing);
    });
  });

  group('CoreDisplayArea long label', () {
    const longLabel = 'Pitch-rise per 12in run';

    Future<void> pumpArea(WidgetTester tester, String label) {
      return tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: MediaQuery.withClampedTextScaling(
              minScaleFactor: 2,
              maxScaleFactor: 2,
              child: CoreDisplayArea(
                closeSemanticLabel: testCloseSemanticLabel,
                historyPlaceholder: testHistoryPlaceholder,
                label: label,
                isTyping: true,
                value: '6in/12in',
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
        'a label longer than the row wraps at phone width with large text, '
        'and the typing dots sit beside its last line, inside the area',
        (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const ui.Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      await pumpArea(tester, 'Rise');
      final oneLineRect = tester.getRect(find.text('Rise'));
      final oneLine = oneLineRect.height;
      final dotsBelowLineCentre =
          tester.getRect(find.byType(CoreWritingDots)).center.dy -
              oneLineRect.center.dy;

      await pumpArea(tester, longLabel);
      await tester.pump();

      expect(tester.takeException(), isNull);
      final areaRect = tester.getRect(find.byType(CoreDisplayArea));
      final labelRect = tester.getRect(find.text(longLabel));
      expect(labelRect.height, greaterThan(oneLine));
      expect(labelRect.right,
          lessThanOrEqualTo(areaRect.right - CoreSpacing.space4));
      final dotsRect = tester.getRect(find.byType(CoreWritingDots));
      expect(dotsRect.right,
          lessThanOrEqualTo(areaRect.right - CoreSpacing.space4));
      expect(dotsRect.left, greaterThanOrEqualTo(labelRect.right));
      expect(dotsRect.right, lessThan(areaRect.right - CoreSpacing.space4),
          reason: 'the label box is as wide as its longest line, so the dots '
              'follow the text and are not pushed to the end of the row');
      final lastLineCentre = labelRect.bottom - oneLine / 2;
      expect(dotsRect.center.dy - lastLineCentre, dotsBelowLineCentre,
          reason: 'the dots sit beside the last line, where they sit beside '
              'a one-line label, and not between the two lines');
    });

    testWidgets('a label too long for two lines ends in an ellipsis',
        (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const ui.Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      const veryLong = 'Pitch-rise per 12in run of the roof, measured along '
          'the rafter from the wall plate to the ridge board';

      await pumpArea(tester, longLabel);
      final twoLines = tester.getSize(find.text(longLabel)).height;
      await pumpArea(tester, veryLong);
      await tester.pump();

      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(find.text(veryLong));
      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.getSize(find.text(veryLong)).height, twoLines);
    });
  });

  group('CoreDisplayArea previous-session rule', () {
    final sessions = [
      session(id: 'a', dateLabel: 'May 27, 2025', value: '2700ft³'),
      session(id: 'b', dateLabel: 'May 26, 2025', value: '1500ft³'),
      session(id: 'c', dateLabel: 'May 25, 2025', value: '800ft³'),
    ];

    Future<void> pumpFullScreen(WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      await tester.pumpWidget(buildArea(sessions: sessions, onTapped: (_) {}));
      await revealPreviousSessions(tester);
      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();
    }

    Rect cardRect(WidgetTester tester, String id) =>
        tester.getRect(find.byKey(Key('display_area_previous_session_$id')));

    testWidgets(
        'a CoreDivider in the panel colour separates the session '
        'cards in fullScreen', (WidgetTester tester) async {
      await pumpFullScreen(tester);

      final rules = find.byType(CoreDivider);
      expect(rules, findsNWidgets(sessions.length - 1));
      final elements = tester.elementList(rules).toList();
      for (final element in elements) {
        final rule = element.widget as CoreDivider;
        expect(
          rule.resolvedColor(element),
          AppColorsExtension.of(element).lineDarkOutline,
        );
      }
    });

    testWidgets(
        'the rule is one pixel tall and sits midway in the 16 dp '
        'between two cards', (WidgetTester tester) async {
      await pumpFullScreen(tester);

      final rule = tester.getRect(find.byType(CoreDivider).first);
      final above = cardRect(tester, 'a');
      final below = cardRect(tester, 'b');
      final gap = (CoreSpacing.space4 - CoreDivider.thickness) / 2;
      expect(rule.height, CoreDivider.thickness);
      expect(rule.top - above.bottom, gap);
      expect(below.top - rule.bottom, gap);
    });

    testWidgets('expandedPrevious shows the last session alone, with no rule',
        (WidgetTester tester) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      tester.view.physicalSize = const ui.Size(1100, 1600);
      await tester.pumpWidget(buildArea(sessions: sessions));
      await revealPreviousSessions(tester);

      expect(find.text('May 25, 2025'), findsOneWidget);
      expect(find.text('May 26, 2025'), findsNothing);
      expect(find.byType(CoreDivider), findsNothing);
    });
  });

  group('CoreDisplayArea collapsed tape with 48 dp chips', () {
    CoreCalculatorChip chip(String label, String value) => CoreCalculatorChip(
          label: label,
          value: value,
          type: CoreCalculatorChipType.editable,
        );

    Future<void> pumpCollapsed(
      WidgetTester tester, {
      required List<CoreCalculatorChip> chips,
      bool hasError = false,
      double width = 412,
    }) async {
      await tester.binding.setSurfaceSize(ui.Size(width, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoreDisplayArea(
                  closeSemanticLabel: testCloseSemanticLabel,
                  historyPlaceholder: testHistoryPlaceholder,
                  label: 'Length',
                  value: '12ft',
                  hasError: hasError,
                  errorMessage: 'Dimension Error',
                  errorTitle: 'Error',
                  chipsList: chips,
                  dependentKeys: [
                    CoreDependentKeyData(
                      label: 'O.C',
                      value: '16in',
                      kind: CoreDependentKeyKind.editable,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
    }

    final twoRows = [
      chip('Length', '16ft 14in'),
      chip('Width', '10ft'),
      chip('Height', '8ft'),
      chip('Weight', '20lbs'),
      chip('Volume', '100gal'),
    ];

    testWidgets(
        'with two chip rows and a dependent key, the O.C pill is fully '
        'inside the 228 dp collapsed card, with at least 8 dp under it',
        (WidgetTester tester) async {
      await pumpCollapsed(tester, chips: twoRows);

      final card = tester.getRect(find.byType(CoreDisplayArea));
      final pill = tester.getRect(
        find.byKey(CoreDisplayArea.dependentKeyTestKey(0)),
      );
      final pillTops = tester
          .widgetList(find.byKey(CoreCalculatorChip.pillKey))
          .map((w) => tester.getRect(find.byWidget(w)).top)
          .toSet();
      expect(pillTops.length, greaterThanOrEqualTo(2),
          reason: 'the tape must have two rows, or this proves nothing');
      expect(card.height, CoreSpacing.space57);
      expect(pill.bottom, lessThanOrEqualTo(card.bottom));
      expect(
          card.bottom - pill.bottom, greaterThanOrEqualTo(CoreSpacing.space2));
    });

    List<double> rowTops(WidgetTester tester, Rect card) => tester
        .widgetList(find.byType(CoreCalculatorChip))
        .map((w) => tester.getRect(find.byWidget(w)))
        .where((box) => box.top >= card.top && box.bottom <= card.bottom)
        .map((box) => box.top)
        .toSet()
        .toList()
      ..sort();

    testWidgets('in the collapsed card, the 48 dp boxes of two tape rows touch',
        (WidgetTester tester) async {
      await pumpCollapsed(tester, chips: twoRows);

      final tops =
          rowTops(tester, tester.getRect(find.byType(CoreDisplayArea)));
      expect(tops.length, 2,
          reason: 'the card must show two whole rows, or this proves nothing');
      expect(tops[1] - tops[0], CoreCalculatorChip.minTapTargetSize);
    });

    testWidgets(
        'in the expanded card, the 48 dp boxes of each tape row touch the '
        'next row', (WidgetTester tester) async {
      await pumpCollapsed(
        tester,
        chips: [
          ...twoRows,
          chip('Area', '1ft'),
          chip('Depth', '2ft'),
          chip('Rate', '3ft'),
        ],
      );
      await tester.fling(
          find.byType(CoreDisplayArea), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();

      final tops =
          rowTops(tester, tester.getRect(find.byType(CoreDisplayArea)));
      expect(tops.length, greaterThanOrEqualTo(3),
          reason: 'the expanded tape must show three rows, or this proves '
              'nothing');
      for (var row = 1; row < tops.length; row++) {
        expect(tops[row] - tops[row - 1], CoreCalculatorChip.minTapTargetSize);
      }
    });

    testWidgets(
        'with an empty tape, the close button ring starts 12 dp below the '
        'top of the collapsed card', (WidgetTester tester) async {
      await pumpCollapsed(tester, chips: const []);

      final card = tester.getRect(find.byType(CoreDisplayArea));
      final button =
          tester.getRect(find.bySemanticsLabel(testCloseSemanticLabel));
      const ringWidth = 1.5;
      expect(button.top - card.top, CoreSpacing.space3 + ringWidth);
    });

    testWidgets(
        'the close button and the first visible chip row share one '
        'centre line', (WidgetTester tester) async {
      await pumpCollapsed(tester, chips: twoRows);

      final card = tester.getRect(find.byType(CoreDisplayArea));
      final close =
          tester.getRect(find.bySemanticsLabel(testCloseSemanticLabel));
      final visibleCentres = tester
          .widgetList(find.byKey(CoreCalculatorChip.pillKey))
          .map((w) => tester.getRect(find.byWidget(w)).center.dy)
          .where((dy) => dy > card.top)
          .toList()
        ..sort();
      expect(close.center.dy, visibleCentres.first);
    });

    testWidgets(
        'with chips in the collapsed card, a tap on the close button '
        'reaches onClose', (WidgetTester tester) async {
      var closed = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: CoreDisplayArea(
              closeSemanticLabel: testCloseSemanticLabel,
              historyPlaceholder: testHistoryPlaceholder,
              onClose: () => closed++,
              chipsList: twoRows,
            ),
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel(testCloseSemanticLabel));
      await tester.pump();

      expect(closed, 1);
    });

    testWidgets(
        'the error message shares one centre line with the chip in its '
        'row', (WidgetTester tester) async {
      await pumpCollapsed(
        tester,
        chips: [chip('Width', '10ft')],
        hasError: true,
        width: 600,
      );

      final chipPill = tester.getRect(find.byKey(CoreCalculatorChip.pillKey));
      final error = tester.getRect(find
          .ancestor(
            of: find.text('Dimension Error'),
            matching: find.byType(Container),
          )
          .first);
      expect(error.left, greaterThan(chipPill.right),
          reason: 'the error must sit in the chip row, or this proves nothing');
      expect(error.center.dy, chipPill.center.dy);
    });
  });
}
