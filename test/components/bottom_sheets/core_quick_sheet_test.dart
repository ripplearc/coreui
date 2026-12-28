import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

void main() {
  group('CoreQuickSheet Widget Tests', () {
    testWidgets('renders child widget correctly', (WidgetTester tester) async {
      const testChild = Text('Test Content');

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    child: testChild,
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Test Content'), findsOneWidget);
    });

    testWidgets('dismisses when tapping outside when isDismissible is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    isDismissible: true,
                    child: const Text('Content'),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Content'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('Content'), findsNothing);
    });

    testWidgets(
        'does not dismiss when tapping outside when isDismissible is false',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    isDismissible: false,
                    child: const Text('Content'),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Content'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('Content'), findsOneWidget);
    });

    testWidgets('can be dragged to dismiss when enableDrag is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    enableDrag: true,
                    child: const SizedBox(
                      height: 200,
                      child: Text('Content'),
                    ),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Content'), findsOneWidget);

      await tester.drag(find.text('Content'), const Offset(0, 500));
      await tester.pumpAndSettle();

      expect(find.text('Content'), findsNothing);
    });

    testWidgets('respects SafeArea when useSafeArea is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    useSafeArea: true,
                    child: const Text('Content'),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsOneWidget);
    });

    testWidgets('does not use SafeArea when useSafeArea is false',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    useSafeArea: false,
                    child: const Text('Content'),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsNothing);
    });

    testWidgets('returns value when dismissed', (WidgetTester tester) async {
      String? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await CoreQuickSheet.show<String>(
                    context: context,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop('Test Result');
                      },
                      child: const Text('Close'),
                    ),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(result, 'Test Result');
    });

    testWidgets('handles large content with Flexible child',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  CoreQuickSheet.show(
                    context: context,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: 50,
                      itemBuilder: (context, index) => ListTile(
                        title: Text('Item $index'),
                      ),
                    ),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Item 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('CoreQuickSheet fixed height', () {
    const maxHeightRatio = 0.9;
    const footerHeight = 48.0;

    double screenHeight(WidgetTester tester) =>
        tester.view.physicalSize.height / tester.view.devicePixelRatio;

    Future<void> openSheet(
      WidgetTester tester, {
      required Widget child,
      bool isFixedHeight = true,
      bool useSafeArea = false,
      double? fixedHeightRatio,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => CoreQuickSheet.show(
                  context: context,
                  isFixedHeight: isFixedHeight,
                  useSafeArea: useSafeArea,
                  fixedHeightRatio: fixedHeightRatio,
                  child: child,
                ),
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
    }

    double contentHeight(WidgetTester tester) =>
        tester.getSize(find.byKey(const Key('content'))).height;

    testWidgets('is 90% of the screen for short content',
        (WidgetTester tester) async {
      await openSheet(tester, child: const SizedBox(height: 100));

      expect(
        tester.getRect(find.byType(BottomSheet)).height,
        closeTo(screenHeight(tester) * maxHeightRatio, 0.01),
      );
    });

    testWidgets('stays 90% of the screen when the safe area has a bottom inset',
        (WidgetTester tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);

      await openSheet(
        tester,
        useSafeArea: true,
        child: const Column(
          children: [Expanded(child: SizedBox(key: Key('content')))],
        ),
      );

      expect(
        tester.getRect(find.byType(BottomSheet)).height,
        closeTo(screenHeight(tester) * maxHeightRatio, 0.01),
      );
    });

    testWidgets('is the caller\'s ratio of the screen when one is passed',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        fixedHeightRatio: 0.64,
        child: const Column(
          children: [Expanded(child: SizedBox(key: Key('content')))],
        ),
      );

      expect(
        tester.getRect(find.byType(BottomSheet)).height,
        closeTo(screenHeight(tester) * 0.64, 0.01),
      );
    });

    testWidgets('keeps the caller\'s ratio when the safe area has a bottom inset',
        (WidgetTester tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);

      await openSheet(
        tester,
        useSafeArea: true,
        fixedHeightRatio: 0.64,
        child: const Column(
          children: [Expanded(child: SizedBox(key: Key('content')))],
        ),
      );

      expect(
        tester.getRect(find.byType(BottomSheet)).height,
        closeTo(screenHeight(tester) * 0.64, 0.01),
      );
    });

    testWidgets('caps a ratio above 90% at 90% of the screen',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        fixedHeightRatio: 0.95,
        child: const SizedBox(height: 100),
      );

      expect(
        tester.getRect(find.byType(BottomSheet)).height,
        closeTo(screenHeight(tester) * maxHeightRatio, 0.01),
      );
    });

    testWidgets('a ratio without the option is an error',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        isFixedHeight: false,
        fixedHeightRatio: 0.64,
        child: const SizedBox(height: 100),
      );

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('a ratio of 0 is an error', (WidgetTester tester) async {
      await openSheet(
        tester,
        fixedHeightRatio: 0,
        child: const SizedBox(height: 100),
      );

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('keeps its height when the content changes',
        (WidgetTester tester) async {
      final showMore = ValueNotifier<bool>(false);
      await openSheet(
        tester,
        child: ValueListenableBuilder<bool>(
          valueListenable: showMore,
          builder: (context, more, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 100),
              if (more) const SizedBox(height: 200, child: Text('More')),
            ],
          ),
        ),
      );

      final before = tester.getRect(find.byType(BottomSheet));
      showMore.value = true;
      await tester.pumpAndSettle();

      expect(find.text('More'), findsOneWidget);
      expect(tester.getRect(find.byType(BottomSheet)), before);
    });

    testWidgets('a filling part grows and the footer stays at the bottom',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        fixedHeightRatio: 0.64,
        child: const Column(
          children: [
            Expanded(child: SizedBox(key: Key('content'))),
            SizedBox(height: footerHeight, child: Text('Footer')),
          ],
        ),
      );

      final sheet = tester.getRect(find.byType(BottomSheet));
      expect(sheet.height, closeTo(screenHeight(tester) * 0.64, 0.01));
      expect(tester.getRect(find.text('Footer')).bottom,
          lessThanOrEqualTo(sheet.bottom));
      expect(tester.getRect(find.byKey(const Key('content'))).bottom,
          closeTo(sheet.bottom - footerHeight, 0.01));
      expect(contentHeight(tester), greaterThan(sheet.height / 2));
    });

    testWidgets('a child that does not fill still gets all the height',
        (WidgetTester tester) async {
      const handleArea = CoreDragHandle.height;
      await openSheet(
        tester,
        fixedHeightRatio: 0.64,
        child: const Column(
          key: Key('content'),
          mainAxisSize: MainAxisSize.min,
          children: [SizedBox(height: 50)],
        ),
      );

      final sheet = tester.getRect(find.byType(BottomSheet));
      expect(contentHeight(tester), closeTo(sheet.height - handleArea, 0.01));
    });

    testWidgets('long content scrolls inside the sheet',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        fixedHeightRatio: 0.64,
        child: ListView.builder(
          key: const Key('long_list'),
          itemCount: 100,
          itemBuilder: (context, index) => SizedBox(
            height: 56,
            child: Text('Item $index'),
          ),
        ),
      );

      final sheetBefore = tester.getRect(find.byType(BottomSheet));
      expect(sheetBefore.height, closeTo(screenHeight(tester) * 0.64, 0.01));
      expect(find.text('Item 60'), findsNothing);

      await tester.drag(find.byKey(const Key('long_list')), const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(find.text('Item 0'), findsNothing);
      expect(tester.getRect(find.byType(BottomSheet)), sheetBefore);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without the option the sheet still wraps its content',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        isFixedHeight: false,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [SizedBox(key: Key('content'), height: 100)],
        ),
      );

      expect(
        tester.getRect(find.byType(BottomSheet)).height,
        lessThan(screenHeight(tester) * maxHeightRatio / 2),
      );
    });
  });

  group('CoreQuickSheet handle swipe', () {
    const phone = Size(412, 917);
    const contentKey = Key('content');
    const fastDown = Offset(0, 100);
    const fastSpeed = 1500.0;

    Future<List<Object?>> openSheet(
      WidgetTester tester, {
      Widget child = const SizedBox(key: contentKey, height: 300),
      bool enableHandleSwipe = true,
      bool enableDrag = false,
      bool isDismissible = true,
      bool isFixedHeight = false,
      bool useSafeArea = false,
      double bottomInset = 0,
    }) async {
      final results = <Object?>[];
      tester.view.physicalSize = phone;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = FakeViewPadding(bottom: bottomInset);
      tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async => results.add(
                  await CoreQuickSheet.show<Object>(
                    context: context,
                    enableDrag: enableDrag,
                    enableHandleSwipe: enableHandleSwipe,
                    isDismissible: isDismissible,
                    isFixedHeight: isFixedHeight,
                    useSafeArea: useSafeArea,
                    child: child,
                  ),
                ),
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
      return results;
    }

    Finder sheet() => find.byType(BottomSheet);

    Future<void> swipeHandle(
      WidgetTester tester, {
      Offset offset = fastDown,
      double speed = fastSpeed,
    }) async {
      await tester.fling(find.byKey(CoreDragHandle.barKey), offset, speed);
      await tester.pumpAndSettle();
    }

    Future<void> dragHandleSlowly(
      WidgetTester tester,
      List<double> steps,
    ) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(CoreDragHandle.barKey)),
      );
      var time = Duration.zero;
      for (final dy in [...steps, 0.0, 0.0]) {
        time += const Duration(milliseconds: 500);
        await gesture.moveBy(Offset(0, dy), timeStamp: time);
      }
      await gesture.up(timeStamp: time + const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    }

    testWidgets('a fast swipe down on the handle closes the sheet',
        (WidgetTester tester) async {
      final results = await openSheet(tester);
      expect(fastDown.dy, lessThan(tester.getSize(sheet()).height / 2));

      await swipeHandle(tester);

      expect(sheet(), findsNothing);
      expect(results, [null]);
    });

    testWidgets('a swipe asks the PopScope, and a second swipe asks again',
        (WidgetTester tester) async {
      final asked = <bool>[];
      await openSheet(
        tester,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) => asked.add(didPop),
          child: const SizedBox(key: contentKey, height: 300),
        ),
      );

      await swipeHandle(tester);
      expect(asked, [false]);
      expect(sheet(), findsOneWidget);

      await swipeHandle(tester);
      expect(asked, [false, false]);
      expect(sheet(), findsOneWidget);
    });

    testWidgets('each swipe reads the current PopScope answer',
        (WidgetTester tester) async {
      final hasChanges = ValueNotifier<bool>(true);
      addTearDown(hasChanges.dispose);
      await openSheet(
        tester,
        child: ValueListenableBuilder<bool>(
          valueListenable: hasChanges,
          builder: (context, changed, _) => PopScope(
            canPop: !changed,
            child: const SizedBox(key: contentKey, height: 300),
          ),
        ),
      );

      await swipeHandle(tester);
      expect(sheet(), findsOneWidget);

      hasChanges.value = false;
      await tester.pump();
      await swipeHandle(tester);
      expect(sheet(), findsNothing);
    });

    testWidgets(
        'a short swipe closes the sheet only when faster than 700 dp a second',
        (WidgetTester tester) async {
      await openSheet(tester);

      await swipeHandle(tester, speed: 690);
      expect(sheet(), findsOneWidget);

      await swipeHandle(tester, speed: 710);
      expect(sheet(), findsNothing);
    });

    testWidgets('a slow drag closes the sheet only past half its height',
        (WidgetTester tester) async {
      await openSheet(tester);
      final half = tester.getSize(sheet()).height / 2;

      await dragHandleSlowly(tester, [half - 2]);
      expect(sheet(), findsOneWidget);

      await dragHandleSlowly(tester, [half + 2]);
      expect(sheet(), findsNothing);
    });

    testWidgets('half the height includes the bottom safe area',
        (WidgetTester tester) async {
      await openSheet(tester, useSafeArea: true, bottomInset: 34);
      final height = tester.getSize(sheet()).height;
      expect(height, CoreDragHandle.height + 300 + 34);

      await dragHandleSlowly(tester, [height / 2 - 2]);
      expect(sheet(), findsOneWidget);

      await dragHandleSlowly(tester, [height / 2 + 2]);
      expect(sheet(), findsNothing);
    });

    testWidgets('a drag that goes up first still closes past half the height',
        (WidgetTester tester) async {
      await openSheet(tester);
      final half = tester.getSize(sheet()).height / 2;

      await dragHandleSlowly(tester, [-120, half - 2]);
      expect(sheet(), findsOneWidget);

      await dragHandleSlowly(tester, [-120, half + 2]);
      expect(sheet(), findsNothing);
    });

    testWidgets('two short slow drags do not add up to a close',
        (WidgetTester tester) async {
      await openSheet(tester);
      final half = tester.getSize(sheet()).height / 2;

      await dragHandleSlowly(tester, [half - 20]);
      await dragHandleSlowly(tester, [half - 20]);

      expect(sheet(), findsOneWidget);
    });

    testWidgets('a drag down and back up leaves the sheet open',
        (WidgetTester tester) async {
      await openSheet(tester);
      final half = tester.getSize(sheet()).height / 2;

      await dragHandleSlowly(tester, [half + 40, -half]);

      expect(sheet(), findsOneWidget);
    });

    testWidgets('a fast swipe up leaves the sheet open',
        (WidgetTester tester) async {
      await openSheet(tester);

      await swipeHandle(tester, offset: -fastDown);

      expect(sheet(), findsOneWidget);
    });

    testWidgets('takes a swipe over the full width and the top 48 dp',
        (WidgetTester tester) async {
      Future<bool> closesFrom(Offset Function(Rect sheet) start) async {
        await openSheet(tester);
        await tester.flingFrom(
          start(tester.getRect(sheet())),
          fastDown,
          fastSpeed,
        );
        await tester.pumpAndSettle();
        final isClosed = sheet().evaluate().isEmpty;
        await tester.pumpWidget(const SizedBox());
        return isClosed;
      }

      expect(await closesFrom((s) => s.topLeft + const Offset(2, 46)), isTrue);
      expect(
        await closesFrom((s) => s.topRight + const Offset(-2, 46)),
        isTrue,
      );
      expect(
        await closesFrom((s) => s.topCenter + const Offset(0, 50)),
        isFalse,
      );
    });

    testWidgets('a sheet shorter than the swipe area still takes the swipe',
        (WidgetTester tester) async {
      await openSheet(tester, child: const SizedBox(height: 4));
      expect(tester.getSize(sheet()).height, 48);

      await tester.flingFrom(
        tester.getRect(sheet()).bottomCenter - const Offset(0, 2),
        fastDown,
        fastSpeed,
      );
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
    });

    testWidgets('a button in the swipe area keeps its tap',
        (WidgetTester tester) async {
      var taps = 0;
      await openSheet(
        tester,
        child: SizedBox(
          height: 300,
          child: Align(
            alignment: Alignment.topCenter,
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Back'),
            ),
          ),
        ),
      );
      final sheetTop = tester.getRect(sheet()).top;
      expect(tester.getCenter(find.text('Back')).dy - sheetTop, lessThan(48));

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(sheet(), findsOneWidget);
    });

    testWidgets('a list right under the handle keeps its own drag',
        (WidgetTester tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await openSheet(
        tester,
        child: ListView.builder(
          controller: scroll,
          itemCount: 60,
          itemBuilder: (context, index) => SizedBox(
            height: 56,
            child: Text('Item $index'),
          ),
        ),
      );
      scroll.jumpTo(1000);
      await tester.pump();

      await tester.flingFrom(
        tester.getRect(sheet()).topCenter + const Offset(0, 40),
        fastDown,
        fastSpeed,
      );
      await tester.pumpAndSettle();

      expect(sheet(), findsOneWidget);
      expect(scroll.offset, lessThan(1000));
    });

    testWidgets('a swipe let go after the sheet closed does not pop the page',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: TextButton(
                        onPressed: () => CoreQuickSheet.show<void>(
                          context: context,
                          enableDrag: false,
                          enableHandleSwipe: true,
                          child: const SizedBox(key: contentKey, height: 300),
                        ),
                        child: const Text('Open Sheet'),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('Open page'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(CoreDragHandle.barKey)),
      );
      await gesture.moveBy(
        const Offset(0, 100),
        timeStamp: const Duration(milliseconds: 20),
      );
      await gesture.moveBy(
        const Offset(0, 100),
        timeStamp: const Duration(milliseconds: 40),
      );
      Navigator.of(tester.element(find.byKey(contentKey))).pop();
      await tester.pump();
      expect(find.byKey(contentKey), findsOneWidget);
      await gesture.up(timeStamp: const Duration(milliseconds: 41));
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      expect(find.text('Open Sheet'), findsOneWidget);
    });

    testWidgets('a swipe in a nested navigator closes the sheet, not the page',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (context) => Scaffold(
                        body: Center(
                          child: TextButton(
                            onPressed: () => CoreQuickSheet.show<void>(
                              context: context,
                              enableDrag: false,
                              enableHandleSwipe: true,
                              child: const SizedBox(height: 300),
                            ),
                            child: const Text('Open Sheet'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('Open page'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
      expect(sheet(), findsOneWidget);

      await swipeHandle(tester);

      expect(sheet(), findsNothing);
      expect(find.text('Open Sheet'), findsOneWidget);
    });

    testWidgets('a swipe let go under an open dialog does not close it',
        (WidgetTester tester) async {
      await openSheet(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(CoreDragHandle.barKey)),
      );
      await gesture.moveBy(
        const Offset(0, 100),
        timeStamp: const Duration(milliseconds: 20),
      );
      await gesture.moveBy(
        const Offset(0, 100),
        timeStamp: const Duration(milliseconds: 40),
      );
      showDialog<void>(
        context: tester.element(find.byKey(contentKey)),
        builder: (context) => const AlertDialog(title: Text('Discard?')),
      );
      await tester.pump();
      await gesture.up(timeStamp: const Duration(milliseconds: 41));
      await tester.pumpAndSettle();

      expect(find.text('Discard?'), findsOneWidget);
      expect(sheet(), findsOneWidget);
    });

    testWidgets('with isDismissible false the handle still closes the sheet',
        (WidgetTester tester) async {
      await openSheet(tester, isDismissible: false);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(sheet(), findsOneWidget);

      await swipeHandle(tester);
      expect(sheet(), findsNothing);
    });

    testWidgets('a fixed-height sheet takes the swipe',
        (WidgetTester tester) async {
      await openSheet(tester, isFixedHeight: true);

      await swipeHandle(tester);

      expect(sheet(), findsNothing);
    });

    testWidgets('without the option a swipe on the handle asks nothing',
        (WidgetTester tester) async {
      final asked = <bool>[];
      await openSheet(
        tester,
        enableHandleSwipe: false,
        child: PopScope(
          onPopInvokedWithResult: (didPop, _) => asked.add(didPop),
          child: const SizedBox(key: contentKey, height: 300),
        ),
      );

      await swipeHandle(tester);

      expect(asked, isEmpty);
      expect(sheet(), findsOneWidget);
    });

    testWidgets('enableHandleSwipe with enableDrag is an error',
        (WidgetTester tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        () {
          CoreQuickSheet.show<void>(
            context: context,
            enableHandleSwipe: true,
            child: const SizedBox(),
          );
        },
        throwsAssertionError,
      );
    });
  });

  group('CoreQuickSheet topGap', () {
    const phone = Size(412, 917);
    const contentKey = Key('content');

    Future<void> openSheet(
      WidgetTester tester, {
      required double contentHeight,
      double? topGap = 44,
      double statusBarHeight = 0,
      double bottomInset = 0,
      bool useSafeArea = false,
      bool isFixedHeight = false,
    }) async {
      final padding = FakeViewPadding(
        top: statusBarHeight,
        bottom: bottomInset,
      );
      tester.view.physicalSize = phone;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = padding;
      tester.view.viewPadding = padding;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => CoreQuickSheet.show<void>(
                    context: context,
                    topGap: topGap,
                    useSafeArea: useSafeArea,
                    isFixedHeight: isFixedHeight,
                    child: SingleChildScrollView(
                      child: SizedBox(key: contentKey, height: contentHeight),
                    ),
                  ),
                  child: const Text('Open Sheet'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
    }

    Rect sheetRect(WidgetTester tester) =>
        tester.getRect(find.byType(BottomSheet));

    testWidgets('a tall sheet stops topGap below the top of the screen',
        (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 2000);

      expect(sheetRect(tester).top, 44);
      expect(sheetRect(tester).bottom, phone.height);
    });

    testWidgets('a tall sheet stops below a status bar taller than topGap',
        (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 2000, statusBarHeight: 60);

      expect(sheetRect(tester).top, 60);
    });

    testWidgets('an open sheet follows a status bar that grows',
        (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 2000, statusBarHeight: 24);
      expect(sheetRect(tester).top, 44);

      tester.view.padding = const FakeViewPadding(top: 70);
      tester.view.viewPadding = const FakeViewPadding(top: 70);
      await tester.pumpAndSettle();

      expect(sheetRect(tester).top, 70);
    });

    testWidgets('a window shorter than topGap keeps the handle on screen',
        (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 2000);

      for (final windowHeight in [60.0, 40.0]) {
        tester.view.physicalSize = Size(phone.width, windowHeight);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(sheetRect(tester).height, CoreDragHandle.height);
        expect(sheetRect(tester).bottom, windowHeight);
      }
    });

    testWidgets('a topGap of 0 stops at the status bar',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        contentHeight: 2000,
        topGap: 0,
        statusBarHeight: 30,
      );

      expect(sheetRect(tester).top, 30);
    });

    testWidgets('topGap holds with a bottom safe area',
        (WidgetTester tester) async {
      await openSheet(
        tester,
        contentHeight: 2000,
        bottomInset: 34,
        useSafeArea: true,
      );

      expect(sheetRect(tester).top, 44);
      expect(sheetRect(tester).bottom, phone.height);
    });

    testWidgets('topGap holds in a nested navigator above a bottom bar',
        (WidgetTester tester) async {
      const barHeight = 80.0;
      tester.view.physicalSize = phone;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 30);
      tester.view.viewPadding = const FakeViewPadding(top: 30);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoreTheme.light(),
          home: Scaffold(
            bottomNavigationBar: const SizedBox(height: barHeight),
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => CoreQuickSheet.show<void>(
                      context: context,
                      topGap: 44,
                      child: const SingleChildScrollView(
                        child: SizedBox(height: 2000),
                      ),
                    ),
                    child: const Text('Open Sheet'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(sheetRect(tester).top, 44);
      expect(sheetRect(tester).bottom, phone.height - barHeight);
    });

    testWidgets(
        'a short sheet with topGap is as tall as its handle and content',
        (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 300);

      expect(sheetRect(tester).height, CoreDragHandle.height + 300);
      expect(sheetRect(tester).bottom, phone.height);
    });

    testWidgets('without topGap a tall sheet still stops at 90% of the screen',
        (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 2000, topGap: null);

      expect(sheetRect(tester).height, closeTo(phone.height * 0.9, 0.01));
    });

    testWidgets('topGap with isFixedHeight is an error',
        (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 300, isFixedHeight: true);

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('a negative topGap is an error', (WidgetTester tester) async {
      await openSheet(tester, contentHeight: 300, topGap: -1);

      expect(tester.takeException(), isAssertionError);
    });
  });
}
