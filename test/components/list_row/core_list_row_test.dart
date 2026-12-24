import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../../utils/test_harness.dart';

void main() {
  Future<void> pumpRow(WidgetTester tester, Widget row) {
    return tester.pumpWidget(buildTestApp(row, theme: CoreTheme.light()));
  }

  // iconDark and textLink share a value in both themes, so an icon colour
  // check needs a theme that tells them apart.
  final distinctIconDark = CoreTheme.light().coreColors.textError;
  Future<void> pumpRowWithDistinctIconDark(WidgetTester tester, Widget row) {
    final theme = CoreTheme.light();
    return tester.pumpWidget(
      buildTestApp(
        row,
        theme: theme.copyWith(
          extensions: [
            theme.coreColors.copyWith(iconDark: distinctIconDark),
            theme.coreTypography,
          ],
        ),
      ),
    );
  }

  Color fillOf(WidgetTester tester) {
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(CoreListRow),
        matching: find.byType(Material),
      ),
    );
    return material.color!;
  }

  Opacity leadingOpacityOf(WidgetTester tester) {
    return tester.widget<Opacity>(
      find.ancestor(
        of: find.byType(CoreIconWidget),
        matching: find.byType(Opacity),
      ),
    );
  }

  Color textColorOf(WidgetTester tester, String text) {
    return tester.widget<Text>(find.text(text)).style!.color!;
  }

  double titleLeftOf(WidgetTester tester, String title) {
    return tester.getTopLeft(find.text(title)).dx;
  }

  group('CoreListRow', () {
    testWidgets('shows the title, subtitle, value and unit', (tester) async {
      await pumpRow(
        tester,
        const CoreListRow(
          title: 'Scissor lift — 19ft',
          subtitle: 'Used last week',
          value: r'$120.00',
          unit: '/day',
        ),
      );

      expect(find.text('Scissor lift — 19ft'), findsOneWidget);
      expect(find.text('Used last week'), findsOneWidget);
      expect(find.text(r'$120.00 /day', findRichText: true), findsOneWidget);
    });

    testWidgets('has no leading slot and no fill', (tester) async {
      await pumpRow(tester, const CoreListRow(title: 'Dumpster — 30 yd'));

      expect(find.byType(CoreIconWidget), findsNothing);
      expect(fillOf(tester), CoreTheme.light().coreColors.transparent);
    });

    testWidgets('ignores a unit without a value', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        const CoreListRow(title: 'Dumpster — 30 yd', unit: '/day'),
      );

      expect(find.textContaining('/day', findRichText: true), findsNothing);
      expect(
        tester.getSemantics(find.byType(CoreListRow)).label,
        'Dumpster — 30 yd',
      );
      handle.dispose();
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await pumpRow(
        tester,
        CoreListRow(title: 'Dumpster — 30 yd', onTap: () => taps++),
      );

      await tester.tap(find.text('Dumpster — 30 yd'));

      expect(taps, 1);
    });

    testWidgets('is at least 48 dp tall with a single line', (tester) async {
      await pumpRow(tester, const CoreListRow(title: 'Dumpster — 30 yd'));

      expect(
        tester.getSize(find.byType(CoreListRow)).height,
        greaterThanOrEqualTo(CoreSpacing.space12),
      );
    });

    testWidgets('reads its visible texts in order by default', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        CoreListRow(
          title: 'Scissor lift — 19ft',
          subtitle: 'Used last week',
          value: r'$120.00',
          unit: '/day',
          onTap: () {},
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreListRow)),
        matchesSemantics(
          label: r'Scissor lift — 19ft. Used last week. $120.00 /day',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('draws no blank line for an empty subtitle', (tester) async {
      await pumpRow(
        tester,
        const CoreListRow(title: 'Dumpster — 30 yd', subtitle: ''),
      );

      expect(
        tester.getSize(find.byType(CoreListRow)).height,
        CoreSpacing.space12,
      );
    });

    testWidgets('leaves an empty subtitle out of what it reads',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        const CoreListRow(
          title: 'Scissor lift — 19ft',
          subtitle: '',
          value: r'$120.00',
          unit: '/day',
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreListRow)).label,
        r'Scissor lift — 19ft. $120.00 /day',
      );
      handle.dispose();
    });

    testWidgets(
        'a whitespace-only subtitle draws no blank line and is not read',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        const CoreListRow(
          title: 'Scissor lift — 19ft',
          subtitle: '   ',
          value: r'$120.00',
          unit: '/day',
        ),
      );

      expect(find.text('   '), findsNothing);
      expect(
        tester.getSize(find.byType(CoreListRow)).height,
        CoreSpacing.space12,
      );
      expect(
        tester.getSemantics(find.byType(CoreListRow)).label,
        r'Scissor lift — 19ft. $120.00 /day',
      );
      handle.dispose();
    });

    testWidgets('announces the semanticLabel in place of the texts',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        const CoreListRow(
          title: 'Scissor lift — 19ft',
          value: r'$120.00',
          unit: '/day',
          semanticLabel: 'Scissor lift, 120 dollars a day',
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreListRow)),
        matchesSemantics(
          label: 'Scissor lift, 120 dollars a day',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('shrinks a wide value instead of overflowing at 200 % text',
        (tester) async {
      await pumpRow(
        tester,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 320,
            child: CoreListRow(
              title: 'Scissor lift — 19ft',
              value: r'$12,450.00',
              unit: '/week',
              onTap: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(FittedBox)).width,
        lessThanOrEqualTo(tester.getSize(find.byType(CoreListRow)).width / 2),
      );
    });
  });

  group('CoreListRow.selectable', () {
    testWidgets('keeps an invisible check slot when unselected',
        (tester) async {
      await pumpRow(
        tester,
        const CoreListRow.selectable(
          title: 'Skid steer — track',
          selected: false,
        ),
      );

      expect(leadingOpacityOf(tester).opacity, 0);
      expect(fillOf(tester), CoreTheme.light().coreColors.transparent);
    });

    testWidgets('shows the check and the light blue fill when selected',
        (tester) async {
      await pumpRowWithDistinctIconDark(
        tester,
        const CoreListRow.selectable(
          title: 'Mini excavator — 1.5 ton',
          selected: true,
        ),
      );

      final colors = CoreTheme.light().coreColors;
      final icon = tester.widget<CoreIconWidget>(find.byType(CoreIconWidget));
      expect(leadingOpacityOf(tester).opacity, 1);
      expect(icon.icon, CoreIcons.checkMark);
      expect(icon.color, distinctIconDark);
      expect(fillOf(tester), colors.backgroundBlueLight);
      expect(textColorOf(tester, 'Mini excavator — 1.5 ton'), colors.textLink);
    });

    testWidgets('puts the title at the same x selected or not',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CoreListRow.selectable(title: 'Picked', selected: true),
              CoreListRow.selectable(title: 'Not picked', selected: false),
            ],
          ),
          theme: CoreTheme.light(),
        ),
      );

      expect(titleLeftOf(tester, 'Picked'), titleLeftOf(tester, 'Not picked'));
    });

    testWidgets('reports its selected state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        CoreListRow.selectable(
          title: 'Mini excavator — 1.5 ton',
          selected: true,
          onTap: () {},
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreListRow)),
        matchesSemantics(
          label: 'Mini excavator — 1.5 ton',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('reports that it is not selected', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        CoreListRow.selectable(
          title: 'Skid steer — track',
          selected: false,
          onTap: () {},
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreListRow)),
        matchesSemantics(
          label: 'Skid steer — track',
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('CoreListRow.action', () {
    testWidgets('shows the icon and the title in the link colour',
        (tester) async {
      await pumpRowWithDistinctIconDark(
        tester,
        CoreListRow.action(
          icon: CoreIcons.add,
          title: 'New equipment cost',
          onTap: () {},
        ),
      );

      final colors = CoreTheme.light().coreColors;
      final icon = tester.widget<CoreIconWidget>(find.byType(CoreIconWidget));
      expect(leadingOpacityOf(tester).opacity, 1);
      expect(icon.icon, CoreIcons.add);
      expect(icon.color, distinctIconDark);
      expect(textColorOf(tester, 'New equipment cost'), colors.textLink);
    });

    testWidgets('sets the title in the 16 sp semibold style of every row',
        (tester) async {
      await pumpRow(
        tester,
        CoreListRow.action(
          icon: CoreIcons.add,
          title: 'New equipment cost',
          onTap: () {},
        ),
      );

      final typography = CoreTheme.light().coreTypography;
      final style =
          tester.widget<Text>(find.text('New equipment cost')).style!;
      expect(style.fontSize, typography.bodyLargeSemiBold.fontSize);
      expect(style.fontWeight, typography.bodyLargeSemiBold.fontWeight);
    });

    testWidgets('lines its title up with a selectable row', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CoreListRow.selectable(title: 'Picked', selected: false),
              CoreListRow.action(
                icon: CoreIcons.add,
                title: 'New equipment cost',
                onTap: () {},
              ),
            ],
          ),
          theme: CoreTheme.light(),
        ),
      );

      expect(
        titleLeftOf(tester, 'New equipment cost'),
        titleLeftOf(tester, 'Picked'),
      );
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await pumpRow(
        tester,
        CoreListRow.action(
          icon: CoreIcons.add,
          title: 'New equipment cost',
          onTap: () => taps++,
        ),
      );

      await tester.tap(find.text('New equipment cost'));

      expect(taps, 1);
    });

    testWidgets('reads as a button with no selected state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        CoreListRow.action(
          icon: CoreIcons.add,
          title: 'New equipment cost',
          onTap: () {},
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreListRow)),
        matchesSemantics(
          label: 'New equipment cost',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('CoreListRow valueSubtitle', () {
    const title = 'ProClassic interior';
    const subtitle = 'Sherwin-Williams · covers ~400 ft²/gal';
    const value = r'$52.00';
    const unit = '/gal';
    const perUnit = r'$0.13/ft²';

    testWidgets('shows the second line under the value, end-aligned',
        (tester) async {
      await pumpRow(
        tester,
        SizedBox(
          width: 372,
          child: CoreListRow(
            title: title,
            subtitle: subtitle,
            value: value,
            unit: unit,
            valueSubtitle: perUnit,
            onTap: () {},
          ),
        ),
      );

      final valueLine = tester.getRect(find.text('$value $unit'));
      final secondLine = tester.getRect(find.text(perUnit));
      expect(secondLine.right, moreOrLessEquals(valueLine.right));
      expect(secondLine.top - valueLine.bottom, moreOrLessEquals(2));
      final style = tester.widget<Text>(find.text(perUnit)).style!;
      final typography = CoreTheme.light().coreTypography;
      expect(style.fontSize, typography.bodySmallSemiBold.fontSize);
      expect(style.fontWeight, typography.bodySmallSemiBold.fontWeight);
      expect(style.color, CoreTheme.light().coreColors.textBody);
    });

    testWidgets('puts the price on the title line when both have two lines',
        (tester) async {
      await pumpRow(
        tester,
        SizedBox(
          width: 372,
          child: CoreListRow.selectable(
            title: 'Paint',
            subtitle: 'Behr',
            value: value,
            unit: unit,
            valueSubtitle: perUnit,
            selected: true,
            onTap: () {},
          ),
        ),
      );

      expect(
        tester.getRect(find.text('$value $unit')).top,
        moreOrLessEquals(tester.getRect(find.text('Paint')).top),
      );
      expect(
        tester.getRect(find.text(perUnit)).top,
        moreOrLessEquals(tester.getRect(find.text('Behr')).top),
      );
      expect(
        textColorOf(tester, perUnit),
        CoreTheme.light().coreColors.textBody,
      );
    });

    testWidgets('valueSubtitle null or empty draws no second line',
        (tester) async {
      await pumpRow(
        tester,
        const CoreListRow(title: title, value: value, valueSubtitle: ''),
      );
      final emptyHeight = tester.getSize(find.byType(CoreListRow)).height;
      expect(find.text(''), findsNothing);

      await pumpRow(tester, const CoreListRow(title: title, value: value));
      expect(
        tester.getSize(find.byType(CoreListRow)).height,
        emptyHeight,
      );
    });

    testWidgets(
        'valueSubtitle of only whitespace draws no second line and is not read',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, const CoreListRow(title: title, value: value));
      final plainHeight = tester.getSize(find.byType(CoreListRow)).height;

      await pumpRow(
        tester,
        const CoreListRow(title: title, value: value, valueSubtitle: '   '),
      );

      expect(find.text('   '), findsNothing);
      expect(tester.getSize(find.byType(CoreListRow)).height, plainHeight);
      expect(
        tester.getSemantics(find.byType(CoreListRow)).label,
        '$title. $value',
      );
      handle.dispose();
    });

    testWidgets('valueSubtitle without value is not drawn', (tester) async {
      await pumpRow(
        tester,
        const CoreListRow(title: title, valueSubtitle: perUnit),
      );

      expect(find.text(perUnit), findsNothing);
    });

    testWidgets('an empty or blank value counts as no value', (tester) async {
      final handle = tester.ensureSemantics();
      for (final blank in ['', '   ']) {
        await pumpRow(
          tester,
          CoreListRow(
            title: title,
            value: blank,
            unit: unit,
            valueSubtitle: 'c',
          ),
        );

        expect(find.textContaining(unit), findsNothing, reason: '"$blank"');
        expect(find.text('c'), findsNothing, reason: '"$blank"');
        expect(
          tester.getSemantics(find.byType(CoreListRow)).label,
          title,
          reason: '"$blank"',
        );
      }
      handle.dispose();
    });

    testWidgets('reads the second line after the value', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        CoreListRow(
          title: title,
          subtitle: subtitle,
          value: value,
          unit: unit,
          valueSubtitle: perUnit,
          onTap: () {},
        ),
      );

      expect(
        tester.getSemantics(find.byType(CoreListRow)).label,
        '$title. $subtitle. $value $unit. $perUnit',
      );
      handle.dispose();
    });

    testWidgets('leaves an empty or valueless second line out of what it reads',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(
        tester,
        const CoreListRow(title: title, value: value, valueSubtitle: ''),
      );
      expect(
        tester.getSemantics(find.byType(CoreListRow)).label,
        '$title. $value',
      );

      await pumpRow(
        tester,
        const CoreListRow(title: title, valueSubtitle: perUnit),
      );
      expect(tester.getSemantics(find.byType(CoreListRow)).label, title);
      handle.dispose();
    });

    testWidgets(
        'long value and valueSubtitle shrink without overflow at 320 dp',
        (tester) async {
      // The test font draws square glyphs, so at 200 % the title wraps to
      // many lines; a tall view keeps the row on screen.
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpRow(
        tester,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 320,
            child: CoreListRow.selectable(
              title: 'Signature interior',
              subtitle: 'Valspar · self-priming · covers ~430 ft²/gal',
              value: r'$12,450.00',
              unit: '/gal',
              valueSubtitle: r'$28.95/ft²',
              selected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(FittedBox)).width,
        lessThanOrEqualTo(tester.getSize(find.byType(CoreListRow)).width / 2),
      );
      expect(find.text(r'$28.95/ft²'), findsOneWidget);
    });
  });
}
