import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/press_pixels.dart';

CoreSizesTableData _table({
  String id = 'table',
  String title = 'Table title',
  List<String> columnTitles = const ['Col A', 'Col B'],
  List<CoreSizeCardData> rows = const [],
  String? addLabel = 'Add size',
  String? editLabel = 'Edit size',
  String? dragHandleLabel = 'Reorder',
  CoreKeyboardSemantics keyboardSemantics = CoreKeyboardSemantics.english,
  CoreKeyboardLabels keyboardLabels = CoreKeyboardLabels.english,
  VoidCallback? onAdd,
  void Function(CoreSizeCardData row, int index)? onEdit,
  void Function(SizeEntryResult result)? onSaved,
  void Function(String id)? onDeleted,
  void Function(int oldIndex, int newIndex)? onReordered,
  bool editable = true,
}) {
  return CoreSizesTableData(
    id: id,
    title: title,
    columns: columnTitles.map((t) => CoreSizesColumn(title: t)).toList(),
    rows: rows,
    addResultLabel: 'Add',
    editResultLabel: 'Update',
    unitOptions: const ['m', 'cm', 'mm'],
    unitGroupLabel: 'Unit',
    keyboardSemantics: keyboardSemantics,
    keyboardLabels: keyboardLabels,
    dragHandleLabel: dragHandleLabel,
    editRowSemanticsLabelBuilder: (row) => 'Edit ${row.values.first}',
    deleteRowSemanticsLabelBuilder: (row) => 'Delete ${row.values.first}',
    onAdd: onAdd,
    onEdit: onEdit,
    onSaved: editable ? (onSaved ?? (_) {}) : null,
    editLabel: editable ? editLabel : null,
    addLabel: editable ? addLabel : null,
    onDeleted: onDeleted,
    onReordered: onReordered,
  );
}

Widget _app(Widget child) => MaterialApp(
      theme: CoreTheme.light(),
      home: Scaffold(body: child),
    );

void _setTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('CoreGeometryArea – Add size', () {
    testWidgets('Add size is a 48 dp tap box with its edge 1 dp inside',
        (tester) async {
      _setTestViewport(tester);
      var addTaps = 0;

      await tester.pumpWidget(
        _app(CoreGeometryArea(
          onMediaButtonPressed: () {},
          onDocumentButtonPressed: () {},
          tables: [_table(onAdd: () => addTaps++)],
        )),
      );

      final box = tester.getRect(find.bySemanticsLabel('Add size'));
      expect(box.height, greaterThanOrEqualTo(48));

      await tester.tapAt(box.topCenter + const Offset(0, 1));
      await tester.tapAt(box.bottomCenter - const Offset(0, 1));
      await tester.pumpAndSettle();
      expect(addTaps, 2);

      await tester.tapAt(box.topCenter - const Offset(0, 2));
      await tester.pumpAndSettle();
      expect(addTaps, 2, reason: 'a tap 2 dp above the box is not on it');
    });

    for (final MapEntry(key: themeName, value: theme) in {
      'light': CoreTheme.light(),
      'dark': CoreTheme.dark(),
    }.entries) {
      testWidgets(
          'holding Add size draws a press inside its box only, '
          '$themeName', (tester) async {
        _setTestViewport(tester);
        const shotKey = Key('geometry_area_shot');
        await tester.pumpWidget(
          RepaintBoundary(
            key: shotKey,
            child: MaterialApp(
              theme: theme,
              home: Scaffold(
                body: CoreGeometryArea(
                  onMediaButtonPressed: () {},
                  onDocumentButtonPressed: () {},
                  tables: [_table(onAdd: () {})],
                ),
              ),
            ),
          ),
        );
        final shot = find.byKey(shotKey);
        final box = tester.getRect(find.bySemanticsLabel('Add size'));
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

        expect(pressed, isNotEmpty, reason: 'the press shows');
        expect(outside, isEmpty, reason: '${outside.length} px outside');
        await gesture.up();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('Tab reaches Add size, shows its focus look, and Enter adds',
        (tester) async {
      _setTestViewport(tester);
      var addTaps = 0;
      const shotKey = Key('geometry_area_shot');
      await tester.pumpWidget(
        RepaintBoundary(
          key: shotKey,
          child: _app(CoreGeometryArea(
            onMediaButtonPressed: () {},
            onDocumentButtonPressed: () {},
            tables: [_table(onAdd: () => addTaps++)],
          )),
        ),
      );
      final addSize = find.bySemanticsLabel('Add size');
      final box = tester.getRect(addSize);
      final shot = find.byKey(shotKey);
      final atRest = await BoundaryShot.take(tester, shot);
      // Which widget has focus is read from the focus tree.
      bool addSizeFocused() {
        final primaryFocus = FocusManager.instance.primaryFocus;
        if (primaryFocus == null) return false;
        final focused = primaryFocus.context;
        return focused != null &&
            find
                .descendant(
                  of: addSize,
                  matching: find.byElementPredicate((e) => e == focused),
                )
                .evaluate()
                .isNotEmpty;
      }

      var tabs = 0;
      while (!addSizeFocused() && tabs < 6) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        tabs++;
      }
      expect(addSizeFocused(), isTrue, reason: 'Tab reaches Add size');
      // Past the focus highlight's fade-in.
      await tester.pump(const Duration(milliseconds: 200));
      final focused = await BoundaryShot.take(tester, shot);
      expect(
        focused.changedFrom(atRest).where(box.contains),
        isNotEmpty,
        reason: 'the focus look shows on Add size',
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(addTaps, 1);
    });

    testWidgets(
        'Add size moves the column titles down 8 dp; without it the header '
        'is as before', (tester) async {
      _setTestViewport(tester);
      Future<double> titlesBelowHeading({String? addLabel}) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _app(CoreGeometryArea(
            onMediaButtonPressed: () {},
            onDocumentButtonPressed: () {},
            tables: [
              _table(addLabel: addLabel, onAdd: addLabel == null ? null : () {})
            ],
          )),
        );
        return tester.getRect(find.text('Col A')).top -
            tester.getRect(find.text('Table title')).top;
      }

      final without = await titlesBelowHeading();
      final withAdd = await titlesBelowHeading(addLabel: 'Add size');

      // Without the button: 24 dp heading line, 4 dp under it, the 4 dp
      // gap and the table's 4 dp top padding, as on main.
      expect(without, 36);
      // With it the header is 48 dp, and the heading is centred in it.
      expect(withAdd, without + 8);
    });

    testWidgets('the Add size node carries its label, tap and focus flags',
        (tester) async {
      final semantics = tester.ensureSemantics();
      _setTestViewport(tester);

      await tester.pumpWidget(
        _app(CoreGeometryArea(
          onMediaButtonPressed: () {},
          onDocumentButtonPressed: () {},
          tables: [_table(onAdd: () {})],
        )),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Add size')),
        matchesSemantics(
          label: 'Add size',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );

      semantics.dispose();
    });
  });
}
