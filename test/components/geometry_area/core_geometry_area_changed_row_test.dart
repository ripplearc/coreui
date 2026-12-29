import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/pixel_reader.dart';

const _viewportHeight = 300.0;
const _scrollMargin = 12.0;

List<CoreSizeCardData> _rows(int count) => [
      for (var i = 0; i < count; i++)
        CoreSizeCardData(id: 'row_$i', values: ['size $i']),
    ];

CoreSizesTableData _table({
  required List<CoreSizeCardData> rows,
  CoreSizesRowChange? changedRow,
  void Function(int oldIndex, int newIndex)? onReordered,
  void Function(CoreSizeCardData row, int index)? onEdit,
}) =>
    CoreSizesTableData(
      id: 'sizes',
      title: 'Sheet quantities',
      columns: const [CoreSizesColumn(title: 'Size')],
      rows: rows,
      changedRow: changedRow,
      dragHandleLabel: 'Reorder',
      onReordered: onReordered,
      onEdit: onEdit,
      editRowSemanticsLabelBuilder:
          onEdit == null ? null : (row) => 'Edit ${row.values.first}',
    );

Widget _app(
  CoreSizesTableData table, {
  ScrollController? scroll,
  bool disableAnimations = false,
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  double viewportHeight = _viewportHeight,
}) {
  final area = CoreGeometryArea(tables: [table]);
  return MaterialApp(
    theme: theme ?? CoreTheme.light(),
    builder: (context, child) =>
        Directionality(textDirection: textDirection, child: child!),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: scroll == null
                ? area
                : SizedBox(
                    height: viewportHeight,
                    child: SingleChildScrollView(
                      controller: scroll,
                      child: area,
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}

ScrollController _scroll() {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  return controller;
}

Container _card(WidgetTester tester, String rowId) => tester.widget<Container>(
      find.byKey(CoreGeometryArea.rowCardKey('sizes', rowId)),
    );

Rect _cardRect(WidgetTester tester, String rowId) {
  final margin = _card(tester, rowId).margin! as EdgeInsets;
  return margin.deflateRect(
    tester.getRect(find.byKey(CoreGeometryArea.rowCardKey('sizes', rowId))),
  );
}

double _flashOf(WidgetTester tester, String rowId) {
  final ring = _card(tester, rowId).foregroundDecoration as BoxDecoration?;
  return ring?.border?.top.color.a ?? 0;
}

bool _isInView(WidgetTester tester, String text) {
  final row = tester.getRect(find.text(text));
  return row.top >= 0 && row.bottom <= _viewportHeight;
}

void main() {
  const change = CoreSizesRowChange(rowId: 'row_11', changeNumber: 1);

  group('CoreSizesTableData.changedRow', () {
    testWidgets(
        'scrolls a row below the view into it and flashes that row '
        'alone, once', (tester) async {
      final scroll = _scroll();
      await tester.pumpWidget(_app(_table(rows: _rows(12)), scroll: scroll));
      expect(_isInView(tester, 'size 11'), isFalse);

      await tester.pumpWidget(
        _app(_table(rows: _rows(12), changedRow: change), scroll: scroll),
      );
      expect(_flashOf(tester, 'row_11'), 1);
      expect(_flashOf(tester, 'row_10'), 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(_isInView(tester, 'size 11'), isTrue);
      expect(_flashOf(tester, 'row_11'), 1);

      await tester.pump(const Duration(milliseconds: 800));
      expect(_flashOf(tester, 'row_11'), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_flashOf(tester, 'row_11'), 0);
      expect(_isInView(tester, 'size 11'), isTrue);
    });

    testWidgets('scrolls back up to a row above the view', (tester) async {
      final scroll = _scroll();
      await tester.pumpWidget(_app(_table(rows: _rows(12)), scroll: scroll));
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pump();
      expect(_isInView(tester, 'size 0'), isFalse);

      await tester.pumpWidget(
        _app(
          _table(
            rows: _rows(12),
            changedRow:
                const CoreSizesRowChange(rowId: 'row_0', changeNumber: 1),
          ),
          scroll: scroll,
        ),
      );
      await tester.pumpAndSettle();

      expect(_isInView(tester, 'size 0'), isTrue);
    });

    testWidgets('leaves the view where it is for a row already in it',
        (tester) async {
      final scroll = _scroll();
      await tester.pumpWidget(_app(_table(rows: _rows(12)), scroll: scroll));
      scroll.jumpTo(20);
      await tester.pump();
      expect(_isInView(tester, 'size 1'), isTrue);

      await tester.pumpWidget(
        _app(
          _table(
            rows: _rows(12),
            changedRow:
                const CoreSizesRowChange(rowId: 'row_1', changeNumber: 1),
          ),
          scroll: scroll,
        ),
      );
      expect(_flashOf(tester, 'row_1'), 1);
      await tester.pumpAndSettle();

      expect(scroll.offset, 20);
    });

    for (final (name, rowId, startsAtEnd) in [
      ('in the middle', 'row_2', false),
      ('at its end', 'row_11', true),
    ]) {
      testWidgets(
          'a change to a row in view does not stop a finger that scrolls, '
          'the view $name', (tester) async {
        final scroll = _scroll();
        Widget app({CoreSizesRowChange? changedRow}) => _app(
              _table(rows: _rows(12), changedRow: changedRow),
              scroll: scroll,
            );
        await tester.pumpWidget(app());
        if (startsAtEnd) scroll.jumpTo(scroll.position.maxScrollExtent);
        final gesture = await tester.startGesture(const Offset(400, 150));
        await gesture.moveBy(const Offset(0, -50));
        await tester.pump();
        final before = scroll.offset;

        await tester.pumpWidget(
          app(changedRow: CoreSizesRowChange(rowId: rowId, changeNumber: 1)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(scroll.offset, before);
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
        expect(scroll.offset, lessThan(before));

        await gesture.up();
        await tester.pumpAndSettle();
      });
    }

    testWidgets(
        'a change to a row in view does not stop a finger that pulls a list '
        'past its start on iOS', (tester) async {
      final scroll = _scroll();
      Widget app({CoreSizesRowChange? changedRow}) => MaterialApp(
            theme: CoreTheme.light().copyWith(platform: TargetPlatform.iOS),
            home: Scaffold(
              body: ListView(
                controller: scroll,
                children: [
                  CoreGeometryArea(
                    tables: [_table(rows: _rows(20), changedRow: changedRow)],
                  ),
                ],
              ),
            ),
          );
      await tester.pumpWidget(app());
      final gesture = await tester.startGesture(const Offset(400, 150));
      await gesture.moveBy(const Offset(0, 80));
      await tester.pump();
      final before = scroll.offset;
      expect(before, isNegative);

      await tester.pumpWidget(
        app(
          changedRow: const CoreSizesRowChange(rowId: 'row_0', changeNumber: 1),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(scroll.offset, before);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);
    });

    testWidgets('a change named before its row is in the table waits for it',
        (tester) async {
      final scroll = _scroll();
      await tester.pumpWidget(_app(_table(rows: _rows(11)), scroll: scroll));
      await tester.pumpWidget(
        _app(_table(rows: _rows(11), changedRow: change), scroll: scroll),
      );
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);

      await tester.pumpWidget(
        _app(_table(rows: _rows(12), changedRow: change), scroll: scroll),
      );
      expect(_flashOf(tester, 'row_11'), 1);
      await tester.pumpAndSettle();
      expect(_isInView(tester, 'size 11'), isTrue);
    });

    testWidgets(
        'an equal change flashes nothing again, the next change of '
        'the same row does', (tester) async {
      await tester.pumpWidget(_app(_table(rows: _rows(3))));
      Future<void> show(int changeNumber) => tester.pumpWidget(
            _app(
              _table(
                rows: _rows(3),
                changedRow: CoreSizesRowChange(
                  rowId: 'row_1',
                  changeNumber: changeNumber,
                ),
              ),
            ),
          );
      await show(1);
      expect(_flashOf(tester, 'row_1'), 1);
      await tester.pumpAndSettle();

      await show(1);
      expect(_flashOf(tester, 'row_1'), 0);
      await show(2);
      expect(_flashOf(tester, 'row_1'), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('a table first built with a change flashes nothing',
        (tester) async {
      final scroll = _scroll();
      await tester.pumpWidget(
        _app(_table(rows: _rows(12), changedRow: change), scroll: scroll),
      );
      expect(_flashOf(tester, 'row_11'), 0);
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);
    });

    testWidgets(
        'with animations turned off the table jumps to the row, which '
        'still flashes', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final scroll = _scroll();
      await tester.pumpWidget(
        _app(_table(rows: _rows(12)), scroll: scroll, disableAnimations: true),
      );
      await tester.pumpWidget(
        _app(
          _table(rows: _rows(12), changedRow: change),
          scroll: scroll,
          disableAnimations: true,
        ),
      );
      await tester.pump();

      expect(_isInView(tester, 'size 11'), isTrue);
      await tester.pump(const Duration(milliseconds: 600));
      expect(_flashOf(tester, 'row_11'), 1);
      await tester.pumpAndSettle();
    });

    testWidgets(
        'the flash moves no cell of the row, and needs no scroll view '
        'around the table', (tester) async {
      await tester.pumpWidget(_app(_table(rows: _rows(3))));
      final resting = tester.getRect(find.text('size 1'));

      await tester.pumpWidget(
        _app(
          _table(
            rows: _rows(3),
            changedRow:
                const CoreSizesRowChange(rowId: 'row_1', changeNumber: 1),
          ),
        ),
      );
      expect(_flashOf(tester, 'row_1'), 1);
      expect(tester.getRect(find.text('size 1')), resting);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    for (final (name, onReordered) in [
      ('a plain table', null),
      ('a reorderable table', (int _, int __) {}),
    ]) {
      testWidgets(
          'the 2 dp ring stands outside the card on all four sides, uncut, '
          'for the first, a middle and the last row of $name', (tester) async {
        final ring = CoreTheme.light()
            .extension<AppColorsExtension>()!
            .lineHighlight
            .toARGB32();
        const boundary = Key('ring_boundary');
        Widget app(CoreSizesRowChange? changedRow) => RepaintBoundary(
              key: boundary,
              child: _app(
                _table(
                  rows: _rows(3),
                  changedRow: changedRow,
                  onReordered: onReordered,
                ),
              ),
            );
        await tester.pumpWidget(app(null));

        for (final rowId in ['row_0', 'row_1', 'row_2']) {
          await tester.pumpWidget(
            app(CoreSizesRowChange(rowId: rowId, changeNumber: 1)),
          );
          final card = _cardRect(tester, rowId);
          final outside = card.inflate(1);
          for (final (side, point) in [
            ('top', outside.topCenter),
            ('bottom', outside.bottomCenter),
            ('left', outside.centerLeft),
            ('right', outside.centerRight),
          ]) {
            expect(
              await pixelAt(tester, find.byKey(boundary), point),
              ring,
              reason: '$rowId, 1 dp outside the $side edge',
            );
          }
          for (final (side, point) in [
            ('1 dp inside the top', card.deflate(1).topCenter),
            ('3 dp outside the top', card.inflate(3).topCenter),
          ]) {
            expect(
              await pixelAt(tester, find.byKey(boundary), point),
              isNot(ring),
              reason: '$rowId, $side',
            );
          }
          await tester.pumpAndSettle();
        }
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets(
          'a row scrolled into view stops 12 dp from the edge it came in '
          'by — ${direction.name}', (tester) async {
        final scroll = _scroll();
        Widget app({CoreSizesRowChange? changedRow}) => _app(
              _table(rows: _rows(20), changedRow: changedRow),
              scroll: scroll,
              textDirection: direction,
            );
        await tester.pumpWidget(app());

        await tester.pumpWidget(app(changedRow: change));
        await tester.pumpAndSettle();
        expect(
          _cardRect(tester, 'row_11').bottom,
          moreOrLessEquals(_viewportHeight - _scrollMargin),
        );

        await tester.pumpWidget(
          app(
            changedRow:
                const CoreSizesRowChange(rowId: 'row_3', changeNumber: 2),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _cardRect(tester, 'row_3').top,
          moreOrLessEquals(_scrollMargin),
        );
      });
    }

    testWidgets(
        'a row in view but closer than 12 dp to the edge moves up to '
        '12 dp', (tester) async {
      final scroll = _scroll();
      await tester.pumpWidget(_app(_table(rows: _rows(12)), scroll: scroll));
      scroll.jumpTo(_cardRect(tester, 'row_4').bottom - _viewportHeight + 3);
      await tester.pump();
      expect(_cardRect(tester, 'row_4').bottom, _viewportHeight - 3);

      await tester.pumpWidget(
        _app(
          _table(
            rows: _rows(12),
            changedRow:
                const CoreSizesRowChange(rowId: 'row_4', changeNumber: 1),
          ),
          scroll: scroll,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        _cardRect(tester, 'row_4').bottom,
        moreOrLessEquals(_viewportHeight - _scrollMargin),
      );
    });

    for (final (platform, disableAnimations) in [
      (TargetPlatform.android, false),
      (TargetPlatform.android, true),
      (TargetPlatform.iOS, false),
      (TargetPlatform.iOS, true),
    ]) {
      testWidgets(
          'the last and the first row stop 12 dp from the edge, with no '
          'over-scroll — ${platform.name}'
          '${disableAnimations ? ', animations off' : ''}', (tester) async {
        final scroll = _scroll();
        Widget app({CoreSizesRowChange? changedRow}) => _app(
              _table(rows: _rows(12), changedRow: changedRow),
              scroll: scroll,
              disableAnimations: disableAnimations,
              theme: CoreTheme.light().copyWith(platform: platform),
            );
        await tester.pumpWidget(app());
        final end = scroll.position.maxScrollExtent;
        final offsets = <double>[];
        scroll.addListener(() => offsets.add(scroll.offset));

        await tester.pumpWidget(app(changedRow: change));
        await tester.pumpAndSettle();
        expect(
          _cardRect(tester, 'row_11').bottom,
          moreOrLessEquals(_viewportHeight - _scrollMargin),
        );

        await tester.pumpWidget(
          app(
            changedRow:
                const CoreSizesRowChange(rowId: 'row_0', changeNumber: 2),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _cardRect(tester, 'row_0').top,
          moreOrLessEquals(_scrollMargin),
        );

        expect(offsets, isNotEmpty);
        expect(offsets, everyElement(inInclusiveRange(0, end)));
      });
    }

    testWidgets('a row taller than the view shows its start', (tester) async {
      final scroll = _scroll();
      Widget app({CoreSizesRowChange? changedRow}) => _app(
            _table(rows: _rows(12), changedRow: changedRow),
            scroll: scroll,
            viewportHeight: 30,
          );
      await tester.pumpWidget(app());
      expect(_cardRect(tester, 'row_6').height, greaterThan(30));

      for (final (number, start) in [
        (1, 0.0),
        (2, scroll.position.maxScrollExtent),
      ]) {
        scroll.jumpTo(start);
        await tester.pumpWidget(
          app(
            changedRow: CoreSizesRowChange(
              rowId: 'row_6',
              changeNumber: number,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _cardRect(tester, 'row_6').top,
          moreOrLessEquals(_scrollMargin),
          reason: 'from offset $start',
        );
      }
    });

    testWidgets('a table on a page of a page view scrolls the view around it',
        (tester) async {
      final scroll = _scroll();
      Widget app({CoreSizesRowChange? changedRow}) => MaterialApp(
            theme: CoreTheme.light(),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: _viewportHeight,
                  child: SingleChildScrollView(
                    controller: scroll,
                    child: SizedBox(
                      height: 1200,
                      child: PageView(
                        children: [
                          CoreGeometryArea(
                            tables: [
                              _table(rows: _rows(12), changedRow: changedRow),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
      await tester.pumpWidget(app());
      await tester.pumpWidget(app(changedRow: change));
      await tester.pumpAndSettle();

      expect(
        _cardRect(tester, 'row_11').bottom,
        moreOrLessEquals(_viewportHeight - _scrollMargin),
      );
    });

    testWidgets('a reorderable table shows the change too', (tester) async {
      final scroll = _scroll();
      await tester.pumpWidget(
        _app(_table(rows: _rows(12), onReordered: (_, __) {}), scroll: scroll),
      );
      await tester.pumpWidget(
        _app(
          _table(
            rows: _rows(12),
            changedRow: change,
            onReordered: (_, __) {},
          ),
          scroll: scroll,
        ),
      );
      expect(_flashOf(tester, 'row_11'), 1);
      await tester.pumpAndSettle();
      expect(_isInView(tester, 'size 11'), isTrue);
    });

    testWidgets('a row that leaves while it flashes ends quietly',
        (tester) async {
      const lastRow = CoreSizesRowChange(rowId: 'row_2', changeNumber: 1);
      await tester.pumpWidget(_app(_table(rows: _rows(3))));
      await tester.pumpWidget(
        _app(_table(rows: _rows(3), changedRow: lastRow)),
      );
      await tester.pumpWidget(
        _app(_table(rows: _rows(2), changedRow: lastRow)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('size 2'), findsNothing);
    });

    testWidgets('a row the user drags has its own 1.5 dp border, no flash',
        (tester) async {
      await tester.pumpWidget(
        _app(_table(rows: _rows(3), onReordered: (_, __) {})),
      );
      BoxBorder? border() =>
          switch (_card(tester, 'row_0').foregroundDecoration) {
            BoxDecoration(:final border) => border,
            _ => null,
          };
      expect(border(), isNull);

      final card = _cardRect(tester, 'row_0');
      final gesture = await tester.startGesture(
        card.centerLeft + const Offset(12, 0),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump();
      expect(
        border(),
        Border.all(
          color:
              CoreTheme.light().extension<AppColorsExtension>()!.lineHighlight,
          width: 1.5,
        ),
      );

      await gesture.up();
      await tester.pumpAndSettle();
      expect(border(), isNull);
    });

    testWidgets('a change to the row the user drags throws nothing',
        (tester) async {
      final scroll = _scroll();
      Widget app({CoreSizesRowChange? changedRow}) => _app(
            _table(
              rows: _rows(12),
              changedRow: changedRow,
              onReordered: (_, __) {},
            ),
            scroll: scroll,
          );
      await tester.pumpWidget(app());
      final card = tester
          .getRect(find.byKey(CoreGeometryArea.rowCardKey('sizes', 'row_0')));
      final gesture = await tester.startGesture(
        card.centerLeft + const Offset(24, 0),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();

      await tester.pumpWidget(
        app(
          changedRow: const CoreSizesRowChange(rowId: 'row_0', changeNumber: 1),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('size 0'), findsOneWidget);
      expect(scroll.offset, 0);
    });

    testWidgets(
        'a table that a lazy list drops in the frame of its change '
        'throws nothing', (tester) async {
      final scroll = _scroll();
      late StateSetter setChange;
      CoreSizesRowChange? changedRow;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setChange = setState;
                return ListView(
                  controller: scroll,
                  children: [
                    CoreGeometryArea(
                      tables: [_table(rows: _rows(3), changedRow: changedRow)],
                    ),
                    for (var i = 0; i < 40; i++) const SizedBox(height: 300),
                  ],
                );
              },
            ),
          ),
        ),
      );
      expect(find.text('size 0'), findsOneWidget);

      setChange(
        () => changedRow =
            const CoreSizesRowChange(rowId: 'row_0', changeNumber: 1),
      );
      scroll.jumpTo(6000);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('size 0'), findsNothing);
      expect(scroll.offset, 6000);
    });

    testWidgets('the pencil keeps the focus while its row flashes',
        (tester) async {
      Widget app({CoreSizesRowChange? changedRow}) => _app(
            _table(
              rows: _rows(3),
              changedRow: changedRow,
              onEdit: (_, __) {},
            ),
          );
      await tester.pumpWidget(app());
      final pencil = find.descendant(
        of: find.byKey(CoreGeometryArea.editRowKey('sizes', 'row_1')),
        matching: find.byType(CoreIconWidget),
      );
      Focus.of(tester.element(pencil)).requestFocus();
      await tester.pump();
      final focused = Focus.of(tester.element(pencil));
      expect(focused.hasPrimaryFocus, isTrue);

      await tester.pumpWidget(
        app(
          changedRow: const CoreSizesRowChange(rowId: 'row_1', changeNumber: 1),
        ),
      );
      expect(_flashOf(tester, 'row_1'), 1);
      expect(FocusManager.instance.primaryFocus, focused);
      await tester.pumpAndSettle();
      expect(_flashOf(tester, 'row_1'), 0);
      expect(FocusManager.instance.primaryFocus, focused);
    });

    for (final (name, theme) in [
      ('light', CoreTheme.light()),
      ('dark', CoreTheme.dark()),
    ]) {
      testWidgets('the row stays readable while it flashes — $name',
          (tester) async {
        await tester.pumpWidget(_app(_table(rows: _rows(3)), theme: theme));
        await tester.pumpWidget(
          _app(
            _table(
              rows: _rows(3),
              changedRow:
                  const CoreSizesRowChange(rowId: 'row_1', changeNumber: 1),
            ),
            theme: theme,
          ),
        );
        final fill = tester.widget<Ink>(
          find.descendant(
            of: find.byKey(CoreGeometryArea.rowCardKey('sizes', 'row_1')),
            matching: find.byType(Ink),
          ),
        );
        final colors = [
          if (fill.decoration case BoxDecoration(:final color?)) color,
          if (tester.widget<Text>(find.text('size 1')).style
              case TextStyle(:final color?))
            color,
        ];
        expect(colors, hasLength(2));
        expect(
          colors.first,
          theme.extension<AppColorsExtension>()!.backgroundBlueMid,
        );
        final luminances = [
          for (final color in colors) color.computeLuminance(),
        ]..sort();
        expect(
          (luminances.last + 0.05) / (luminances.first + 0.05),
          greaterThanOrEqualTo(4.5),
        );
        await tester.pumpAndSettle();
      });
    }
  });

  test('a change is equal to one with the same row and number only', () {
    // ignore: prefer_const_constructors
    final same = CoreSizesRowChange(rowId: 'row_11', changeNumber: 1);
    expect(same, change);
    expect(same.hashCode, change.hashCode);
    expect(
      const CoreSizesRowChange(rowId: 'row_11', changeNumber: 2),
      isNot(change),
    );
    expect(
      const CoreSizesRowChange(rowId: 'row_1', changeNumber: 1),
      isNot(change),
    );
  });
}
