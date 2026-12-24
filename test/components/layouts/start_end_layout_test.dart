import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/src/components/layouts/start_end_layout.dart';

const _startKey = Key('start');
const _endKey = Key('end');

Widget _layout({
  double endWidth = 40,
  bool centered = false,
  double stackedGap = 12,
  TextDirection direction = TextDirection.ltr,
}) {
  return Directionality(
    textDirection: direction,
    child: Center(
      child: SizedBox(
        width: 200,
        child: StartEndLayout(
          centered: centered,
          stackedGap: stackedGap,
          start: const SizedBox(key: _startKey, height: 40),
          end: SizedBox(key: _endKey, width: endWidth, height: 20),
        ),
      ),
    ),
  );
}

void main() {
  double topGap(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_endKey)).dy -
      tester.getTopLeft(find.byKey(_startKey)).dy;

  testWidgets('moves the end when centering changes on rebuild',
      (tester) async {
    await tester.pumpWidget(_layout());
    expect(topGap(tester), 0);

    await tester.pumpWidget(_layout(centered: true));
    expect(topGap(tester), 10);
  });

  testWidgets('moves the end when the stacked gap changes on rebuild',
      (tester) async {
    await tester.pumpWidget(_layout(endWidth: 150));
    expect(topGap(tester), 40 + 12);

    await tester.pumpWidget(_layout(endWidth: 150, stackedGap: 0));
    expect(topGap(tester), 40);
  });

  testWidgets('swaps the sides when the direction changes on rebuild',
      (tester) async {
    await tester.pumpWidget(_layout());
    final ltr = tester.getRect(find.byKey(_endKey));

    await tester.pumpWidget(_layout(direction: TextDirection.rtl));
    expect(tester.getRect(find.byKey(_endKey)).left, ltr.left - 160);
  });
}
