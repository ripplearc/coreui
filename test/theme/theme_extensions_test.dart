import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ripplearc_coreui/src/theme/theme_data.dart';
import 'package:ripplearc_coreui/src/theme/theme_extensions.dart';

double contrastRatio(Color foreground, Color background) {
  double channel(double value) {
    return value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  double luminance(Color color) {
    return 0.2126 * channel(color.r) +
        0.7152 * channel(color.g) +
        0.0722 * channel(color.b);
  }

  final a = luminance(foreground);
  final b = luminance(background);
  return ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
}

Map<String, Color> fieldMap(AppColorsExtension colors) {
  return <String, Color>{
    'textHeadline': colors.textHeadline,
    'textDark': colors.textDark,
    'textBody': colors.textBody,
    'textDisable': colors.textDisable,
    'textGrayMid': colors.textGrayMid,
    'textInverse': colors.textInverse,
    'textLink': colors.textLink,
    'textInfo': colors.textInfo,
    'textWarning': colors.textWarning,
    'textWarningStrong': colors.textWarningStrong,
    'textError': colors.textError,
    'textSuccess': colors.textSuccess,
    'pageBackground': colors.pageBackground,
    'backgroundGrayLight': colors.backgroundGrayLight,
    'backgroundGrayMid': colors.backgroundGrayMid,
    'backgroundBlueLight': colors.backgroundBlueLight,
    'backgroundBlueMid': colors.backgroundBlueMid,
    'backgroundWorkedFirstBand': colors.backgroundWorkedFirstBand,
    'backgroundGreenLight': colors.backgroundGreenLight,
    'backgroundGreenMid': colors.backgroundGreenMid,
    'backgroundRedLight': colors.backgroundRedLight,
    'backgroundRedMid': colors.backgroundRedMid,
    'backgroundOrangeLight': colors.backgroundOrangeLight,
    'backgroundOrangeMid': colors.backgroundOrangeMid,
    'backgroundDarkGray': colors.backgroundDarkGray,
    'backgroundDarkOrient': colors.backgroundDarkOrient,
    'orientLight': colors.orientLight,
    'orientMid': colors.orientMid,
    'lineLight': colors.lineLight,
    'lineMid': colors.lineMid,
    'lineDarkOutline': colors.lineDarkOutline,
    'lineHighlight': colors.lineHighlight,
    'lineWorkedFirstBand': colors.lineWorkedFirstBand,
    'lineBlue': colors.lineBlue,
    'outlineHover': colors.outlineHover,
    'outlineFocus': colors.outlineFocus,
    'tabsHighlight': colors.tabsHighlight,
    'lineOrange': colors.lineOrange,
    'statusError': colors.statusError,
    'statusSuccess': colors.statusSuccess,
    'buttonInverse': colors.buttonInverse,
    'buttonSurface': colors.buttonSurface,
    'buttonHover': colors.buttonHover,
    'buttonDisable': colors.buttonDisable,
    'buttonPress': colors.buttonPress,
    'iconDark': colors.iconDark,
    'iconGrayDark': colors.iconGrayDark,
    'iconGrayMid': colors.iconGrayMid,
    'iconGrayLight': colors.iconGrayLight,
    'iconWhite': colors.iconWhite,
    'iconRed': colors.iconRed,
    'iconGreen': colors.iconGreen,
    'iconOrange': colors.iconOrange,
    'iconBlue': colors.iconBlue,
    'iconOrient': colors.iconOrient,
    'chipGrey': colors.chipGrey,
    'chipPrimary': colors.chipPrimary,
    'chipRed': colors.chipRed,
    'chipOrange': colors.chipOrange,
    'chipBlue': colors.chipBlue,
    'chipGreen': colors.chipGreen,
    'alertRed': colors.alertRed,
    'alertRedOutline': colors.alertRedOutline,
    'alertOrange': colors.alertOrange,
    'alertBlue': colors.alertBlue,
    'alertGreen': colors.alertGreen,
    'keyboardNumbers': colors.keyboardNumbers,
    'keyboardCalculate': colors.keyboardCalculate,
    'keyboardUnits': colors.keyboardUnits,
    'keyboardFunctions': colors.keyboardFunctions,
    'keyboardActions': colors.keyboardActions,
    'keyboardMain': colors.keyboardMain,
    'keyboardPressFlash': colors.keyboardPressFlash,
    'keyboardGroupGeometry': colors.keyboardGroupGeometry,
    'keyboardGroupShapes': colors.keyboardGroupShapes,
    'keyboardGroupMaterials': colors.keyboardGroupMaterials,
    'keyboardGroupUnit': colors.keyboardGroupUnit,
    'keyboardGroupTrigonometry': colors.keyboardGroupTrigonometry,
    'transparent': colors.transparent,
    'shadowGrey3': colors.shadowGrey3,
    'shadowGrey5': colors.shadowGrey5,
    'shadowGrey6': colors.shadowGrey6,
    'shadowGrey7': colors.shadowGrey7,
    'shadowGrey8': colors.shadowGrey8,
    'shadowGrey10': colors.shadowGrey10,
    'shadowGrey18': colors.shadowGrey18,
    'indigo': colors.indigo,
  };
}

void main() {
  group('AppColorsExtension factories delegate to CoreTheme', () {
    test('create() is field-for-field equal to CoreTheme.lightAppColors()', () {
      expect(
        fieldMap(AppColorsExtension.create()),
        fieldMap(CoreTheme.lightAppColors()),
      );
    });

    test('createDark() is field-for-field equal to CoreTheme.darkAppColors()',
        () {
      expect(
        fieldMap(AppColorsExtension.createDark()),
        fieldMap(CoreTheme.darkAppColors()),
      );
    });

    test('createDark() returns the dark palette, not the light one', () {
      expect(
        fieldMap(AppColorsExtension.createDark()),
        isNot(fieldMap(AppColorsExtension.create())),
      );
    });
  });

  group('page background', () {
    test('light theme resolves pageBackground to white (#FFFFFF)', () {
      expect(
        AppColorsExtension.create().pageBackground,
        const Color(0xFFFFFFFF),
      );
    });

    test('dark theme keeps pageBackground at gray900 (#101828)', () {
      expect(
        AppColorsExtension.createDark().pageBackground,
        const Color(0xFF101828),
      );
    });

    test('light pageBackground differs from backgroundGrayLight', () {
      final light = AppColorsExtension.create();

      expect(light.pageBackground, isNot(light.backgroundGrayLight));
    });
  });

  group('status badge colour tokens', () {
    final light = AppColorsExtension.create();
    final dark = AppColorsExtension.createDark();

    test(
        'light theme resolves lineOrange to orange200 and textGrayMid to gray500',
        () {
      expect(light.lineOrange, const Color(0xFFF7B999));
      expect(light.textGrayMid, const Color(0xFF667085));
    });

    test('light theme resolves textWarningStrong to orange700 (#B03C00)', () {
      expect(light.textWarningStrong, const Color(0xFFB03C00));
    });

    test(
        'dark theme resolves lineOrange to orange300 and textGrayMid to gray300',
        () {
      expect(dark.lineOrange, const Color(0xFFF39B65));
      expect(dark.textGrayMid, const Color(0xFFD0D5DD));
    });

    test('dark theme resolves textWarningStrong to orange200 (#F7B999)', () {
      expect(dark.textWarningStrong, const Color(0xFFF7B999));
    });

    test('copyWith replaces each of the three tokens it is given', () {
      final changed = light.copyWith(
        lineOrange: const Color(0xFF000001),
        textGrayMid: const Color(0xFF000002),
        textWarningStrong: const Color(0xFF000003),
      ) as AppColorsExtension;

      expect(changed.lineOrange, const Color(0xFF000001));
      expect(changed.textGrayMid, const Color(0xFF000002));
      expect(changed.textWarningStrong, const Color(0xFF000003));
    });

    test('copyWith with no arguments keeps all three tokens', () {
      final same = light.copyWith() as AppColorsExtension;

      expect(same.lineOrange, light.lineOrange);
      expect(same.textGrayMid, light.textGrayMid);
      expect(same.textWarningStrong, light.textWarningStrong);
    });

    test('lerp blends all three tokens between the two themes', () {
      final halfway = light.lerp(dark, 0.5) as AppColorsExtension;

      expect(
        halfway.lineOrange,
        Color.lerp(light.lineOrange, dark.lineOrange, 0.5),
      );
      expect(
        halfway.textGrayMid,
        Color.lerp(light.textGrayMid, dark.textGrayMid, 0.5),
      );
      expect(
        halfway.textWarningStrong,
        Color.lerp(light.textWarningStrong, dark.textWarningStrong, 0.5),
      );
    });

    test('textWarningStrong meets 4.5:1 on both orange fills in each theme',
        () {
      for (final colors in [light, dark]) {
        expect(
          contrastRatio(colors.textWarningStrong, colors.backgroundOrangeMid),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(colors.textWarningStrong, colors.backgroundOrangeLight),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('white button text meets 4.5:1 on the light pressed fill', () {
      expect(
        contrastRatio(light.textInverse, light.buttonPress),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('textGrayMid meets 4.5:1 on the grey fill in each theme', () {
      for (final colors in [light, dark]) {
        expect(
          contrastRatio(colors.textGrayMid, colors.backgroundGrayMid),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });

  group('worked-first band colour tokens', () {
    final light = AppColorsExtension.create();
    final dark = AppColorsExtension.createDark();

    test('light theme resolves the fill to #E3E7EE and the edge to #C4CBD6',
        () {
      expect(light.backgroundWorkedFirstBand, const Color(0xFFE3E7EE));
      expect(light.lineWorkedFirstBand, const Color(0xFFC4CBD6));
    });

    test('dark theme resolves the fill to #2B313A and the edge to #434C58', () {
      expect(dark.backgroundWorkedFirstBand, const Color(0xFF2B313A));
      expect(dark.lineWorkedFirstBand, const Color(0xFF434C58));
    });

    test('copyWith replaces the fill and the edge it is given', () {
      final changed = light.copyWith(
        backgroundWorkedFirstBand: const Color(0xFF000001),
        lineWorkedFirstBand: const Color(0xFF000002),
      ) as AppColorsExtension;

      expect(changed.backgroundWorkedFirstBand, const Color(0xFF000001));
      expect(changed.lineWorkedFirstBand, const Color(0xFF000002));
      expect(changed.lineHighlight, light.lineHighlight);
      expect(changed.backgroundBlueMid, light.backgroundBlueMid);
    });

    test('copyWith with no arguments keeps both tokens', () {
      final same = light.copyWith() as AppColorsExtension;

      expect(same.backgroundWorkedFirstBand, light.backgroundWorkedFirstBand);
      expect(same.lineWorkedFirstBand, light.lineWorkedFirstBand);
    });

    test('copyWith with one of the two tokens keeps the other', () {
      final fillOnly = light.copyWith(
        backgroundWorkedFirstBand: const Color(0xFF000001),
      ) as AppColorsExtension;
      final edgeOnly = light.copyWith(
        lineWorkedFirstBand: const Color(0xFF000002),
      ) as AppColorsExtension;

      expect(fillOnly.backgroundWorkedFirstBand, const Color(0xFF000001));
      expect(fillOnly.lineWorkedFirstBand, light.lineWorkedFirstBand);
      expect(edgeOnly.lineWorkedFirstBand, const Color(0xFF000002));
      expect(
          edgeOnly.backgroundWorkedFirstBand, light.backgroundWorkedFirstBand);
    });

    test('lerp blends the fill and the edge between the two themes', () {
      final halfway = light.lerp(dark, 0.5) as AppColorsExtension;

      expect(
        halfway.backgroundWorkedFirstBand,
        Color.lerp(
          light.backgroundWorkedFirstBand,
          dark.backgroundWorkedFirstBand,
          0.5,
        ),
      );
      expect(
        halfway.lineWorkedFirstBand,
        Color.lerp(light.lineWorkedFirstBand, dark.lineWorkedFirstBand, 0.5),
      );
      expect(
        halfway.backgroundWorkedFirstBand,
        isNot(halfway.lineWorkedFirstBand),
      );
    });
  });

  group('function-key group dot tokens', () {
    final light = AppColorsExtension.create();
    final dark = AppColorsExtension.createDark();

    List<Color> dots(AppColorsExtension colors) => [
          colors.keyboardGroupGeometry,
          colors.keyboardGroupShapes,
          colors.keyboardGroupMaterials,
          colors.keyboardGroupUnit,
          colors.keyboardGroupTrigonometry,
        ];

    test('light theme resolves the five dots', () {
      expect(light.keyboardGroupGeometry, const Color(0xFF015B7C));
      expect(light.keyboardGroupShapes, const Color(0xFF7A5AF8));
      expect(light.keyboardGroupMaterials, const Color(0xFFEB5000));
      expect(light.keyboardGroupUnit, const Color(0xFF2970FF));
      expect(light.keyboardGroupTrigonometry, const Color(0xFF009E69));
    });

    test('dark theme resolves the five dots', () {
      expect(dark.keyboardGroupGeometry, const Color(0xFF00AEE0));
      expect(dark.keyboardGroupShapes, const Color(0xFF7A5AF8));
      expect(dark.keyboardGroupMaterials, const Color(0xFFF79009));
      expect(dark.keyboardGroupUnit, const Color(0xFF2970FF));
      expect(dark.keyboardGroupTrigonometry, const Color(0xFF12B76A));
    });

    test('every dot reaches 3:1 on the page background in each theme', () {
      for (final colors in [light, dark]) {
        for (final dot in dots(colors)) {
          expect(
            contrastRatio(dot, colors.pageBackground),
            greaterThanOrEqualTo(3.0),
            reason: '$dot on ${colors.pageBackground}',
          );
        }
      }
    });

    test('the five dots are five different colours in either theme', () {
      for (final colors in [light, dark]) {
        expect(dots(colors).toSet().length, 5);
      }
    });

    final fiveOtherDots = light.copyWith(
      keyboardGroupGeometry: const Color(0xFF000001),
      keyboardGroupShapes: const Color(0xFF000002),
      keyboardGroupMaterials: const Color(0xFF000003),
      keyboardGroupUnit: const Color(0xFF000004),
      keyboardGroupTrigonometry: const Color(0xFF000005),
    ) as AppColorsExtension;

    test('copyWith replaces each dot it is given and keeps the rest', () {
      final same = light.copyWith() as AppColorsExtension;

      expect(dots(fiveOtherDots), [
        const Color(0xFF000001),
        const Color(0xFF000002),
        const Color(0xFF000003),
        const Color(0xFF000004),
        const Color(0xFF000005),
      ]);
      expect(dots(same), dots(light));
    });

    test('lerp blends every dot toward five other dots', () {
      final halfway = light.lerp(fiveOtherDots, 0.5) as AppColorsExtension;

      for (var i = 0; i < 5; i++) {
        expect(
          dots(halfway)[i],
          Color.lerp(dots(light)[i], dots(fiveOtherDots)[i], 0.5),
        );
        expect(dots(halfway)[i], isNot(dots(light)[i]));
      }
    });
  });

  group('grey light icon and key flash tokens', () {
    test('light iconGrayLight is Figma Icon Color/Grey Light (#98A2B3)', () {
      expect(
        AppColorsExtension.create().iconGrayLight,
        const Color(0xFF98A2B3),
      );
    });

    test('dark iconGrayLight stays gray500 (#667085)', () {
      expect(
        AppColorsExtension.createDark().iconGrayLight,
        const Color(0xFF667085),
      );
    });

    test('the key flash keeps the old grey in each theme', () {
      expect(
        AppColorsExtension.create().keyboardPressFlash,
        const Color(0xFFD0D5DD),
      );
      expect(
        AppColorsExtension.createDark().keyboardPressFlash,
        const Color(0xFF667085),
      );
    });

    test('copyWith and lerp carry keyboardPressFlash', () {
      final light = AppColorsExtension.create();
      final other = light.copyWith(keyboardPressFlash: const Color(0xFF000001))
          as AppColorsExtension;
      final halfway = light.lerp(other, 0.5) as AppColorsExtension;

      expect(other.keyboardPressFlash, const Color(0xFF000001));
      expect(
        halfway.keyboardPressFlash,
        Color.lerp(light.keyboardPressFlash, const Color(0xFF000001), 0.5),
      );
    });
  });
}
