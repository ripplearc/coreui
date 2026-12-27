import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../load_fonts.dart';

const Key _backKey = Key('back');
const Key _pillKey = Key('pill');
const Key _bodyKey = Key('body');
const Key _searchKey = Key('search');
const Key _moreKey = Key('more');
const Key _boundaryKey = Key('boundary');

const String _shortTitle = 'What Judy gets';
const String _twoLineTitle = 'What Bartholomew Montgomery gets';
const String _threeLineTitle = 'What Bartholomew Montgomery, Alexandra '
    'Richardson and Christopher Worthington get';

final ThemeData _theme = CoreTheme.light().copyWith(
  textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Roboto'),
);

final ThemeData _darkTheme = CoreTheme.dark().copyWith(
  textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Roboto'),
);

final AppColorsExtension _colors = AppColorsExtension.create();

Widget _back({VoidCallback? onTap}) => CoreIconWidget(
      key: _backKey,
      icon: CoreIcons.backspaceLeft,
      size: CoreIconSize.size24,
      padding: const EdgeInsets.all(CoreSpacing.space3),
      semanticLabel: 'Back',
      onTap: onTap ?? () {},
    );

Widget _pill([String label = 'Draft']) => CoreStatusBadge(
      key: _pillKey,
      label: label,
      variant: CoreStatusBadgeVariant.neutral,
    );

Widget _action(Key key, String label, {VoidCallback? onTap}) => CoreIconWidget(
      key: key,
      icon: CoreIcons.search,
      size: CoreIconSize.size24,
      padding: const EdgeInsets.all(CoreSpacing.space3),
      semanticLabel: label,
      onTap: onTap ?? () {},
    );

CoreAppBar _previewBar({
  String title = _shortTitle,
  Widget? leading,
  List<Widget>? actions,
}) =>
    CoreAppBar(
      wrapTitle: true,
      titleText: title,
      elevation: CoreAppBarElevation.none,
      height: CoreSpacing.space12,
      titleSpacing: CoreSpacing.space2,
      padding: const EdgeInsetsDirectional.only(
        top: CoreSpacing.space2,
        bottom: CoreSpacing.space2,
        end: CoreSpacing.space4,
      ),
      leading: leading ?? _back(),
      actions: actions ?? [_pill()],
    );

Widget _app(
  Widget home, {
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? _theme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Directionality(
        textDirection: direction,
        child: child ?? const SizedBox.shrink(),
      ),
    ),
    home: home,
  );
}

Future<void> _pumpBar(
  WidgetTester tester,
  CoreAppBar bar, {
  double width = 412,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      Scaffold(appBar: bar, body: const SizedBox.expand(key: _bodyKey)),
      textScale: textScale,
      direction: direction,
      theme: theme,
    ),
  );
  await tester.pumpAndSettle();
}

Rect _bar(WidgetTester tester) => tester.getRect(find.byType(CoreAppBar));

Rect _title(WidgetTester tester, String title) =>
    tester.getRect(find.text(title));

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

int _lines(WidgetTester tester, String title) {
  final paragraph = _paragraph(tester, title);
  final lineHeight = paragraph.textScaler.scale(18) * 26 / 18;
  return (paragraph.size.height / lineHeight).round();
}

bool _drawsEveryLine(WidgetTester tester, String text) {
  final paragraph = _paragraph(tester, text);
  final full = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
  )..layout(maxWidth: paragraph.size.width);
  final whole =
      !paragraph.didExceedMaxLines && paragraph.size.height >= full.height;
  full.dispose();
  return whole;
}

SystemUiOverlayStyle _overlayStyle(WidgetTester tester) => tester
    .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.descendant(
        of: find.byType(CoreAppBar),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      ),
    )
    .value;

Material _surface(WidgetTester tester, Color color) => tester.widget<Material>(
      find.descendant(
        of: find.byType(CoreAppBar),
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.color == color,
        ),
      ),
    );

Future<Uint8List> _boundaryPixels(WidgetTester tester) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_boundaryKey));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data?.buffer.asUint8List();
  });
  return bytes ?? Uint8List(0);
}

List<String> _readingOrder(WidgetTester tester) => tester.semantics
    .simulatedAccessibilityTraversal()
    .map((node) => node.label)
    .where((label) => label.isNotEmpty)
    .toList();

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  group('CoreAppBar wrapTitle content', () {
    testWidgets('a bar with no title is as tall as height', (tester) async {
      await _pumpBar(tester, const CoreAppBar(wrapTitle: true));
      expect(_bar(tester).height, CoreSpacing.space14);

      await _pumpBar(
        tester,
        const CoreAppBar(wrapTitle: true, height: CoreSpacing.space16),
      );
      expect(_bar(tester).height, CoreSpacing.space16);
    });

    testWidgets('an empty titleText keeps the bar at height', (tester) async {
      await _pumpBar(
        tester,
        const CoreAppBar(wrapTitle: true, titleText: ''),
      );

      expect(_bar(tester).height, CoreSpacing.space14);
    });

    testWidgets('trailing spaces add no line', (tester) async {
      const spaced = '$_shortTitle                                        ';
      await _pumpBar(tester, _previewBar(title: spaced), width: 320);

      expect(_lines(tester, spaced), 1);
      expect(_bar(tester).height, 64);
    });

    testWidgets('a long title wraps and the bar grows to fit all of it',
        (tester) async {
      final title = List.filled(8, _twoLineTitle).join(' ');
      await _pumpBar(tester, _previewBar(title: title));

      expect(_lines(tester, title), greaterThan(4));
      expect(_drawsEveryLine(tester, title), isTrue);
      expect(
        _bar(tester).height,
        _title(tester, title).height + CoreSpacing.space4,
      );
    });

    testWidgets('a word wider than the line breaks and is drawn in full',
        (tester) async {
      final word = 'Kitchenextensionandloftconversion' * 2;
      await _pumpBar(tester, _previewBar(title: word), width: 320);

      expect(tester.takeException(), isNull);
      expect(_lines(tester, word), greaterThan(1));
      expect(_drawsEveryLine(tester, word), isTrue);
      expect(_title(tester, word).right, lessThanOrEqualTo(320 - 16));
    });

    testWidgets('a pill too wide for the longest word moves under the title',
        (tester) async {
      const label = 'Sent April 22, 2025, revised';
      await _pumpBar(
        tester,
        _previewBar(title: _twoLineTitle, actions: [_pill(label)]),
        width: 320,
      );
      final pill = tester.getRect(find.byKey(_pillKey));

      expect(pill.top, _title(tester, _twoLineTitle).bottom + 8);
      expect(pill.right, 320 - 16);
      expect(pill.bottom, _bar(tester).bottom - 8);
      expect(_drawsEveryLine(tester, label), isTrue);
    });

    testWidgets(
        'with no leading and no actions the title keeps 16 dp at each '
        'side', (tester) async {
      await _pumpBar(
        tester,
        const CoreAppBar(wrapTitle: true, titleText: _threeLineTitle),
        width: 320,
      );
      final title = _title(tester, _threeLineTitle);

      expect(title.left, 16);
      expect(title.right, 320 - 16);
    });

    testWidgets(
        'with several actions each keeps 48 dp and the title wraps '
        'before them', (tester) async {
      await _pumpBar(
        tester,
        _previewBar(
          title: _twoLineTitle,
          actions: [
            _action(_searchKey, 'Search'),
            _action(_moreKey, 'More'),
            _pill(),
          ],
        ),
      );
      final search = tester.getRect(find.byKey(_searchKey));
      final more = tester.getRect(find.byKey(_moreKey));

      expect(search.size.shortestSide, greaterThanOrEqualTo(48));
      expect(more.size.shortestSide, greaterThanOrEqualTo(48));
      expect(_title(tester, _twoLineTitle).right,
          lessThanOrEqualTo(search.left - 8));
      expect(_drawsEveryLine(tester, _twoLineTitle), isTrue);
    });

    testWidgets('a broken word with no actions adds no space under the title',
        (tester) async {
      final word = 'Kitchenextensionandloftconversion' * 2;
      await _pumpBar(
        tester,
        CoreAppBar(wrapTitle: true, titleText: word),
        width: 320,
      );

      expect(
        _bar(tester).height,
        _title(tester, word).height + CoreSpacing.space4,
      );
    });

    testWidgets('an action taller than the title makes the bar grow',
        (tester) async {
      await _pumpBar(
        tester,
        const CoreAppBar(
          wrapTitle: true,
          titleText: 'Projects',
          actions: [
            SizedBox(key: _searchKey, width: 48, height: 80),
          ],
        ),
      );

      expect(_bar(tester).height, 80);
      expect(tester.getRect(find.byKey(_searchKey)).top, _bar(tester).top);
      expect(_title(tester, 'Projects').center.dy, _bar(tester).center.dy);
    });

    testWidgets('a tall bar shares its spare height above and below a stack',
        (tester) async {
      await _pumpBar(
        tester,
        CoreAppBar(
          wrapTitle: true,
          titleText: _twoLineTitle,
          height: 240,
          actions: [_pill('Sent April 22, 2025')],
        ),
        width: 200,
      );
      final title = _title(tester, _twoLineTitle);
      final pill = tester.getRect(find.byKey(_pillKey));
      final above = title.top - _bar(tester).top;

      expect(_bar(tester).height, 240);
      expect(pill.top, title.bottom + 8);
      expect(above, greaterThan(8));
      expect(_bar(tester).bottom - pill.bottom, above);
    });

    testWidgets('actions on two lines keep to the end and centre on their line',
        (tester) async {
      await _pumpBar(
        tester,
        const CoreAppBar(
          wrapTitle: true,
          titleText: 'Projects',
          actions: [
            SizedBox(key: _searchKey, width: 100, height: 48),
            SizedBox(key: _moreKey, width: 100, height: 20),
            SizedBox(key: _pillKey, width: 250, height: 20),
          ],
        ),
        width: 320,
      );
      final first = tester.getRect(find.byKey(_searchKey));
      final second = tester.getRect(find.byKey(_moreKey));
      final third = tester.getRect(find.byKey(_pillKey));

      expect(second.center.dy, first.center.dy);
      expect(second.right, 320);
      expect(third.top, greaterThanOrEqualTo(first.bottom));
      expect(third.right, 320);
    });

    testWidgets('the title starts where the one-line bar starts it',
        (tester) async {
      final themed = _theme.copyWith(
        appBarTheme: const AppBarTheme(
          titleSpacing: CoreSpacing.space6,
          leadingWidth: CoreSpacing.space16,
        ),
      );
      final cases = <({Widget? leading, double? spacing, ThemeData theme})>[
        (leading: _back(), spacing: null, theme: _theme),
        (leading: _back(), spacing: CoreSpacing.space2, theme: _theme),
        (leading: null, spacing: null, theme: _theme),
        (leading: _back(), spacing: null, theme: themed),
      ];

      for (final (:leading, :spacing, :theme) in cases) {
        final starts = <double>[];
        for (final wraps in [false, true]) {
          await _pumpBar(
            tester,
            CoreAppBar(
              wrapTitle: wraps,
              titleText: 'Projects',
              leading: leading,
              titleSpacing: spacing,
            ),
            theme: theme,
          );
          starts.add(_title(tester, 'Projects').left);
        }

        expect(starts.last, starts.first);
      }
    });
  });

  group('CoreAppBar wrapTitle rebuilds', () {
    testWidgets('shrinks back to height when the title gets short again',
        (tester) async {
      await _pumpBar(tester, _previewBar(title: _threeLineTitle));
      expect(_bar(tester).height, 94);

      await _pumpBar(tester, _previewBar());
      expect(_bar(tester).height, 64);
      expect(tester.getTopLeft(find.byKey(_bodyKey)).dy, 64);
    });

    testWidgets('a wider pill on rebuild re-wraps the title', (tester) async {
      const title = 'What Bartholomew Lee gets';
      await _pumpBar(tester, _previewBar(title: title));
      expect(_lines(tester, title), 1);

      await _pumpBar(
        tester,
        _previewBar(title: title, actions: [_pill('Sent April 22, 2025')]),
      );

      expect(_lines(tester, title), 2);
      expect(
        tester.getRect(find.byKey(_pillKey)).left,
        greaterThanOrEqualTo(_title(tester, title).right),
      );
    });

    testWidgets('switching wrapTitle off returns the one-line bar',
        (tester) async {
      await _pumpBar(tester, _previewBar(title: _threeLineTitle));
      expect(_bar(tester).height, 94);

      await _pumpBar(
        tester,
        CoreAppBar(titleText: _threeLineTitle, leading: _back()),
      );

      expect(_bar(tester).height, CoreSpacing.space14);
      expect(_paragraph(tester, _threeLineTitle).didExceedMaxLines, isTrue);
    });

    testWidgets('new bar padding moves the stacked pill with it',
        (tester) async {
      for (final vertical in [CoreSpacing.space2, 0.0]) {
        await _pumpBar(
          tester,
          CoreAppBar(
            wrapTitle: true,
            titleText: _twoLineTitle,
            padding: EdgeInsets.symmetric(vertical: vertical),
            actions: [_pill('Sent April 22, 2025')],
          ),
          width: 200,
        );
        final pill = tester.getRect(find.byKey(_pillKey));

        expect(pill.top, _title(tester, _twoLineTitle).bottom + 8);
        expect(pill.bottom, _bar(tester).bottom - 8);
      }
    });

    testWidgets('a new text direction mirrors the bar on rebuild',
        (tester) async {
      await _pumpBar(tester, _previewBar());
      expect(tester.getRect(find.byKey(_backKey)).left, 0);

      await _pumpBar(tester, _previewBar(), direction: TextDirection.rtl);

      expect(tester.getRect(find.byKey(_backKey)).right, 412);
      expect(tester.getRect(find.byKey(_pillKey)).left, 16);
    });
  });

  group('CoreAppBar wrapTitle sizes', () {
    testWidgets('back stays 56 by height, centred on a three-line title',
        (tester) async {
      await _pumpBar(tester, _previewBar(title: _threeLineTitle));
      final back = tester.getRect(find.byKey(_backKey));

      expect(_lines(tester, _threeLineTitle), 3);
      expect(back.size, const Size(56, CoreSpacing.space12));
      expect(back.center.dy, _title(tester, _threeLineTitle).center.dy);
    });

    testWidgets('an IconButton leading is sized as in the one-line bar',
        (tester) async {
      final sizes = <Size>[];
      for (final wraps in [false, true]) {
        await _pumpBar(
          tester,
          CoreAppBar(
            wrapTitle: wraps,
            titleText: 'Projects',
            leading: IconButton(
              key: _backKey,
              icon: const Icon(Icons.arrow_back),
              onPressed: () {},
            ),
          ),
        );
        sizes.add(tester.getSize(find.byKey(_backKey)));
      }

      expect(sizes.last, sizes.first);
    });

    testWidgets('a leading that fills its slot is as in the one-line bar',
        (tester) async {
      final sizes = <Size>[];
      for (final wraps in [false, true]) {
        await _pumpBar(
          tester,
          CoreAppBar(
            wrapTitle: wraps,
            titleText: 'Projects',
            height: CoreSpacing.space16,
            leading: Container(key: _backKey, color: _colors.lineOrange),
          ),
        );
        sizes.add(tester.getSize(find.byKey(_backKey)));
      }

      expect(sizes.last, const Size(56, CoreSpacing.space16));
      expect(sizes.last, sizes.first);
    });

    testWidgets('only taps inside the back slot of a tall bar call back',
        (tester) async {
      var taps = 0;
      await _pumpBar(
        tester,
        _previewBar(
          title: _threeLineTitle,
          leading: _back(onTap: () => taps++),
        ),
      );
      final back = tester.getRect(find.byKey(_backKey));

      await tester.tapAt(Offset(back.center.dx, back.top - 2));
      await tester.tapAt(Offset(back.center.dx, back.bottom + 2));
      expect(taps, 0);

      await tester.tapAt(Offset(back.center.dx, back.top + 2));
      await tester.tapAt(Offset(back.center.dx, back.bottom - 2));
      expect(taps, 2);
    });

    testWidgets('each action keeps a 48 dp target under a three-line title',
        (tester) async {
      final taps = <String>[];
      await _pumpBar(
        tester,
        _previewBar(
          title: _threeLineTitle,
          actions: [
            _action(_searchKey, 'Search', onTap: () => taps.add('search')),
            _action(_moreKey, 'More', onTap: () => taps.add('more')),
          ],
        ),
      );

      for (final key in [_searchKey, _moreKey]) {
        expect(
          tester.getSize(find.byKey(key)).shortestSide,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(find.byKey(key));
      }

      expect(taps, ['search', 'more']);
    });

    testWidgets('the storyboard setup is 64 dp for one line and 68 dp for two',
        (tester) async {
      await _pumpBar(tester, _previewBar());
      expect(_lines(tester, _shortTitle), 1);
      expect(_bar(tester).height, 64);

      await _pumpBar(tester, _previewBar(title: _twoLineTitle));
      expect(_lines(tester, _twoLineTitle), 2);
      expect(_bar(tester).height, 68);
    });

    testWidgets(
        'the app header setup puts the arrow 20 dp in and the title at 64 dp',
        (tester) async {
      await _pumpBar(
        tester,
        _previewBar(
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: CoreSpacing.space2,
            ),
            child: _back(),
          ),
        ),
      );
      final arrow = tester.getRect(
        find.descendant(of: find.byKey(_backKey), matching: find.byType(Icon)),
      );

      expect(arrow.left, 20);
      expect(arrow.right, 44);
      expect(_title(tester, _shortTitle).left, 64);
      expect(tester.getRect(find.byKey(_pillKey)).right, 412 - 16);
      expect(_bar(tester).height, 64);
    });

    testWidgets(
        'the default setup keeps 56 dp for one line and leaves 8 dp '
        'around two', (tester) async {
      await _pumpBar(
        tester,
        const CoreAppBar(wrapTitle: true, titleText: 'Projects'),
        width: 320,
      );
      expect(_bar(tester).height, CoreSpacing.space14);

      await _pumpBar(
        tester,
        const CoreAppBar(wrapTitle: true, titleText: _twoLineTitle),
        width: 320,
      );
      final title = _title(tester, _twoLineTitle);

      expect(_lines(tester, _twoLineTitle), 2);
      expect(title.top, _bar(tester).top + 8);
      expect(title.bottom, _bar(tester).bottom - 8);
    });
  });

  group('CoreAppBar wrapTitle parents', () {
    testWidgets('in a Scaffold the body starts right under the bar',
        (tester) async {
      final bar = _previewBar(title: _threeLineTitle);
      await _pumpBar(tester, bar);

      expect(bar.preferredSize.height, double.maxFinite);
      expect(
        tester.getTopLeft(find.byKey(_bodyKey)).dy,
        _bar(tester).bottom,
      );

      await tester.pumpWidget(
        _app(
          Scaffold(
            extendBodyBehindAppBar: true,
            appBar: bar,
            body: const SizedBox.expand(key: _bodyKey),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.byKey(_bodyKey)).dy, 0);
      expect(
        MediaQuery.paddingOf(tester.element(find.byKey(_bodyKey))).top,
        _bar(tester).height,
      );
    });

    testWidgets('under a status bar the bar is its content plus the inset',
        (tester) async {
      tester.view.padding = const FakeViewPadding(top: 24);
      await _pumpBar(tester, _previewBar());

      expect(_bar(tester).top, 0);
      expect(_bar(tester).height, 24 + 64);
      expect(_title(tester, _shortTitle).top, greaterThanOrEqualTo(24 + 8));
      expect(tester.getTopLeft(find.byKey(_bodyKey)).dy, 24 + 64);
    });

    testWidgets('a bottom inset adds nothing under the bar', (tester) async {
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(Column(children: [_previewBar()])),
      );

      expect(_bar(tester).height, 64);
    });

    testWidgets('the narrowest width makes room for a wide action',
        (tester) async {
      await _pumpBar(
        tester,
        const CoreAppBar(
          wrapTitle: true,
          titleText: 'Projects',
          actions: [SizedBox(width: 200, height: 48)],
        ),
      );
      final box = tester.renderObject<RenderBox>(find.byType(CoreAppBar));

      expect(box.getMinIntrinsicWidth(double.infinity), 200);
    });

    testWidgets(
        'in a Column and IntrinsicHeight the bar is as tall as its '
        'content', (tester) async {
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final wrapper in <Widget Function(Widget)>[
        (bar) => bar,
        (bar) => IntrinsicHeight(child: bar),
      ]) {
        await tester.pumpWidget(
          _app(
            Scaffold(
              body: Column(
                children: [wrapper(_previewBar(title: _twoLineTitle))],
              ),
            ),
          ),
        );

        expect(_bar(tester).height, 68);
        expect(_bar(tester).width, 412);
      }
    });

    testWidgets('dry layout and intrinsic sizes match the laid-out bar',
        (tester) async {
      for (final width in [412.0, 200.0]) {
        await _pumpBar(
          tester,
          _previewBar(title: _twoLineTitle),
          width: width,
        );
        final box = tester.renderObject<RenderBox>(find.byType(CoreAppBar));

        expect(box.getDryLayout(box.constraints), box.size);
        expect(box.getMinIntrinsicHeight(width), box.size.height);
        expect(box.getMaxIntrinsicHeight(width), box.size.height);
      }

      final box = tester.renderObject<RenderBox>(find.byType(CoreAppBar));
      final narrowest = box.getMinIntrinsicWidth(double.infinity);
      final widest = box.getMaxIntrinsicWidth(double.infinity);

      await _pumpBar(
        tester,
        _previewBar(title: _twoLineTitle),
        width: narrowest,
      );
      expect(tester.takeException(), isNull);
      expect(_drawsEveryLine(tester, _twoLineTitle), isTrue);

      await _pumpBar(tester, _previewBar(title: _twoLineTitle), width: widest);
      expect(_lines(tester, _twoLineTitle), 1);
      expect(
        tester.getRect(find.byKey(_pillKey)).left,
        greaterThanOrEqualTo(_title(tester, _twoLineTitle).right),
      );
    });
  });

  group('CoreAppBar wrapTitle text size', () {
    testWidgets('at text 1.5 and 2.0 nothing overflows and nothing is cut',
        (tester) async {
      const label = 'Sent Apr 22';
      for (final width in [320.0, 360.0]) {
        for (final scale in [1.5, 2.0]) {
          await _pumpBar(
            tester,
            _previewBar(title: _twoLineTitle, actions: [_pill(label)]),
            width: width,
            textScale: scale,
          );
          final reason = 'width $width, text $scale';

          expect(tester.takeException(), isNull, reason: reason);
          expect(
            _paragraph(tester, _twoLineTitle).textScaler.scale(18),
            18 * scale,
            reason: reason,
          );
          expect(_drawsEveryLine(tester, _twoLineTitle), isTrue,
              reason: reason);
          expect(_drawsEveryLine(tester, label), isTrue, reason: reason);
          expect(
            _paragraph(tester, label).size.width,
            greaterThanOrEqualTo(
              _paragraph(tester, label).getMaxIntrinsicWidth(double.infinity),
            ),
            reason: reason,
          );
          expect(
            _title(tester, _twoLineTitle).bottom,
            lessThanOrEqualTo(_bar(tester).bottom),
            reason: reason,
          );
        }
      }
    });

    testWidgets('at text 3.0 on a narrow bar nothing overflows',
        (tester) async {
      await _pumpBar(
        tester,
        _previewBar(
          title: _twoLineTitle,
          actions: [_pill('Sent April 22, 2025')],
        ),
        width: 320,
        textScale: 3,
      );
      final pill = tester.getRect(find.byKey(_pillKey));

      expect(tester.takeException(), isNull);
      expect(_drawsEveryLine(tester, _twoLineTitle), isTrue);
      expect(pill.left, greaterThanOrEqualTo(0));
      expect(pill.right, lessThanOrEqualTo(320 - 16));
    });

    testWidgets('at large text on a narrow bar the pill moves under the title',
        (tester) async {
      await _pumpBar(
        tester,
        _previewBar(title: _twoLineTitle, actions: [_pill('Sent Apr 22')]),
        width: 320,
        textScale: 2,
      );

      expect(
        tester.getRect(find.byKey(_pillKey)).top,
        greaterThanOrEqualTo(_title(tester, _twoLineTitle).bottom),
      );
    });

    testWidgets('at normal text the pill stays beside the title',
        (tester) async {
      await _pumpBar(tester, _previewBar(title: _twoLineTitle), width: 320);
      final pill = tester.getRect(find.byKey(_pillKey));
      final title = _title(tester, _twoLineTitle);

      expect(pill.left, greaterThanOrEqualTo(title.right + 8));
      expect(pill.center.dy, title.center.dy);
      expect(pill.right, 320 - 16);
    });
  });

  group('CoreAppBar wrapTitle surroundings', () {
    testWidgets(
        'a press and each Tab stop show, also for an InkWell on the bar',
        (tester) async {
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          RepaintBoundary(
            key: _boundaryKey,
            child: Scaffold(
              appBar: _previewBar(
                title: _twoLineTitle,
                actions: [
                  InkWell(
                    key: _searchKey,
                    onTap: () {},
                    child:
                        const SizedBox.square(dimension: CoreSpacing.space12),
                  ),
                ],
              ),
              body: const SizedBox.expand(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rest = await _boundaryPixels(tester);
      expect(rest, isNotEmpty);

      for (final key in [_backKey, _searchKey]) {
        final press = await tester.startGesture(
          tester.getCenter(find.byKey(key)),
        );
        await tester.pump(kPressTimeout);
        await tester.pumpAndSettle();
        expect(
          listEquals(rest, await _boundaryPixels(tester)),
          isFalse,
          reason: 'press on $key',
        );
        await press.cancel();
        await tester.pumpAndSettle();
      }

      final looks = [rest];
      for (var stop = 0; stop < 2; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        looks.add(await _boundaryPixels(tester));
      }
      expect(listEquals(looks[1], looks[0]), isFalse, reason: 'first stop');
      expect(listEquals(looks[2], looks[1]), isFalse, reason: 'second stop');
    });

    testWidgets('looks the same inside a coloured box', (tester) async {
      await _pumpBar(tester, _previewBar(title: _twoLineTitle));
      final title = _title(tester, _twoLineTitle);
      final style = _paragraph(tester, _twoLineTitle).text.style;

      await tester.pumpWidget(
        _app(
          ColoredBox(
            color: _colors.lineOrange,
            child: Column(children: [_previewBar(title: _twoLineTitle)]),
          ),
        ),
      );

      expect(_title(tester, _twoLineTitle), title);
      expect(_paragraph(tester, _twoLineTitle).text.style, style);
      expect(
        _surface(tester, _colors.pageBackground).type,
        MaterialType.canvas,
      );
    });

    testWidgets('draws its text in the theme style with no Material above it',
        (tester) async {
      await tester.pumpWidget(
        _app(Column(children: [_previewBar()])),
      );
      final style =
          DefaultTextStyle.of(tester.element(find.text(_shortTitle))).style;

      expect(tester.takeException(), isNull);
      expect(style.fontFamily, 'Roboto');
      expect(style.decoration, TextDecoration.none);
    });

    testWidgets('the wrapped title is a header that names the route',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpBar(tester, _previewBar());

      expect(
        tester.getSemantics(find.text(_shortTitle)),
        matchesSemantics(
          label: _shortTitle,
          isHeader: true,
          namesRoute: defaultTargetPlatform == TargetPlatform.android,
        ),
      );
      semantics.dispose();
    },
        variant: const TargetPlatformVariant(
          {TargetPlatform.android, TargetPlatform.iOS},
        ));

    testWidgets('is read as back, then title, then pill', (tester) async {
      final semantics = tester.ensureSemantics();

      await _pumpBar(tester, _previewBar(title: _threeLineTitle));
      expect(_readingOrder(tester), ['Back', _threeLineTitle, 'Draft']);

      await _pumpBar(
        tester,
        _previewBar(title: _threeLineTitle),
        width: 200,
      );
      expect(_readingOrder(tester), ['Back', _threeLineTitle, 'Draft']);
      semantics.dispose();
    });

    testWidgets('icons take the same colour as in the one-line bar',
        (tester) async {
      final themed = _theme.copyWith(
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(foregroundColor: _colors.lineOrange),
        ),
      );

      for (final theme in [_theme, _darkTheme, themed]) {
        final colours = <List<Color?>>[];
        for (final wraps in [false, true]) {
          await _pumpBar(
            tester,
            CoreAppBar(
              wrapTitle: wraps,
              titleText: 'Projects',
              leading: IconButton(
                key: _backKey,
                icon: const Icon(Icons.arrow_back),
                onPressed: () {},
              ),
              actions: [
                IconButton(
                  key: _searchKey,
                  icon: const Icon(Icons.search),
                  onPressed: () {},
                ),
              ],
            ),
            theme: theme,
          );
          colours.add([
            for (final icon in [Icons.arrow_back, Icons.search])
              IconTheme.of(tester.element(find.byIcon(icon))).color,
          ]);
        }

        expect(colours.last, colours.first);
      }
    });

    testWidgets('a themed IconButton looks and presses as in the one-line bar',
        (tester) async {
      final themed = _theme.copyWith(
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: _colors.lineOrange,
            shape: const BeveledRectangleBorder(),
          ),
        ),
      );
      final looks = <(Color?, OutlinedBorder?)>[];
      for (final wraps in [false, true]) {
        await _pumpBar(
          tester,
          CoreAppBar(
            wrapTitle: wraps,
            titleText: 'Projects',
            leading: IconButton(
              key: _backKey,
              icon: const Icon(Icons.arrow_back),
              onPressed: () {},
            ),
          ),
          theme: themed,
        );
        final style = IconButtonTheme.of(tester.element(find.byKey(_backKey)))
            .style as ButtonStyle;
        final overlay = style.overlayColor as WidgetStateProperty<Color?>;
        final shape = style.shape as WidgetStateProperty<OutlinedBorder?>;
        looks.add((overlay.resolve({WidgetState.pressed}), shape.resolve({})));
      }

      expect(looks.last, looks.first);
      expect(looks.last.$2, const BeveledRectangleBorder());
    });

    testWidgets('the title text style is as in the one-line bar',
        (tester) async {
      final themed = _theme.copyWith(
        appBarTheme: AppBarTheme(
          titleTextStyle: _theme.coreTypography.bodySmallRegular
              .copyWith(fontStyle: FontStyle.italic),
        ),
      );

      for (final theme in [_theme, _darkTheme, themed]) {
        final styles = <TextStyle?>[];
        for (final wraps in [false, true]) {
          await _pumpBar(
            tester,
            CoreAppBar(wrapTitle: wraps, titleText: 'Projects'),
            theme: theme,
          );
          styles.add(_paragraph(tester, 'Projects').text.style);
        }

        expect(styles.last, styles.first);
      }
    });

    testWidgets('an AppBarTheme above the bar applies as in the one-line bar',
        (tester) async {
      const shape = StadiumBorder();
      final looks = <(double, double, SystemUiOverlayStyle, ShapeBorder?)>[];
      for (final wraps in [false, true]) {
        await tester.pumpWidget(
          _app(
            AppBarTheme(
              data: const AppBarThemeData(
                titleSpacing: CoreSpacing.space6,
                leadingWidth: CoreSpacing.space16,
                systemOverlayStyle: SystemUiOverlayStyle.light,
                shape: shape,
              ),
              child: Scaffold(
                appBar: CoreAppBar(
                  wrapTitle: wraps,
                  titleText: 'Projects',
                  leading: _back(),
                ),
              ),
            ),
          ),
        );
        looks.add((
          tester.getSize(find.byKey(_backKey)).width,
          _title(tester, 'Projects').left,
          _overlayStyle(tester),
          _surface(tester, _colors.pageBackground).shape,
        ));
      }

      expect(looks.last, looks.first);
      expect(looks.last, (64, 64 + 24, SystemUiOverlayStyle.light, shape));
    });

    testWidgets('the material shadow stays when content scrolls under the bar',
        (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: const CoreAppBar(
              wrapTitle: true,
              titleText: 'Projects',
              elevation: CoreAppBarElevation.material,
            ),
            body: ListView(
              key: _bodyKey,
              children: const [SizedBox(height: 3000)],
            ),
          ),
        ),
      );
      await tester.drag(find.byKey(_bodyKey), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(_surface(tester, _colors.pageBackground).elevation, 2);
    });

    testWidgets('the status bar style follows the bar colour', (tester) async {
      final themed = _theme.copyWith(
        appBarTheme: const AppBarTheme(
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
      );
      final cases = <({ThemeData theme, Color? colour})>[
        (theme: _theme, colour: null),
        (theme: _darkTheme, colour: null),
        (theme: _theme, colour: _colors.textHeadline),
        (theme: themed, colour: null),
      ];

      for (final (:theme, :colour) in cases) {
        final styles = <SystemUiOverlayStyle>[];
        for (final wraps in [false, true]) {
          await _pumpBar(
            tester,
            CoreAppBar(
              wrapTitle: wraps,
              titleText: 'Projects',
              backgroundColor: colour,
            ),
            theme: theme,
          );
          styles.add(_overlayStyle(tester));
        }

        expect(styles.last, styles.first);
      }
    });

    testWidgets('each elevation draws as in the one-line bar', (tester) async {
      final background = _colors.pageBackground;

      for (final elevation in CoreAppBarElevation.values) {
        final surfaces = <Material>[];
        for (final wraps in [false, true]) {
          await _pumpBar(
            tester,
            CoreAppBar(
              wrapTitle: wraps,
              titleText: 'Projects',
              elevation: elevation,
            ),
          );
          surfaces.add(_surface(tester, background));
        }

        expect(surfaces.last.elevation, surfaces.first.elevation);
        expect(
          surfaces.last.surfaceTintColor,
          surfaces.first.surfaceTintColor,
        );
        if (elevation == CoreAppBarElevation.material) {
          expect(surfaces.last.shadowColor, surfaces.first.shadowColor);
        }
      }
    });
  });

  group('CoreAppBar wrapTitle asserts and direction', () {
    test('wrapTitle with a custom title fails an assert', () {
      expect(
        () => CoreAppBar(wrapTitle: true, title: const Text('Projects')),
        throwsAssertionError,
      );
    });

    test('wrapTitle with centerTitle fails an assert', () {
      expect(
        () => CoreAppBar(
          wrapTitle: true,
          titleText: 'Projects',
          centerTitle: true,
        ),
        throwsAssertionError,
      );
    });

    test('wrapTitle with implyLeading fails an assert', () {
      expect(
        () => CoreAppBar(
          wrapTitle: true,
          titleText: 'Projects',
          implyLeading: true,
        ),
        throwsAssertionError,
      );
    });

    testWidgets(
        'in right-to-left text the leading is on the right and the '
        'pill on the left', (tester) async {
      for (final width in [412.0, 200.0]) {
        await _pumpBar(
          tester,
          _previewBar(title: _twoLineTitle),
          width: width,
          direction: TextDirection.rtl,
        );
        final back = tester.getRect(find.byKey(_backKey));
        final pill = tester.getRect(find.byKey(_pillKey));
        final title = _title(tester, _twoLineTitle);

        expect(back.right, width);
        expect(pill.left, 16);
        expect(title.right, lessThanOrEqualTo(back.left - 8));
      }
    });

    testWidgets('right-to-left text is read as back, then title, then pill',
        (tester) async {
      final semantics = tester.ensureSemantics();

      for (final width in [412.0, 200.0]) {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // A right-to-left locale sets the reading direction on a semantics
        // node above the page, as here.
        await tester.pumpWidget(
          _app(
            Semantics(
              container: true,
              explicitChildNodes: true,
              textDirection: TextDirection.rtl,
              child: Scaffold(appBar: _previewBar(title: _twoLineTitle)),
            ),
            direction: TextDirection.rtl,
          ),
        );

        expect(_readingOrder(tester), ['Back', _twoLineTitle, 'Draft']);
      }
      semantics.dispose();
    });
  });
}
