import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/src/components/underline_text_field/underline_field_value_row.dart';

void main() {
  const rowKey = Key('row');
  const valueKey = Key('value');
  const trailingKey = Key('trailing');

  Widget row({
    double trailingWidth = 60,
    double reservedWidth = 0,
    TextDirection direction = TextDirection.ltr,
    Widget Function(Widget row)? wrap,
  }) {
    final child = UnderlineFieldValueRow(
      key: rowKey,
      reservedWidth: reservedWidth,
      value: const SizedBox(
        key: valueKey,
        width: 100,
        height: 40,
        child: Text('145'),
      ),
      trailing: SizedBox(key: trailingKey, width: trailingWidth, height: 60),
    );
    return Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: wrap == null ? SizedBox(width: 200, child: child) : wrap(child),
      ),
    );
  }

  RenderBox boxOf(WidgetTester tester) =>
      tester.renderObject<RenderBox>(find.byKey(rowKey));

  testWidgets('swaps the sides when the direction changes on rebuild',
      (tester) async {
    await tester.pumpWidget(row());
    expect(tester.getRect(find.byKey(valueKey)).left, 0);
    expect(tester.getRect(find.byKey(trailingKey)).right, 200);

    await tester.pumpWidget(row(direction: TextDirection.rtl));
    expect(tester.getRect(find.byKey(valueKey)).right, 200);
    expect(tester.getRect(find.byKey(trailingKey)).left, 0);
  });

  testWidgets('is as wide as both parts and the gap in IntrinsicWidth',
      (tester) async {
    await tester.pumpWidget(
      row(wrap: (child) => IntrinsicWidth(child: child)),
    );

    expect(tester.getSize(find.byKey(rowKey)), const Size(168, 60));

    await tester.pumpWidget(
      row(
        reservedWidth: 3,
        wrap: (child) => IntrinsicWidth(child: child),
      ),
    );

    expect(tester.getSize(find.byKey(rowKey)), const Size(171, 60));
  });

  for (final (reservedWidth, widestBeside) in [(0.0, 92.0), (3.0, 89.0)]) {
    testWidgets(
        'keeps 8 dp and $reservedWidth dp of reserved room between parts '
        'side by side', (tester) async {
      await tester.pumpWidget(
        row(trailingWidth: widestBeside, reservedWidth: reservedWidth),
      );
      expect(boxOf(tester).size.height, 60);
      expect(boxOf(tester).getMaxIntrinsicHeight(200), 60);
      expect(tester.getRect(find.byKey(valueKey)).left, 0);
      expect(tester.getRect(find.byKey(trailingKey)).right, 200);

      await tester.pumpWidget(
        row(trailingWidth: widestBeside + 1, reservedWidth: reservedWidth),
      );
      expect(boxOf(tester).size.height, 104);
      expect(boxOf(tester).getMaxIntrinsicHeight(200), 104);
    });
  }

  testWidgets('moves trailing when the reserved room changes on rebuild',
      (tester) async {
    await tester.pumpWidget(row(trailingWidth: 92));
    expect(boxOf(tester).size.height, 60);

    await tester.pumpWidget(row(trailingWidth: 92, reservedWidth: 1));
    expect(boxOf(tester).size.height, 104);
  });

  testWidgets('can shrink to its wider part', (tester) async {
    await tester.pumpWidget(row());
    expect(boxOf(tester).getMinIntrinsicWidth(double.infinity), 100);

    await tester.pumpWidget(row(trailingWidth: 120));
    expect(boxOf(tester).getMinIntrinsicWidth(double.infinity), 120);
  });

  for (final (name, trailingWidth, height, valueTop) in [
    ('side by side', 60.0, 60.0, 10.0),
    ('stacked', 120.0, 104.0, 0.0),
  ]) {
    testWidgets('answers size and baseline questions as it lays out, $name',
        (tester) async {
      await tester.pumpWidget(row(trailingWidth: trailingWidth));
      final box = boxOf(tester);
      const constraints = BoxConstraints(maxWidth: 200);

      expect(box.size, Size(200, height));
      expect(tester.getRect(find.byKey(valueKey)).top, valueTop);
      expect(box.getDryLayout(constraints), box.size);
      expect(box.getMinIntrinsicHeight(200), height);
      expect(box.getMaxIntrinsicHeight(200), height);
      final text = tester.renderObject<RenderBox>(find.text('145'));
      final textBaseline = text.getDryBaseline(
        text.constraints,
        TextBaseline.alphabetic,
      );
      expect(textBaseline, greaterThan(0));
      expect(
        box.getDryBaseline(constraints, TextBaseline.alphabetic),
        valueTop + (textBaseline as double),
      );
    });

    testWidgets('lines up on the baseline of the value, $name', (tester) async {
      await tester.pumpWidget(
        row(
          trailingWidth: trailingWidth,
          wrap: (child) => Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              SizedBox(width: 200, child: child),
              const Text('36'),
            ],
          ),
        ),
      );

      expect(
        tester.getRect(find.text('36')).top,
        tester.getRect(find.text('145')).top,
      );
    });
  }
}
