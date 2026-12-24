import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../painted_pixels.dart';
import '../../utils/test_harness.dart';

/// CoreProgressBar (CA-1482): a 4 dp indeterminate bar that sweeps a
/// buttonSurface segment over a lineLight track, from the reading start.
void main() {
  const label = 'Searching';
  const barWidth = 320.0;
  const sweep = Duration(milliseconds: 1500);
  const quarterSweep = Duration(milliseconds: 375);
  // Pumping the last millisecond of a sweep crosses from its end into the
  // start of the next sweep.
  const lastMillisecondOfSweep = Duration(milliseconds: 1);
  const segmentWidth = barWidth * 0.4;

  /// Where the segment's left edge is, left to right, at [fraction] of a
  /// sweep: one segment width before the bar at 0, just past its end at 1,
  /// eased in and out on the way.
  double leftAt(double fraction) =>
      -segmentWidth +
      (barWidth + segmentWidth) * Curves.easeInOut.transform(fraction);

  // One instance per theme: a new ThemeData on each pump starts the
  // MaterialApp's theme animation, which would count as a running animation.
  final light = CoreTheme.light();
  final darkTheme = CoreTheme.dark();

  Widget bar({
    bool reduceMotion = false,
    TextDirection direction = TextDirection.ltr,
    double width = barWidth,
  }) {
    return Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Directionality(
          textDirection: direction,
          child: SizedBox(
            width: width,
            child: const CoreProgressBar(semanticLabel: label),
          ),
        ),
      ),
    );
  }

  /// The two rounded rects the bar draws, in order: the track, then the
  /// segment, with their paints.
  List<(RRect, Paint)> paintedRRects(WidgetTester tester) {
    final canvas = TestRecordingCanvas();
    tester
        .renderObject<RenderCustomPaint>(find.byKey(CoreProgressBar.barKey))
        .paint(TestRecordingPaintingContext(canvas), Offset.zero);
    return [
      for (final call in canvas.invocations)
        if (call.invocation.memberName == #drawRRect)
          (
            call.invocation.positionalArguments[0] as RRect,
            call.invocation.positionalArguments[1] as Paint,
          ),
    ];
  }

  RRect segment(WidgetTester tester) => paintedRRects(tester)[1].$1;

  const paintedBarKey = Key('painted_bar');

  /// The bar inside a RepaintBoundary, so a test can read what is really on
  /// screen: a painter that is not asked to repaint keeps its old pixels.
  Widget boundedBar({
    bool reduceMotion = false,
    TextDirection direction = TextDirection.ltr,
  }) =>
      RepaintBoundary(
        key: paintedBarKey,
        child: bar(reduceMotion: reduceMotion, direction: direction),
      );

  testWidgets('fills the width of a parent that lets it be narrower',
      (tester) async {
    await tester.pumpWidget(buildTestApp(
      const SizedBox(
        width: barWidth,
        child: Column(
          children: [CoreProgressBar(semanticLabel: label)],
        ),
      ),
      theme: light,
    ));

    expect(tester.getSize(find.byKey(CoreProgressBar.barKey)).width, barWidth);
  });

  testWidgets('is 4 dp high and fills the parent width', (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));

    expect(
      tester.getSize(find.byKey(CoreProgressBar.barKey)),
      const Size(barWidth, CoreSpacing.space1),
    );
  });

  for (final (name, theme) in [
    ('light', light),
    ('dark', darkTheme),
  ]) {
    testWidgets(
        'in the $name theme paints a buttonSurface segment over a full, '
        'rounded lineLight track', (tester) async {
      await tester.pumpWidget(buildTestApp(bar(), theme: theme));
      await tester.pump(quarterSweep);

      final colors = theme.coreColors;
      final [(track, trackPaint), (_, segmentPaint)] = paintedRRects(tester);
      expect(
        track,
        RRect.fromLTRBR(
          0,
          0,
          barWidth,
          CoreSpacing.space1,
          const Radius.circular(CoreSpacing.space1 / 2),
        ),
      );
      expect(trackPaint.color, isSameColorAs(colors.lineLight));
      expect(segmentPaint.color, isSameColorAs(colors.buttonSurface));
    });
  }

  testWidgets('the segment is 40% of the bar and is clipped to the track',
      (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    await tester.pump(quarterSweep);

    expect(segment(tester).width, closeTo(barWidth * 0.4, 0.001));
    expect(
      find.byKey(CoreProgressBar.barKey),
      paints
        ..rrect()
        ..save()
        ..clipRRect(rrect: paintedRRects(tester)[0].$1)
        ..rrect()
        ..restore(),
    );
  });

  testWidgets(
      'the segment sweeps from before the start to past the end, then '
      'starts again', (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));

    expect(segment(tester).right, closeTo(0, 0.001),
        reason: 'a sweep starts with the segment just before the start');

    await tester.pump(sweep ~/ 2);
    final middle = segment(tester);
    expect(middle.left, closeTo(barWidth * 0.3, 0.001),
        reason: 'half way through an eased sweep the segment is centred');
    expect(middle.right, closeTo(barWidth * 0.7, 0.001));

    await tester.pump(sweep ~/ 2 - lastMillisecondOfSweep);
    expect(segment(tester).left, closeTo(leftAt(1499 / 1500), 0.001),
        reason: 'a sweep ends with the segment just past the end');

    await tester.pump(lastMillisecondOfSweep);
    expect(segment(tester).right, closeTo(0, 0.001),
        reason: 'the next sweep starts again at the start');
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets(
      'eases in and out: a quarter into a sweep the segment has moved less '
      'than a quarter of the way', (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    final start = segment(tester).left;

    await tester.pump(quarterSweep);

    final travel = barWidth + barWidth * 0.4;
    final moved = segment(tester).left - start;
    expect(moved, lessThan(travel / 4));
    expect(moved, closeTo(travel * Curves.easeInOut.transform(0.25), 0.001));
  });

  testWidgets(
      'with less motion, a theme or direction change repaints the still bar',
      (tester) async {
    final lightColors = light.coreColors;
    final darkColors = darkTheme.coreColors;
    const insideSegment = barWidth ~/ 2;
    const pastSegment = 10;

    await tester.pumpWidget(
      buildTestApp(boundedBar(reduceMotion: true), theme: light),
    );
    expect(
        await pixelAt(tester, paintedBarKey,
            x: insideSegment, y: CoreSpacing.space1 ~/ 2),
        opaque(lightColors.buttonSurface));
    expect(
        await pixelAt(tester, paintedBarKey,
            x: pastSegment, y: CoreSpacing.space1 ~/ 2),
        opaque(lightColors.lineLight));

    await tester.pumpWidget(
      buildTestApp(boundedBar(reduceMotion: true), theme: darkTheme),
    );
    await tester.pumpAndSettle();
    expect(
        await pixelAt(tester, paintedBarKey,
            x: insideSegment, y: CoreSpacing.space1 ~/ 2),
        opaque(darkColors.buttonSurface));
    expect(
        await pixelAt(tester, paintedBarKey,
            x: pastSegment, y: CoreSpacing.space1 ~/ 2),
        opaque(darkColors.lineLight));

    await tester.pumpWidget(buildTestApp(
      boundedBar(reduceMotion: true, direction: TextDirection.rtl),
      theme: darkTheme,
    ));
    expect(
        await pixelAt(tester, paintedBarKey,
            x: insideSegment, y: CoreSpacing.space1 ~/ 2),
        opaque(darkColors.buttonSurface));
    expect(
        await pixelAt(tester, paintedBarKey,
            x: pastSegment, y: CoreSpacing.space1 ~/ 2),
        opaque(darkColors.lineLight));
  });

  testWidgets('turning on less motion repaints the segment in the middle',
      (tester) async {
    final colors = light.coreColors;
    await tester.pumpWidget(buildTestApp(boundedBar(), theme: light));
    await tester.pump(sweep * 3 ~/ 4);
    expect(
        await pixelAt(tester, paintedBarKey,
            x: barWidth ~/ 2, y: CoreSpacing.space1 ~/ 2),
        opaque(colors.lineLight),
        reason: 'three quarters into a sweep the segment is near the end');

    await tester.pumpWidget(
      buildTestApp(boundedBar(reduceMotion: true), theme: light),
    );

    expect(
        await pixelAt(tester, paintedBarKey,
            x: barWidth ~/ 2, y: CoreSpacing.space1 ~/ 2),
        opaque(colors.buttonSurface));
  });

  testWidgets(
      'turning on less motion while TickerMode is off repaints the segment '
      'in the middle', (tester) async {
    final colors = light.coreColors;
    Widget covered({required bool reduceMotion}) => buildTestApp(
          TickerMode(
            enabled: false,
            child: boundedBar(reduceMotion: reduceMotion),
          ),
          theme: light,
        );
    await tester.pumpWidget(buildTestApp(boundedBar(), theme: light));
    await tester.pump(sweep * 3 ~/ 4);
    await tester.pumpWidget(covered(reduceMotion: false));
    expect(
        await pixelAt(tester, paintedBarKey,
            x: barWidth ~/ 2, y: CoreSpacing.space1 ~/ 2),
        opaque(colors.lineLight));

    await tester.pumpWidget(covered(reduceMotion: true));

    expect(
        await pixelAt(tester, paintedBarKey,
            x: barWidth ~/ 2, y: CoreSpacing.space1 ~/ 2),
        opaque(colors.buttonSurface));
  });

  for (final (token, recolour) in [
    (
      'lineLight',
      (AppColorsExtension c) => c.copyWith(lineLight: c.textError),
    ),
    (
      'buttonSurface',
      (AppColorsExtension c) => c.copyWith(buttonSurface: c.textError),
    ),
  ]) {
    testWidgets('with less motion, a change of $token alone repaints the bar',
        (tester) async {
      final recoloured = light.copyWith(
        extensions: [recolour(light.coreColors), light.coreTypography],
      );
      await tester.pumpWidget(
        buildTestApp(boundedBar(reduceMotion: true), theme: light),
      );

      await tester.pumpWidget(
        buildTestApp(boundedBar(reduceMotion: true), theme: recoloured),
      );
      await tester.pumpAndSettle();

      final colors = recoloured.coreColors;
      expect(
          await pixelAt(tester, paintedBarKey,
              x: barWidth ~/ 2, y: CoreSpacing.space1 ~/ 2),
          opaque(colors.buttonSurface));
      expect(
          await pixelAt(tester, paintedBarKey,
              x: 10, y: CoreSpacing.space1 ~/ 2),
          opaque(colors.lineLight));
    });
  }

  testWidgets('sweeps from the left in LTR and from the right in RTL',
      (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    await tester.pump(quarterSweep);
    final quarterLeft = leftAt(0.25);
    final ltr = segment(tester);
    expect(ltr.left, closeTo(quarterLeft, 0.001),
        reason: 'left to right, the segment comes in over the left edge');
    expect(ltr.right, closeTo(quarterLeft + segmentWidth, 0.001));

    await tester.pumpWidget(buildTestApp(
      bar(direction: TextDirection.rtl),
      theme: light,
    ));
    final rtl = segment(tester);
    expect(rtl.right, closeTo(barWidth - quarterLeft, 0.001),
        reason: 'right to left, it comes in over the right edge');
    expect(rtl.left, closeTo(barWidth - quarterLeft - segmentWidth, 0.001));
  });

  testWidgets(
      'with less motion the segment stands still in the middle, and it runs '
      'again when motion comes back', (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    await tester.pump(quarterSweep);

    await tester.pumpWidget(buildTestApp(
      bar(reduceMotion: true),
      theme: light,
    ));
    const stillLeft = (barWidth - segmentWidth) / 2;
    final still = RRect.fromLTRBR(
      stillLeft,
      0,
      stillLeft + segmentWidth,
      CoreSpacing.space1,
      const Radius.circular(CoreSpacing.space1 / 2),
    );
    expect(segment(tester), still);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump(sweep ~/ 3);
    expect(segment(tester), still);

    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    expect(tester.hasRunningAnimations, isTrue);
    expect(segment(tester).left, closeTo(leftAt(0.25), 0.001),
        reason: 'the sweep goes on from where less motion stopped it');
    await tester.pump(sweep ~/ 5);
    expect(segment(tester).left, closeTo(leftAt(0.45), 0.001));
  });

  testWidgets('with less motion from the start, RTL stands still in the middle',
      (tester) async {
    await tester.pumpWidget(buildTestApp(
      bar(reduceMotion: true, direction: TextDirection.rtl),
      theme: light,
    ));

    expect(segment(tester).left, closeTo(barWidth * 0.3, 0.001));
    expect(segment(tester).right, closeTo(barWidth * 0.7, 0.001));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('pauses while TickerMode is off and runs again when it is on',
      (tester) async {
    Widget withTickers({required bool enabled}) => buildTestApp(
          TickerMode(enabled: enabled, child: bar()),
          theme: light,
        );
    await tester.pumpWidget(withTickers(enabled: true));
    await tester.pump(quarterSweep);

    await tester.pumpWidget(withTickers(enabled: false));
    final paused = segment(tester);
    expect(paused.left, closeTo(leftAt(0.25), 0.001));
    await tester.pump(quarterSweep);
    expect(segment(tester), paused);

    await tester.pumpWidget(withTickers(enabled: true));
    await tester.pump(quarterSweep);
    expect(segment(tester).left, closeTo(leftAt(0.75), 0.001),
        reason: 'a muted ticker keeps its clock: after a quarter off and a '
            'quarter on, the sweep is three quarters in, not half way');
  });

  testWidgets('removing the bar while it runs leaks no ticker', (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    await tester.pump(quarterSweep);

    await tester.pumpWidget(buildTestApp(const SizedBox(), theme: light));

    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('removing the bar disposes every animation it created',
      (tester) async {
    await tester.pumpWidget(buildTestApp(const SizedBox(), theme: light));
    final created = <Object>{};
    final disposed = <Object>{};
    void record(ObjectEvent event) {
      if (event is ObjectCreated &&
          (event.className == 'AnimationController' ||
              event.className == 'CurvedAnimation')) {
        created.add(event.object);
      } else if (event is ObjectDisposed) {
        disposed.add(event.object);
      }
    }

    FlutterMemoryAllocations.instance.addListener(record);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(record));

    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    await tester.pump(quarterSweep);
    await tester.pumpWidget(buildTestApp(const SizedBox(), theme: light));

    expect(created, hasLength(2),
        reason: 'the bar makes one controller and one curve');
    expect(created.difference(disposed), isEmpty);
  });

  testWidgets(
      'pauses under an opaque page pushed over it, and keeps running under '
      'a dialog', (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    final navigator =
        Navigator.of(tester.element(find.byType(CoreProgressBar)));

    navigator.push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
    await tester.pump();
    await tester.pump(sweep);
    expect(tester.hasRunningAnimations, isFalse);

    navigator.pop();
    await tester.pump();
    await tester.pump(sweep);
    expect(tester.hasRunningAnimations, isTrue);

    showDialog<void>(
      context: tester.element(find.byType(CoreProgressBar)),
      builder: (_) => const SizedBox(),
    );
    await tester.pump();
    await tester.pump(sweep);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('colours follow a theme switch', (tester) async {
    await tester.pumpWidget(buildTestApp(bar(), theme: light));
    await tester.pump(quarterSweep);

    await tester.pumpWidget(buildTestApp(bar(), theme: darkTheme));
    await tester.pump(kThemeAnimationDuration);

    final dark = darkTheme.coreColors;
    final [(_, trackPaint), (_, segmentPaint)] = paintedRRects(tester);
    expect(trackPaint.color, isSameColorAs(dark.lineLight));
    expect(segmentPaint.color, isSameColorAs(dark.buttonSurface));
  });

  testWidgets('takes no taps: a tap on the bar reaches the widget under it',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(buildTestApp(
      Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: const SizedBox(
              width: barWidth,
              height: CoreSpacing.space12,
            ),
          ),
          bar(),
        ],
      ),
      theme: light,
    ));

    await tester.tapAt(tester.getCenter(find.byKey(CoreProgressBar.barKey)));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('a zero-wide parent and an intrinsic-height parent throw nothing',
      (tester) async {
    await tester.pumpWidget(buildTestApp(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          bar(width: 0),
          SizedBox(
            width: barWidth,
            child: IntrinsicHeight(
              child: Row(children: [Expanded(child: bar())]),
            ),
          ),
        ],
      ),
      theme: light,
    ));
    await tester.pump(quarterSweep);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.descendant(
        of: find.byType(IntrinsicHeight),
        matching: find.byKey(CoreProgressBar.barKey),
      )),
      const Size(barWidth, CoreSpacing.space1),
    );
  });

  for (final blank in ['', '   ']) {
    testWidgets('a blank label "$blank" fails the assert', (tester) async {
      await tester.pumpWidget(buildTestApp(
        CoreProgressBar(semanticLabel: blank),
        theme: light,
      ));

      expect(
        tester.takeException(),
        isA<AssertionError>().having((e) => e.message, 'message',
            'CoreProgressBar needs a semanticLabel a screen reader can say.'),
      );
    });
  }
}
