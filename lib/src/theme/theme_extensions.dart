import 'package:flutter/material.dart';

import 'theme_data.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  // Text Colors
  final Color textHeadline;
  final Color textDark;
  final Color textBody;
  final Color textDisable;
  final Color textGrayMid;
  final Color textInverse;
  final Color textLink;
  final Color textInfo;
  final Color textWarning;
  final Color textWarningStrong;
  final Color textError;
  final Color textSuccess;

  // Background Colors
  final Color pageBackground;
  final Color backgroundGrayLight;
  final Color backgroundGrayMid;
  final Color backgroundBlueLight;
  final Color backgroundBlueMid;

  /// The fill of the band behind the part of a chain that is worked first
  /// (UX Design Doc rule 4.6).
  final Color backgroundWorkedFirstBand;
  final Color backgroundGreenLight;
  final Color backgroundGreenMid;
  final Color backgroundRedLight;
  final Color backgroundRedMid;
  final Color backgroundOrangeLight;
  final Color backgroundOrangeMid;
  final Color backgroundDarkGray;
  final Color backgroundDarkOrient;
  final Color orientLight;
  final Color orientMid;

  // Border Colors
  final Color lineLight;
  final Color lineMid;
  final Color lineDarkOutline;
  final Color lineHighlight;

  /// The 1 px edge of the band behind the part of a chain that is worked
  /// first (UX Design Doc rule 4.6), on [backgroundWorkedFirstBand].
  final Color lineWorkedFirstBand;

  /// The rule on a `backgroundBlueLight` panel, where `lineLight` reads as
  /// grey on blue.
  final Color lineBlue;
  final Color outlineHover;
  final Color outlineFocus;
  final Color tabsHighlight;
  final Color lineOrange;

  // Status Colors
  final Color statusError;
  final Color statusSuccess;

  // Button Colors
  final Color buttonInverse;
  final Color buttonSurface;
  final Color buttonHover;
  final Color buttonDisable;
  final Color buttonPress;

  // Icon Colors
  final Color iconDark;
  final Color iconGrayDark;
  final Color iconGrayMid;
  final Color iconGrayLight;
  final Color iconWhite;
  final Color iconRed;
  final Color iconGreen;
  final Color iconOrange;
  final Color iconBlue;
  final Color iconOrient;

  // Chip Colors
  final Color chipGrey;
  final Color chipPrimary;
  final Color chipRed;
  final Color chipOrange;
  final Color chipBlue;
  final Color chipGreen;

  // Alert Colors
  final Color alertRed;
  final Color alertRedOutline;
  final Color alertOrange;
  final Color alertBlue;
  final Color alertGreen;

  // Keyboard Colors
  final Color keyboardNumbers;
  final Color keyboardCalculate;
  final Color keyboardUnits;
  final Color keyboardFunctions;
  final Color keyboardActions;
  final Color keyboardMain;

  /// The flash drawn over a key while it is pressed.
  final Color keyboardPressFlash;

  /// The accent dot of the Basic Geometry function-key group on the keyboard
  /// strip and in its "View all" sheet, at least 3:1 on [pageBackground], as
  /// each group's dot is.
  final Color keyboardGroupGeometry;

  /// The accent dot of the Shapes group.
  final Color keyboardGroupShapes;

  /// The accent dot of the Materials group.
  final Color keyboardGroupMaterials;

  /// The accent dot of the Unit group.
  final Color keyboardGroupUnit;

  /// The accent dot of the Trigonometry group.
  final Color keyboardGroupTrigonometry;

  // Utility Colors
  final Color transparent;

  // Shadow Colors
  final Color shadowGrey3;
  final Color shadowGrey5;
  final Color shadowGrey6;
  final Color shadowGrey7;
  final Color shadowGrey8;
  final Color shadowGrey10;
  final Color shadowGrey18;

  /// The indigo accent colour. Used by [_AIToggle] for the gradient fill.
  final Color indigo;

  const AppColorsExtension({
    required this.textHeadline,
    required this.textDark,
    required this.textBody,
    required this.textDisable,
    required this.textGrayMid,
    required this.textInverse,
    required this.textLink,
    required this.textInfo,
    required this.textWarning,
    required this.textWarningStrong,
    required this.textError,
    required this.textSuccess,
    required this.pageBackground,
    required this.backgroundGrayLight,
    required this.backgroundGrayMid,
    required this.backgroundBlueLight,
    required this.backgroundBlueMid,
    required this.backgroundWorkedFirstBand,
    required this.backgroundGreenLight,
    required this.backgroundGreenMid,
    required this.backgroundRedLight,
    required this.backgroundRedMid,
    required this.backgroundOrangeLight,
    required this.backgroundOrangeMid,
    required this.backgroundDarkGray,
    required this.backgroundDarkOrient,
    required this.orientLight,
    required this.orientMid,
    required this.lineLight,
    required this.lineMid,
    required this.lineDarkOutline,
    required this.lineHighlight,
    required this.lineWorkedFirstBand,
    required this.lineBlue,
    required this.outlineHover,
    required this.outlineFocus,
    required this.tabsHighlight,
    required this.lineOrange,
    required this.statusError,
    required this.statusSuccess,
    required this.buttonInverse,
    required this.buttonSurface,
    required this.buttonHover,
    required this.buttonDisable,
    required this.buttonPress,
    required this.iconDark,
    required this.iconGrayDark,
    required this.iconGrayMid,
    required this.iconGrayLight,
    required this.iconWhite,
    required this.iconRed,
    required this.iconGreen,
    required this.iconOrange,
    required this.iconBlue,
    required this.iconOrient,
    required this.chipGrey,
    required this.chipPrimary,
    required this.chipRed,
    required this.chipOrange,
    required this.chipBlue,
    required this.chipGreen,
    required this.alertRed,
    required this.alertRedOutline,
    required this.alertOrange,
    required this.alertBlue,
    required this.alertGreen,
    required this.keyboardNumbers,
    required this.keyboardCalculate,
    required this.keyboardUnits,
    required this.keyboardFunctions,
    required this.keyboardActions,
    required this.keyboardMain,
    required this.keyboardPressFlash,
    required this.keyboardGroupGeometry,
    required this.keyboardGroupShapes,
    required this.keyboardGroupMaterials,
    required this.keyboardGroupUnit,
    required this.keyboardGroupTrigonometry,
    required this.transparent,
    required this.shadowGrey3,
    required this.shadowGrey5,
    required this.shadowGrey6,
    required this.shadowGrey7,
    required this.shadowGrey8,
    required this.shadowGrey10,
    required this.shadowGrey18,
    required this.indigo,
  });

  /// Static method to get the current AppColorsExtension from context.
  static AppColorsExtension of(BuildContext context) {
    final AppColorsExtension? extension =
        Theme.of(context).extension<AppColorsExtension>();
    if (extension == null) {
      throw FlutterError(
        'AppColorsExtension not found in Theme. '
        'Did you wrap your widget tree with a Theme that includes this extension?',
      );
    }
    return extension;
  }

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? textHeadline,
    Color? textDark,
    Color? textBody,
    Color? textDisable,
    Color? textGrayMid,
    Color? textInverse,
    Color? textLink,
    Color? textInfo,
    Color? textWarning,
    Color? textWarningStrong,
    Color? textError,
    Color? textSuccess,
    Color? pageBackground,
    Color? backgroundGrayLight,
    Color? backgroundGrayMid,
    Color? backgroundBlueLight,
    Color? backgroundBlueMid,
    Color? backgroundWorkedFirstBand,
    Color? backgroundGreenLight,
    Color? backgroundGreenMid,
    Color? backgroundRedLight,
    Color? backgroundRedMid,
    Color? backgroundOrangeLight,
    Color? backgroundOrangeMid,
    Color? backgroundDarkGray,
    Color? backgroundDarkOrient,
    Color? orientLight,
    Color? orientMid,
    Color? lineLight,
    Color? lineMid,
    Color? lineDarkOutline,
    Color? lineHighlight,
    Color? lineWorkedFirstBand,
    Color? lineBlue,
    Color? outlineHover,
    Color? outlineFocus,
    Color? tabsHighlight,
    Color? lineOrange,
    Color? statusError,
    Color? statusSuccess,
    Color? buttonInverse,
    Color? buttonSurface,
    Color? buttonHover,
    Color? buttonDisable,
    Color? buttonPress,
    Color? iconDark,
    Color? iconGrayDark,
    Color? iconGrayMid,
    Color? iconGrayLight,
    Color? iconWhite,
    Color? iconRed,
    Color? iconGreen,
    Color? iconOrange,
    Color? iconBlue,
    Color? iconOrient,
    Color? chipGrey,
    Color? chipPrimary,
    Color? chipRed,
    Color? chipOrange,
    Color? chipBlue,
    Color? chipGreen,
    Color? alertRed,
    Color? alertRedOutline,
    Color? alertOrange,
    Color? alertBlue,
    Color? alertGreen,
    Color? keyboardNumbers,
    Color? keyboardCalculate,
    Color? keyboardUnits,
    Color? keyboardFunctions,
    Color? keyboardActions,
    Color? keyboardMain,
    Color? keyboardPressFlash,
    Color? keyboardGroupGeometry,
    Color? keyboardGroupShapes,
    Color? keyboardGroupMaterials,
    Color? keyboardGroupUnit,
    Color? keyboardGroupTrigonometry,
    Color? transparent,
    Color? shadowGrey3,
    Color? shadowGrey5,
    Color? shadowGrey6,
    Color? shadowGrey7,
    Color? shadowGrey8,
    Color? shadowGrey10,
    Color? shadowGrey18,
    Color? indigo,
  }) {
    return AppColorsExtension(
      textHeadline: textHeadline ?? this.textHeadline,
      textDark: textDark ?? this.textDark,
      textBody: textBody ?? this.textBody,
      textDisable: textDisable ?? this.textDisable,
      textGrayMid: textGrayMid ?? this.textGrayMid,
      textInverse: textInverse ?? this.textInverse,
      textLink: textLink ?? this.textLink,
      textInfo: textInfo ?? this.textInfo,
      textWarning: textWarning ?? this.textWarning,
      textWarningStrong: textWarningStrong ?? this.textWarningStrong,
      textError: textError ?? this.textError,
      textSuccess: textSuccess ?? this.textSuccess,
      pageBackground: pageBackground ?? this.pageBackground,
      backgroundGrayLight: backgroundGrayLight ?? this.backgroundGrayLight,
      backgroundGrayMid: backgroundGrayMid ?? this.backgroundGrayMid,
      backgroundBlueLight: backgroundBlueLight ?? this.backgroundBlueLight,
      backgroundBlueMid: backgroundBlueMid ?? this.backgroundBlueMid,
      backgroundWorkedFirstBand:
          backgroundWorkedFirstBand ?? this.backgroundWorkedFirstBand,
      backgroundGreenLight: backgroundGreenLight ?? this.backgroundGreenLight,
      backgroundGreenMid: backgroundGreenMid ?? this.backgroundGreenMid,
      backgroundRedLight: backgroundRedLight ?? this.backgroundRedLight,
      backgroundRedMid: backgroundRedMid ?? this.backgroundRedMid,
      backgroundOrangeLight:
          backgroundOrangeLight ?? this.backgroundOrangeLight,
      backgroundOrangeMid: backgroundOrangeMid ?? this.backgroundOrangeMid,
      backgroundDarkGray: backgroundDarkGray ?? this.backgroundDarkGray,
      backgroundDarkOrient: backgroundDarkOrient ?? this.backgroundDarkOrient,
      orientLight: orientLight ?? this.orientLight,
      orientMid: orientMid ?? this.orientMid,
      lineLight: lineLight ?? this.lineLight,
      lineMid: lineMid ?? this.lineMid,
      lineDarkOutline: lineDarkOutline ?? this.lineDarkOutline,
      lineHighlight: lineHighlight ?? this.lineHighlight,
      lineWorkedFirstBand: lineWorkedFirstBand ?? this.lineWorkedFirstBand,
      lineBlue: lineBlue ?? this.lineBlue,
      outlineHover: outlineHover ?? this.outlineHover,
      outlineFocus: outlineFocus ?? this.outlineFocus,
      tabsHighlight: tabsHighlight ?? this.tabsHighlight,
      lineOrange: lineOrange ?? this.lineOrange,
      statusError: statusError ?? this.statusError,
      statusSuccess: statusSuccess ?? this.statusSuccess,
      buttonInverse: buttonInverse ?? this.buttonInverse,
      buttonSurface: buttonSurface ?? this.buttonSurface,
      buttonHover: buttonHover ?? this.buttonHover,
      buttonDisable: buttonDisable ?? this.buttonDisable,
      buttonPress: buttonPress ?? this.buttonPress,
      iconDark: iconDark ?? this.iconDark,
      iconGrayDark: iconGrayDark ?? this.iconGrayDark,
      iconGrayMid: iconGrayMid ?? this.iconGrayMid,
      iconGrayLight: iconGrayLight ?? this.iconGrayLight,
      iconWhite: iconWhite ?? this.iconWhite,
      iconRed: iconRed ?? this.iconRed,
      iconGreen: iconGreen ?? this.iconGreen,
      iconOrange: iconOrange ?? this.iconOrange,
      iconBlue: iconBlue ?? this.iconBlue,
      iconOrient: iconOrient ?? this.iconOrient,
      chipGrey: chipGrey ?? this.chipGrey,
      chipPrimary: chipPrimary ?? this.chipPrimary,
      chipRed: chipRed ?? this.chipRed,
      chipOrange: chipOrange ?? this.chipOrange,
      chipBlue: chipBlue ?? this.chipBlue,
      chipGreen: chipGreen ?? this.chipGreen,
      alertRed: alertRed ?? this.alertRed,
      alertRedOutline: alertRedOutline ?? this.alertRedOutline,
      alertOrange: alertOrange ?? this.alertOrange,
      alertBlue: alertBlue ?? this.alertBlue,
      alertGreen: alertGreen ?? this.alertGreen,
      keyboardNumbers: keyboardNumbers ?? this.keyboardNumbers,
      keyboardCalculate: keyboardCalculate ?? this.keyboardCalculate,
      keyboardUnits: keyboardUnits ?? this.keyboardUnits,
      keyboardFunctions: keyboardFunctions ?? this.keyboardFunctions,
      keyboardActions: keyboardActions ?? this.keyboardActions,
      keyboardMain: keyboardMain ?? this.keyboardMain,
      keyboardPressFlash: keyboardPressFlash ?? this.keyboardPressFlash,
      keyboardGroupGeometry:
          keyboardGroupGeometry ?? this.keyboardGroupGeometry,
      keyboardGroupShapes: keyboardGroupShapes ?? this.keyboardGroupShapes,
      keyboardGroupMaterials:
          keyboardGroupMaterials ?? this.keyboardGroupMaterials,
      keyboardGroupUnit: keyboardGroupUnit ?? this.keyboardGroupUnit,
      keyboardGroupTrigonometry:
          keyboardGroupTrigonometry ?? this.keyboardGroupTrigonometry,
      transparent: transparent ?? this.transparent,
      shadowGrey3: shadowGrey3 ?? this.shadowGrey3,
      shadowGrey5: shadowGrey5 ?? this.shadowGrey5,
      shadowGrey6: shadowGrey6 ?? this.shadowGrey6,
      shadowGrey7: shadowGrey7 ?? this.shadowGrey7,
      shadowGrey8: shadowGrey8 ?? this.shadowGrey8,
      shadowGrey10: shadowGrey10 ?? this.shadowGrey10,
      shadowGrey18: shadowGrey18 ?? this.shadowGrey18,
      indigo: indigo ?? this.indigo,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
      ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      textHeadline:
          Color.lerp(textHeadline, other.textHeadline, t) ?? textHeadline,
      textDark: Color.lerp(textDark, other.textDark, t) ?? textDark,
      textBody: Color.lerp(textBody, other.textBody, t) ?? textBody,
      textDisable: Color.lerp(textDisable, other.textDisable, t) ?? textDisable,
      textGrayMid: Color.lerp(textGrayMid, other.textGrayMid, t) ?? textGrayMid,
      textInverse: Color.lerp(textInverse, other.textInverse, t) ?? textInverse,
      textLink: Color.lerp(textLink, other.textLink, t) ?? textLink,
      textInfo: Color.lerp(textInfo, other.textInfo, t) ?? textInfo,
      textWarning: Color.lerp(textWarning, other.textWarning, t) ?? textWarning,
      textWarningStrong:
          Color.lerp(textWarningStrong, other.textWarningStrong, t) ??
              textWarningStrong,
      textError: Color.lerp(textError, other.textError, t) ?? textError,
      textSuccess: Color.lerp(textSuccess, other.textSuccess, t) ?? textSuccess,
      pageBackground:
          Color.lerp(pageBackground, other.pageBackground, t) ?? pageBackground,
      backgroundGrayLight:
          Color.lerp(backgroundGrayLight, other.backgroundGrayLight, t) ??
              backgroundGrayLight,
      backgroundGrayMid:
          Color.lerp(backgroundGrayMid, other.backgroundGrayMid, t) ??
              backgroundGrayMid,
      backgroundBlueLight:
          Color.lerp(backgroundBlueLight, other.backgroundBlueLight, t) ??
              backgroundBlueLight,
      backgroundBlueMid:
          Color.lerp(backgroundBlueMid, other.backgroundBlueMid, t) ??
              backgroundBlueMid,
      backgroundWorkedFirstBand: Color.lerp(
            backgroundWorkedFirstBand,
            other.backgroundWorkedFirstBand,
            t,
          ) ??
          backgroundWorkedFirstBand,
      backgroundGreenLight:
          Color.lerp(backgroundGreenLight, other.backgroundGreenLight, t) ??
              backgroundGreenLight,
      backgroundGreenMid:
          Color.lerp(backgroundGreenMid, other.backgroundGreenMid, t) ??
              backgroundGreenMid,
      backgroundRedLight:
          Color.lerp(backgroundRedLight, other.backgroundRedLight, t) ??
              backgroundRedLight,
      backgroundRedMid:
          Color.lerp(backgroundRedMid, other.backgroundRedMid, t) ??
              backgroundRedMid,
      backgroundOrangeLight:
          Color.lerp(backgroundOrangeLight, other.backgroundOrangeLight, t) ??
              backgroundOrangeLight,
      backgroundOrangeMid:
          Color.lerp(backgroundOrangeMid, other.backgroundOrangeMid, t) ??
              backgroundOrangeMid,
      backgroundDarkGray:
          Color.lerp(backgroundDarkGray, other.backgroundDarkGray, t) ??
              backgroundDarkGray,
      backgroundDarkOrient:
          Color.lerp(backgroundDarkOrient, other.backgroundDarkOrient, t) ??
              backgroundDarkOrient,
      orientLight: Color.lerp(orientLight, other.orientLight, t) ?? orientLight,
      orientMid: Color.lerp(orientMid, other.orientMid, t) ?? orientMid,
      lineLight: Color.lerp(lineLight, other.lineLight, t) ?? lineLight,
      lineMid: Color.lerp(lineMid, other.lineMid, t) ?? lineMid,
      lineDarkOutline: Color.lerp(lineDarkOutline, other.lineDarkOutline, t) ??
          lineDarkOutline,
      lineHighlight:
          Color.lerp(lineHighlight, other.lineHighlight, t) ?? lineHighlight,
      lineWorkedFirstBand:
          Color.lerp(lineWorkedFirstBand, other.lineWorkedFirstBand, t) ??
              lineWorkedFirstBand,
      lineBlue: Color.lerp(lineBlue, other.lineBlue, t) ?? lineBlue,
      outlineHover:
          Color.lerp(outlineHover, other.outlineHover, t) ?? outlineHover,
      outlineFocus:
          Color.lerp(outlineFocus, other.outlineFocus, t) ?? outlineFocus,
      tabsHighlight:
          Color.lerp(tabsHighlight, other.tabsHighlight, t) ?? tabsHighlight,
      lineOrange: Color.lerp(lineOrange, other.lineOrange, t) ?? lineOrange,
      statusError: Color.lerp(statusError, other.statusError, t) ?? statusError,
      statusSuccess:
          Color.lerp(statusSuccess, other.statusSuccess, t) ?? statusSuccess,
      buttonInverse:
          Color.lerp(buttonInverse, other.buttonInverse, t) ?? buttonInverse,
      buttonSurface:
          Color.lerp(buttonSurface, other.buttonSurface, t) ?? buttonSurface,
      buttonHover: Color.lerp(buttonHover, other.buttonHover, t) ?? buttonHover,
      buttonDisable:
          Color.lerp(buttonDisable, other.buttonDisable, t) ?? buttonDisable,
      buttonPress: Color.lerp(buttonPress, other.buttonPress, t) ?? buttonPress,
      iconDark: Color.lerp(iconDark, other.iconDark, t) ?? iconDark,
      iconGrayDark:
          Color.lerp(iconGrayDark, other.iconGrayDark, t) ?? iconGrayDark,
      iconGrayMid: Color.lerp(iconGrayMid, other.iconGrayMid, t) ?? iconGrayMid,
      iconGrayLight:
          Color.lerp(iconGrayLight, other.iconGrayLight, t) ?? iconGrayLight,
      iconWhite: Color.lerp(iconWhite, other.iconWhite, t) ?? iconWhite,
      iconRed: Color.lerp(iconRed, other.iconRed, t) ?? iconRed,
      iconGreen: Color.lerp(iconGreen, other.iconGreen, t) ?? iconGreen,
      iconOrange: Color.lerp(iconOrange, other.iconOrange, t) ?? iconOrange,
      iconBlue: Color.lerp(iconBlue, other.iconBlue, t) ?? iconBlue,
      iconOrient: Color.lerp(iconOrient, other.iconOrient, t) ?? iconOrient,
      chipGrey: Color.lerp(chipGrey, other.chipGrey, t) ?? chipGrey,
      chipPrimary: Color.lerp(chipPrimary, other.chipPrimary, t) ?? chipPrimary,
      chipRed: Color.lerp(chipRed, other.chipRed, t) ?? chipRed,
      chipOrange: Color.lerp(chipOrange, other.chipOrange, t) ?? chipOrange,
      chipBlue: Color.lerp(chipBlue, other.chipBlue, t) ?? chipBlue,
      chipGreen: Color.lerp(chipGreen, other.chipGreen, t) ?? chipGreen,
      alertRed: Color.lerp(alertRed, other.alertRed, t) ?? alertRed,
      alertRedOutline: Color.lerp(alertRedOutline, other.alertRedOutline, t) ??
          alertRedOutline,
      alertOrange: Color.lerp(alertOrange, other.alertOrange, t) ?? alertOrange,
      alertBlue: Color.lerp(alertBlue, other.alertBlue, t) ?? alertBlue,
      alertGreen: Color.lerp(alertGreen, other.alertGreen, t) ?? alertGreen,
      keyboardNumbers: Color.lerp(keyboardNumbers, other.keyboardNumbers, t) ??
          keyboardNumbers,
      keyboardCalculate:
          Color.lerp(keyboardCalculate, other.keyboardCalculate, t) ??
              keyboardCalculate,
      keyboardUnits:
          Color.lerp(keyboardUnits, other.keyboardUnits, t) ?? keyboardUnits,
      keyboardFunctions:
          Color.lerp(keyboardFunctions, other.keyboardFunctions, t) ??
              keyboardFunctions,
      keyboardActions: Color.lerp(keyboardActions, other.keyboardActions, t) ??
          keyboardActions,
      keyboardMain:
          Color.lerp(keyboardMain, other.keyboardMain, t) ?? keyboardMain,
      keyboardPressFlash:
          Color.lerp(keyboardPressFlash, other.keyboardPressFlash, t) ??
              keyboardPressFlash,
      keyboardGroupGeometry:
          Color.lerp(keyboardGroupGeometry, other.keyboardGroupGeometry, t) ??
              keyboardGroupGeometry,
      keyboardGroupShapes:
          Color.lerp(keyboardGroupShapes, other.keyboardGroupShapes, t) ??
              keyboardGroupShapes,
      keyboardGroupMaterials:
          Color.lerp(keyboardGroupMaterials, other.keyboardGroupMaterials, t) ??
              keyboardGroupMaterials,
      keyboardGroupUnit:
          Color.lerp(keyboardGroupUnit, other.keyboardGroupUnit, t) ??
              keyboardGroupUnit,
      keyboardGroupTrigonometry: Color.lerp(
            keyboardGroupTrigonometry,
            other.keyboardGroupTrigonometry,
            t,
          ) ??
          keyboardGroupTrigonometry,
      transparent: Color.lerp(transparent, other.transparent, t) ?? transparent,
      shadowGrey3: Color.lerp(shadowGrey3, other.shadowGrey3, t) ?? shadowGrey3,
      shadowGrey5: Color.lerp(shadowGrey5, other.shadowGrey5, t) ?? shadowGrey5,
      shadowGrey6: Color.lerp(shadowGrey6, other.shadowGrey6, t) ?? shadowGrey6,
      shadowGrey7: Color.lerp(shadowGrey7, other.shadowGrey7, t) ?? shadowGrey7,
      shadowGrey8: Color.lerp(shadowGrey8, other.shadowGrey8, t) ?? shadowGrey8,
      shadowGrey10:
          Color.lerp(shadowGrey10, other.shadowGrey10, t) ?? shadowGrey10,
      shadowGrey18:
          Color.lerp(shadowGrey18, other.shadowGrey18, t) ?? shadowGrey18,
      indigo: Color.lerp(indigo, other.indigo, t) ?? indigo,
    );
  }

  /// The default light-mode palette, used as a fallback wherever no
  /// [AppColorsExtension] is registered on the ambient [ThemeData].
  ///
  /// Delegates to [CoreTheme.lightAppColors] rather than keeping its own
  /// copy of the token mapping, so the two can't drift out of sync.
  static AppColorsExtension create() => CoreTheme.lightAppColors();

  /// The dark-mode counterpart of [create]. Prefer installing
  /// [CoreTheme.dark] on the ambient [ThemeData] instead of calling this
  /// directly — see [AppColorsTheme.coreColors] for the fallback this feeds.
  static AppColorsExtension createDark() => CoreTheme.darkAppColors();
}

/// Extension on [ThemeData] to easily access the [AppColorsExtension].
extension AppColorsTheme on ThemeData {
  /// Gets the core color styles.
  AppColorsExtension get coreColors =>
      extension<AppColorsExtension>() ?? AppColorsExtension.create();
}
