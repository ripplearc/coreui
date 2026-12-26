import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';
import '../../utils/press_pixels.dart';

const _shotKey = Key('geometry_area_states_shot');

CoreSizesTableData _table({
  VoidCallback? onEdit,
  String Function(CoreSizeCardData row)? editLabelOf,
  String Function(CoreSizeCardData row)? deleteLabelOf,
}) =>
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
      editRowSemanticsLabelBuilder:
          editLabelOf ?? (row) => 'Edit ${row.values.first}',
      deleteRowSemanticsLabelBuilder:
          deleteLabelOf ?? (row) => 'Delete ${row.values.first}',
      addLabel: 'Add size',
      editLabel: 'Edit size',
      onAdd: () {},
      onEdit: (row, index) => (onEdit ?? () {})(),
      onDeleted: (_) {},
    );

CoreGeometryArea _area({
  VoidCallback? onViewAll,
  VoidCallback? onEdit,
  bool withMedia = true,
}) =>
    CoreGeometryArea(
      dimensions: const [CoreDimensionData(label: 'Length', value: '2 m')],
      tables: [_table(onEdit: onEdit)],
      onViewAllAttachmentsPressed: onViewAll ?? () {},
      onMediaButtonPressed: withMedia ? () {} : null,
      onDocumentButtonPressed: () {},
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

Finder get _pencil => find.byKey(CoreGeometryArea.editRowKey('table', 'row'));
Finder get _trash => find.byKey(CoreGeometryArea.deleteRowKey('table', 'row'));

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
  setUpAll(() async {
    // Label widths at large text are measured with the package font that
    // CoreTheme asks for; the test block font would give wrong widths.
    await loadPackageRoboto();
  });

  group('CoreGeometryArea – the row buttons need a label', () {
    for (final name in ['edit', 'delete']) {
      for (final text in ['', '   ']) {
        testWidgets(
            'a blank $name label from its builder fails an assert '
            '(${text.isEmpty ? 'empty' : 'spaces'})', (tester) async {
          await _pump(
            tester,
            CoreGeometryArea(
              dimensions: const [
                CoreDimensionData(label: 'Length', value: '2 m'),
              ],
              tables: [
                _table(
                  editLabelOf: name == 'edit' ? (_) => text : null,
                  deleteLabelOf: name == 'delete' ? (_) => text : null,
                ),
              ],
            ),
          );

          expect(tester.takeException(), isA<AssertionError>());
        });
      }
    }
  });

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

    testWidgets('the header, pencil and trash nodes carry tap and focus flags',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _area());

      for (final label in [
        'Expand',
        'View all',
        'Add size',
        'Edit 12',
        'Delete 12',
      ]) {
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
      'the pencil': () => _pencil,
      'the trash': () => _trash,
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

    for (final MapEntry(key: themeName, value: theme) in {
      'light': CoreTheme.light(),
      'dark': CoreTheme.dark(),
    }.entries) {
      testWidgets(
          'holding a size row draws a press inside its card only, '
          '$themeName', (tester) async {
        var edits = 0;
        await _pump(tester, _area(onEdit: () => edits++), theme: theme);
        final shot = find.byKey(_shotKey);
        final pencil = tester.getRect(_pencil);
        final trash = tester.getRect(_trash);
        // The card is 8 dp above and below its 48 dp action buttons, 12 dp in
        // from the table's left edge and 12 dp past its last button.
        final card = Rect.fromLTRB(
          CoreSpacing.space3,
          pencil.top - CoreSpacing.space2,
          trash.right + CoreSpacing.space3,
          pencil.bottom + CoreSpacing.space2,
        );
        final atRest = await BoundaryShot.take(tester, shot);

        final finger = tester.getCenter(find.text('12'));
        final gesture = await tester.startGesture(finger);
        await tester.pump(kPressTimeout);
        await tester.pump(const Duration(milliseconds: 200));
        final held = await BoundaryShot.take(tester, shot);
        final pressed = held.changedFrom(atRest);
        // The card's corners are rounded by 8 dp; the press keeps to them. A
        // pixel on the edge is anti-aliased: it counts as inside when any
        // part of it is, so within half its diagonal.
        final halfDiagonal = math.sqrt2 / 2 / held.pixelRatio;
        final cardShape = RRect.fromRectAndRadius(
          card,
          const Radius.circular(CoreSpacing.space2),
        ).inflate(halfDiagonal);
        final outside = pressed.where((p) => !cardShape.contains(p)).toList();

        expect(
          pressed.where((p) => (p - finger).distance < 8),
          isNotEmpty,
          reason: 'the press shows under the finger, not only at the corners',
        );
        expect(outside, isEmpty, reason: '${outside.length} px outside');
        await gesture.up();
        await tester.pumpAndSettle();
        expect(edits, 1, reason: 'the row tap still opens the edit');
      });
    }

    for (final MapEntry(key: name, value: control) in {
      'the pencil': () => _pencil,
      'the trash': () => _trash,
    }.entries) {
      testWidgets('holding $name draws a round press, inside its 48 dp circle',
          (tester) async {
        await _pump(tester, _area());
        final shot = find.byKey(_shotKey);
        final box = tester.getRect(control());
        final atRest = await BoundaryShot.take(tester, shot);

        final gesture = await tester.startGesture(box.center);
        await tester.pump(kPressTimeout);
        await tester.pump(const Duration(milliseconds: 200));
        final held = await BoundaryShot.take(tester, shot);
        final pressed = held.changedFrom(atRest);
        // A pixel on the circle's edge is anti-aliased: it counts as inside
        // when any part of it is, so within half its diagonal.
        final radius = box.shortestSide / 2 + math.sqrt2 / 2 / held.pixelRatio;
        final outside =
            pressed.where((p) => (p - box.center).distance > radius).toList();

        expect(pressed, isNotEmpty, reason: 'the press shows');
        expect(
          outside,
          isEmpty,
          reason: '${outside.length} px in the corners of the 48 dp box',
        );
        await gesture.cancel();
        await tester.pumpAndSettle();
      });
    }

    testWidgets(
        'a dropped size row shows its highlight border and its content does '
        'not move', (tester) async {
      var rows = const [
        CoreSizeCardData(id: 'a', values: ['A']),
        CoreSizeCardData(id: 'b', values: ['B']),
      ];
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(750, 2000);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => CoreGeometryArea(
                  onMediaButtonPressed: () {},
                  onDocumentButtonPressed: () {},
                  tables: [
                    CoreSizesTableData(
                      id: 'table',
                      title: 'Table title',
                      columns: const [CoreSizesColumn(title: 'Col A')],
                      rows: rows,
                      dragHandleLabel: 'Reorder',
                      onReordered: (from, to) => setState(() {
                        final moved = rows[from];
                        rows = [...rows]
                          ..removeAt(from)
                          ..insert(to, moved);
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final restLeft = tester.getTopLeft(find.text('A')).dx;
      final firstHandle = find.descendant(
        of: find.ancestor(
          of: find.text('A'),
          matching: find.byType(Dismissible),
        ),
        matching: find.byType(ReorderableDragStartListener),
      );
      final rowHeight = tester
          .getSize(find.ancestor(
              of: find.text('A'), matching: find.byType(Dismissible)))
          .height;

      final gesture = await tester.startGesture(tester.getCenter(firstHandle));
      await tester.pump(const Duration(milliseconds: 200));
      for (var step = 0; step < 4; step++) {
        await gesture.moveBy(Offset(0, rowHeight));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      final highlighted = await BoundaryShot.take(tester, find.byKey(_shotKey));
      expect(
        tester.getTopLeft(find.text('A')).dy,
        greaterThan(tester.getTopLeft(find.text('B')).dy),
        reason: 'A was dropped below B',
      );
      final droppedLeft = tester.getTopLeft(find.text('A')).dx;

      // The highlight clears after 500 ms.
      await tester.pump(const Duration(milliseconds: 600));
      final cleared = await BoundaryShot.take(tester, find.byKey(_shotKey));

      expect(
        highlighted.changedFrom(cleared),
        isNotEmpty,
        reason: 'the highlight border shows on the dropped row',
      );
      expect(droppedLeft, restLeft, reason: 'the border does not pad the row');
    });

    testWidgets(
        'every tap in the area is a Tab stop, and a size row adds none of '
        'its own', (tester) async {
      await _pump(tester, _area());
      final stops = <FocusNode>{};

      for (var tab = 0; tab < 16; tab++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final primaryFocus = FocusManager.instance.primaryFocus;
        if (primaryFocus != null) stops.add(primaryFocus);
      }

      // Expand, Add size, the pencil, the trash, View all, Media, Document.
      expect(stops, hasLength(7));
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

  group('CoreGeometryArea – Media and Document at large text', () {
    bool cut(WidgetTester tester, String label) => tester
        .renderObject<RenderParagraph>(find.text(label))
        .didExceedMaxLines;
    Rect button(WidgetTester tester, String label) => tester.getRect(
          find.ancestor(
              of: find.text(label), matching: find.byType(CoreButton)),
        );

    testWidgets(
        'Media and Document sit side by side at equal width at text '
        'size 1.0', (tester) async {
      await _pump(tester, _area());

      final media = button(tester, 'Media');
      final document = button(tester, 'Document');
      expect(media.top, document.top);
      expect(media.width, closeTo(document.width, 0.01));
      expect(document.left - media.right, CoreSpacing.space4);
      expect(cut(tester, 'Media') || cut(tester, 'Document'), isFalse);
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('Media and Document stack, uncut, at text size $scale',
          (tester) async {
        await _pump(tester, _area(), textScale: scale);

        expect(cut(tester, 'Media'), isFalse);
        expect(cut(tester, 'Document'), isFalse);
        final media = button(tester, 'Media');
        final document = button(tester, 'Document');
        expect(document.top, greaterThan(media.bottom),
            reason: 'Document goes under Media');
        expect(media.width, closeTo(document.width, 0.01));
        expect(tester.takeException(), isNull);
      });
    }

    for (final scale in [1.0, 2.0]) {
      testWidgets(
          'a lone Document button takes the full width at text size '
          '$scale', (tester) async {
        await _pump(tester, _area(withMedia: false), textScale: scale);

        final document = button(tester, 'Document');
        expect(
          document.width,
          closeTo(375 - 2 * CoreSpacing.space4, 0.01),
        );
        expect(cut(tester, 'Document'), isFalse);
      });
    }

    testWidgets(
        'Media and Document follow the reading direction, side by side and '
        'stacked', (tester) async {
      Widget inDirection(TextDirection direction) =>
          Directionality(textDirection: direction, child: _area());

      await _pump(tester, inDirection(TextDirection.ltr));
      expect(
        button(tester, 'Media').left,
        lessThan(button(tester, 'Document').left),
        reason: 'left to right: Media first, on the left',
      );

      await _pump(tester, inDirection(TextDirection.rtl));
      final media = button(tester, 'Media');
      final document = button(tester, 'Document');
      expect(media.left, greaterThan(document.left),
          reason: 'right to left: Media first, on the right');
      expect(media.left - document.right, CoreSpacing.space4);

      await _pump(tester, inDirection(TextDirection.rtl), textScale: 2);
      expect(
        button(tester, 'Media').top,
        lessThan(button(tester, 'Document').top),
        reason: 'stacked: Media above Document in either direction',
      );
      expect(button(tester, 'Media').width, button(tester, 'Document').width);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets(
          'the attachments row gives its size to a parent that asks first, '
          'at text size $scale', (tester) async {
        final area = CoreGeometryArea(
          onMediaButtonPressed: () {},
          onDocumentButtonPressed: () {},
        );

        await _pump(tester, area, textScale: scale);
        final box =
            tester.renderObject<RenderBox>(find.byType(CoreGeometryArea));
        expect(box.getDryLayout(box.constraints), box.size,
            reason: 'the dry layout matches the real one');
        expect(box.getMinIntrinsicHeight(box.size.width), box.size.height);
        expect(box.getMaxIntrinsicHeight(box.size.width), box.size.height);
        expect(
          box.getMinIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(box.getMaxIntrinsicWidth(double.infinity)),
        );

        for (final parent in <Widget Function(Widget)>[
          (child) => IntrinsicHeight(child: child),
          (child) => Center(child: IntrinsicWidth(child: child)),
        ]) {
          await _pump(tester, parent(area), textScale: scale);
          expect(tester.takeException(), isNull);
          expect(cut(tester, 'Media') || cut(tester, 'Document'), isFalse);
        }
      });
    }
  });

  for (final scale in [1.3, 1.5, 2.0]) {
    testWidgets(
        'a dimension card grows with the text and nothing overflows at text '
        'size $scale', (tester) async {
      await _pump(
        tester,
        const CoreGeometryArea(
          dimensions: [
            CoreDimensionData(label: 'Length', value: '2 m'),
            CoreDimensionData(label: 'Width', value: '3 m'),
          ],
        ),
        textScale: scale,
      );

      expect(tester.takeException(), isNull);
      final card = tester.getRect(find.bySemanticsLabel('Length: 2 m'));
      final value = tester.getRect(find.text('2 m'));
      expect(value.bottom, lessThanOrEqualTo(card.bottom),
          reason: 'the value is inside its card');
    });
  }

  testWidgets(
      'the Media and Document row answers a parent that asks for its baseline '
      'first', (tester) async {
    await _pump(tester, _area());
    final row = tester
        .renderObject(find.widgetWithText(CoreButton, 'Media'))
        .parent! as RenderBox;

    expect(
      row.getDryBaseline(row.constraints, TextBaseline.alphabetic),
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long dimension value stays on one line inside its card',
      (tester) async {
    const value = '1250.50ft²';
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(360, 800) * 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CoreTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: CoreGeometryArea(
              dimensions: [CoreDimensionData(label: 'Length', value: value)],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(value));
    expect(
      paragraph.size.height,
      paragraph.getMaxIntrinsicHeight(double.infinity),
    );
    final card = tester.getRect(find.bySemanticsLabel('Length: $value'));
    final shown = tester.getRect(find.text(value));
    expect(card.contains(shown.topLeft), isTrue);
    expect(card.contains(shown.bottomRight), isTrue);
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
