import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/press_pixels.dart';

const _shotKey = Key('geometry_area_states_shot');

CoreSizesTableData _table({VoidCallback? onEdit}) => CoreSizesTableData(
      id: 'table',
      title: 'Table title',
      columns: const [CoreSizesColumn(title: 'Col A')],
      rows: const [
        CoreSizeCardData(id: 'row', values: ['12']),
      ],
      addResultLabel: 'Add',
      editResultLabel: 'Update',
      unitOptions: const ['m'],
      unitGroupLabel: 'Unit',
      keyboardSemantics: CoreKeyboardSemantics.english,
      keyboardLabels: CoreKeyboardLabels.english,
      dragHandleLabel: 'Reorder',
      editRowSemanticsLabelBuilder: (row) => 'Edit ${row.values.first}',
      deleteRowSemanticsLabelBuilder: (row) => 'Delete ${row.values.first}',
      addLabel: 'Add size',
      editLabel: 'Edit size',
      onAdd: () {},
      onEdit: (row, index) => (onEdit ?? () {})(),
      onDeleted: (_) {},
    );

CoreGeometryArea _area({
  VoidCallback? onViewAll,
  VoidCallback? onEdit,
  VoidCallback? onMedia,
  VoidCallback? onDocument,
  bool withMedia = true,
  bool withDocument = true,
}) =>
    CoreGeometryArea(
      dimensions: const [CoreDimensionData(label: 'Length', value: '2 m')],
      tables: [_table(onEdit: onEdit)],
      onViewAllAttachmentsPressed: onViewAll ?? () {},
      onMediaButtonPressed: withMedia ? onMedia ?? () {} : null,
      onDocumentButtonPressed: withDocument ? onDocument ?? () {} : null,
    );

Future<void> _pump(
  WidgetTester tester,
  Widget area, {
  ThemeData? theme,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(750, 2000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        theme: theme ?? CoreTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(body: SingleChildScrollView(child: area)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _hasFocusInside(Finder control) {
  final primaryFocus = FocusManager.instance.primaryFocus;
  if (primaryFocus == null) return false;
  final focused = primaryFocus.context;
  return focused != null &&
      find
          .descendant(
            of: control,
            matching: find.byElementPredicate((e) => e == focused),
          )
          .evaluate()
          .isNotEmpty;
}

void main() {
  group('CoreGeometryArea – every tap shows a press and takes Tab focus', () {
    testWidgets(
        'the Expand toggle is a 48 dp tap box with its edge 1 dp inside',
        (tester) async {
      await _pump(tester, _area());
      final box = tester.getRect(find.bySemanticsLabel('Expand'));
      expect(box.height, greaterThanOrEqualTo(48));

      await tester.tapAt(box.topCenter + const Offset(0, 1));
      await tester.pumpAndSettle();
      expect(find.text('Collapse'), findsOneWidget);
      await tester.tapAt(box.bottomCenter - const Offset(0, 1));
      await tester.pumpAndSettle();
      expect(find.text('Expand'), findsOneWidget);

      await tester.tapAt(box.topCenter - const Offset(0, 2));
      await tester.pumpAndSettle();
      expect(find.text('Expand'), findsOneWidget,
          reason: 'a tap 2 dp above the box is not on it');
    });

    testWidgets('View all is a 48 dp tap box with its edge 1 dp inside',
        (tester) async {
      var viewAll = 0;
      await _pump(tester, _area(onViewAll: () => viewAll++));
      final box = tester.getRect(find.bySemanticsLabel('View all'));
      expect(box.height, greaterThanOrEqualTo(48));

      await tester.tapAt(box.topCenter + const Offset(0, 1));
      await tester.tapAt(box.bottomCenter - const Offset(0, 1));
      await tester.pump();
      expect(viewAll, 2);

      await tester.tapAt(box.topCenter - const Offset(0, 2));
      await tester.pump();
      expect(viewAll, 2, reason: 'a tap 2 dp above the box is not on it');
    });

    testWidgets('the Expand and View all nodes carry tap and focus flags',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _area());

      for (final label in ['Expand', 'View all']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }

      semantics.dispose();
    });

    final controls = <String, Finder Function()>{
      'Expand': () => find.bySemanticsLabel('Expand'),
      'View all': () => find.bySemanticsLabel('View all'),
    };
    for (final MapEntry(key: name, value: control) in controls.entries) {
      for (final MapEntry(key: themeName, value: theme) in {
        'light': CoreTheme.light(),
        'dark': CoreTheme.dark(),
      }.entries) {
        testWidgets(
            'holding $name draws a press inside its box only, $themeName',
            (tester) async {
          await _pump(tester, _area(), theme: theme);
          final shot = find.byKey(_shotKey);
          final box = tester.getRect(control());
          final atRest = await BoundaryShot.take(tester, shot);

          final gesture = await tester.startGesture(box.center);
          // Past the highlight's fade-in, which starts at the press timeout.
          await tester.pump(kPressTimeout);
          await tester.pump(const Duration(milliseconds: 200));
          final held = await BoundaryShot.take(tester, shot);
          final pressed = held.changedFrom(atRest);
          // A pixel on the box's edge is anti-aliased: it counts as inside
          // when any part of it is inside.
          final outside = pressed
              .where((p) => !box.inflate(0.5 / held.pixelRatio).contains(p))
              .toList();

          expect(
            pressed.where((p) => (p - box.center).distance < 8),
            isNotEmpty,
            reason: 'the press shows under the finger',
          );
          expect(outside, isEmpty, reason: '${outside.length} px outside');
          await gesture.cancel();
          await tester.pumpAndSettle();
        });
      }
    }

    testWidgets(
        'Expand, Add size, View all, Media and Document are the area\'s Tab '
        'stops', (tester) async {
      await _pump(tester, _area());
      final stops = <FocusNode>{};

      for (var tab = 0; tab < 16; tab++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final primaryFocus = FocusManager.instance.primaryFocus;
        if (primaryFocus != null) stops.add(primaryFocus);
      }

      // Expand, Add size, View all, Media, Document.
      expect(stops, hasLength(5));
    });

    for (final MapEntry(key: name, value: control) in controls.entries) {
      testWidgets('Tab reaches $name, shows its focus look, and Enter acts',
          (tester) async {
        var acted = 0;
        await _pump(
          tester,
          CoreGeometryArea(
            dimensions: const [
              CoreDimensionData(label: 'Length', value: '2 m'),
            ],
            tables: [
              CoreSizesTableData(
                id: 'table',
                title: 'Table title',
                columns: const [CoreSizesColumn(title: 'Col A')],
                rows: const [
                  CoreSizeCardData(id: 'row', values: ['12']),
                ],
                addResultLabel: 'Add',
                editResultLabel: 'Update',
                unitOptions: const ['m'],
                unitGroupLabel: 'Unit',
                keyboardSemantics: CoreKeyboardSemantics.english,
                keyboardLabels: CoreKeyboardLabels.english,
                dragHandleLabel: 'Reorder',
                editRowSemanticsLabelBuilder: (row) => 'Edit 12',
                deleteRowSemanticsLabelBuilder: (row) => 'Delete 12',
                editLabel: 'Edit size',
                onEdit: (row, index) => acted++,
                onDeleted: (_) => acted++,
              ),
            ],
            onViewAllAttachmentsPressed: () => acted++,
          ),
        );
        final shot = find.byKey(_shotKey);
        final box = tester.getRect(control());
        final atRest = await BoundaryShot.take(tester, shot);

        var tabs = 0;
        while (!_hasFocusInside(control()) && tabs < 10) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          tabs++;
        }
        expect(_hasFocusInside(control()), isTrue, reason: 'Tab reaches $name');
        // Past the focus highlight's fade-in.
        await tester.pump(const Duration(milliseconds: 200));
        final focused = await BoundaryShot.take(tester, shot);
        final focusLook = focused.changedFrom(atRest);
        expect(
          focusLook.where(box.contains),
          isNotEmpty,
          reason: 'the focus look shows on $name',
        );
        expect(
          focusLook.where(
            (p) => !box.inflate(0.5 / focused.pixelRatio).contains(p),
          ),
          isEmpty,
          reason: 'the focus look stays inside $name, not on its row',
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        if (name == 'Expand') {
          expect(find.text('Collapse'), findsOneWidget);
        } else {
          expect(acted, 1);
        }
      });
    }
  });

  testWidgets(
      'CoreGeometryArea draws its text without the fallback style when no '
      'Material is above it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CoreTheme.light(),
        home: SingleChildScrollView(child: _area()),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('Dimensions'))
          .text
          .style!
          .decorationStyle,
      isNot(TextDecorationStyle.double),
      reason: 'no yellow double underline',
    );
  });
}
