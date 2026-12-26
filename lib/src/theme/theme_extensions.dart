import 'package:flutter/material.dart';

import 'theme_data.dart';

/// The app's color tokens as a [ThemeExtension], so each widget gets the light
/// or dark value from its theme.
///
/// Read it with `AppColorsExtension.of(context)`. [CoreTheme.light] fills it
/// from the light token classes (such as [CoreTextColors]) and [CoreTheme.dark]
/// from the dark ones (such as [CoreDarkTextColors]).
///
/// The color words in the field docs, such as "darkest" or "white", describe
/// the light theme. The dark token's own doc describes the dark color.
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  // Text Colors
  /// Darkest text, for titles, headings and large amounts.
  /// Light: [CoreTextColors.headline]. Dark: [CoreDarkTextColors.headline].
  final Color textHeadline;

  /// Strong text one step lighter than [textHeadline], for labels
  /// and chip text.
  /// Light: [CoreTextColors.dark]. Dark: [CoreDarkTextColors.dark].
  final Color textDark;

  /// Default text for body copy, descriptions and values.
  /// Light: [CoreTextColors.body]. Dark: [CoreDarkTextColors.body].
  final Color textBody;

  /// Text of a disabled button, field or chip.
  /// Light: [CoreTextColors.disable]. Dark: [CoreDarkTextColors.disable].
  final Color textDisable;

  /// Muted gray text between [textBody] and
  /// [textDisable], used by the neutral status badge.
  /// Light: [CoreTextColors.grayMid]. Dark: [CoreDarkTextColors.grayMid].
  final Color textGrayMid;

  /// White text on a dark or brand fill, such as a tooltip or a keyboard key.
  /// Light: [CoreTextColors.inverse]. Dark: [CoreDarkTextColors.inverse].
  final Color textInverse;

  /// Brand teal text of links and text buttons.
  /// Light: [CoreTextColors.link]. Dark: [CoreDarkTextColors.link].
  final Color textLink;

  /// Blue text for information. No coreui component uses it yet.
  /// Light: [CoreTextColors.info]. Dark: [CoreDarkTextColors.info].
  final Color textInfo;

  /// Orange warning text on a light page. On an orange fill use
  /// [textWarningStrong]. No coreui component uses it yet.
  /// Light: [CoreTextColors.warning]. Dark: [CoreDarkTextColors.warning].
  final Color textWarning;

  /// Orange text that stays readable (4.5:1) on an orange fill, such as the
  /// warning status badge.
  /// Light: [CoreTextColors.warningStrong]. Dark:
  /// [CoreDarkTextColors.warningStrong].
  final Color textWarningStrong;

  /// Red text of error messages, such as a text field's error line.
  /// Light: [CoreTextColors.error]. Dark: [CoreDarkTextColors.error].
  final Color textError;

  /// Green text for a good or positive state, such as the imperial side of the
  /// unit switch.
  /// Light: [CoreTextColors.success]. Dark: [CoreDarkTextColors.success].
  final Color textSuccess;

  // Background Colors
  /// Background of the page and of bottom sheets.
  /// Light: [CoreBackgroundColors.pageBackground]. Dark:
  /// [CoreDarkBackgroundColors.pageBackground].
  final Color pageBackground;

  /// Lightest gray fill, for a quiet surface on the white page, such as the
  /// details row and the preference rows.
  /// Light: [CoreBackgroundColors.backgroundGrayLight]. Dark:
  /// [CoreDarkBackgroundColors.backgroundGrayLight].
  final Color backgroundGrayLight;

  /// Gray fill one step darker than [backgroundGrayLight], for a disabled
  /// calculator chip, a disabled search box and the neutral status badge.
  /// Light: [CoreBackgroundColors.backgroundGrayMid]. Dark:
  /// [CoreDarkBackgroundColors.backgroundGrayMid].
  final Color backgroundGrayMid;

  /// Palest blue fill for a highlighted area, such as the receipt toast and a
  /// dashed calculator chip.
  /// Light: [CoreBackgroundColors.backgroundBlueLight]. Dark:
  /// [CoreDarkBackgroundColors.backgroundBlueLight].
  final Color backgroundBlueLight;

  /// Light blue fill one step stronger than
  /// [backgroundBlueLight], such as the display area's
  /// history panel and a closed bracket chip.
  /// Light: [CoreBackgroundColors.backgroundBlueMid]. Dark:
  /// [CoreDarkBackgroundColors.backgroundBlueMid].
  final Color backgroundBlueMid;

  /// The fill of the band behind the part of a chain that is worked first
  /// (UX Design Doc rule 4.6).
  final Color backgroundWorkedFirstBand;

  /// Palest green fill for a success area. No coreui component uses it yet.
  /// Light: [CoreBackgroundColors.backgroundGreenLight]. Dark:
  /// [CoreDarkBackgroundColors.backgroundGreenLight].
  final Color backgroundGreenLight;

  /// Light green fill of the active calculator chip and of an open bracket
  /// chip.
  /// Light: [CoreBackgroundColors.backgroundGreenMid]. Dark:
  /// [CoreDarkBackgroundColors.backgroundGreenMid].
  final Color backgroundGreenMid;

  /// Palest red fill for an error area. No coreui component uses it yet.
  /// Light: [CoreBackgroundColors.backgroundRedLight]. Dark:
  /// [CoreDarkBackgroundColors.backgroundRedLight].
  final Color backgroundRedLight;

  /// Light red fill for a destructive or error area. No coreui component uses
  /// it yet.
  /// Light: [CoreBackgroundColors.backgroundRedMid]. Dark:
  /// [CoreDarkBackgroundColors.backgroundRedMid].
  final Color backgroundRedMid;

  /// Palest orange fill, behind the compact warning status badge.
  /// Light: [CoreBackgroundColors.backgroundOrangeLight]. Dark:
  /// [CoreDarkBackgroundColors.backgroundOrangeLight].
  final Color backgroundOrangeLight;

  /// Light orange fill for a warning area. No coreui component uses it yet.
  /// Light: [CoreBackgroundColors.backgroundOrangeMid]. Dark:
  /// [CoreDarkBackgroundColors.backgroundOrangeMid].
  final Color backgroundOrangeMid;

  /// Dark gray fill for a dark surface on a light page, such as the
  /// acknowledgement toast and the bottom nav bar.
  /// Light: [CoreBackgroundColors.backgroundDarkGray]. Dark:
  /// [CoreDarkBackgroundColors.backgroundDarkGray].
  final Color backgroundDarkGray;

  /// Deepest brand teal fill for a dark brand surface. No coreui component uses
  /// it yet.
  /// Light: [CoreBackgroundColors.backgroundDarkOrient]. Dark:
  /// [CoreDarkBackgroundColors.backgroundDarkOrient].
  final Color backgroundDarkOrient;

  /// Palest brand teal fill. No coreui component uses it yet.
  /// Light: [CoreBackgroundColors.backgroundOrientLight]. Dark:
  /// [CoreDarkBackgroundColors.backgroundOrientLight].
  final Color orientLight;

  /// Light brand teal fill behind the off side of the AI toggle.
  /// Light: [CoreBackgroundColors.backgroundOrientMid]. Dark:
  /// [CoreDarkBackgroundColors.backgroundOrientMid].
  final Color orientMid;

  // Border Colors
  /// Lightest line, for dividers and the edges of sheets and rows.
  /// Light: [CoreBorderColors.lineLight]. Dark:
  /// [CoreDarkBorderColors.lineLight].
  final Color lineLight;

  /// Gray border of a chip, switch or search box, and of a disabled text field.
  /// Light: [CoreBorderColors.lineMid]. Dark: [CoreDarkBorderColors.lineMid].
  final Color lineMid;

  /// Darker gray outline of a text field and the line under the tabs.
  /// Light: [CoreBorderColors.lineDarkOutline]. Dark:
  /// [CoreDarkBorderColors.lineDarkOutline].
  final Color lineDarkOutline;

  /// Blue border of a highlighted item, such as a focused chip or a highlighted
  /// size card.
  /// Light: [CoreBorderColors.lineHighlight]. Dark:
  /// [CoreDarkBorderColors.lineHighlight].
  final Color lineHighlight;

  /// The 1 px edge of the band behind the part of a chain that is worked
  /// first (UX Design Doc rule 4.6), on [backgroundWorkedFirstBand].
  final Color lineWorkedFirstBand;

  /// The rule on a `backgroundBlueLight` panel, where `lineLight` reads as
  /// grey on blue.
  final Color lineBlue;

  /// Dark brand teal border of a text field that is being edited, and of a
  /// selected chip.
  /// Light: [CoreBorderColors.outlineHover]. Dark:
  /// [CoreDarkBorderColors.outlineHover].
  final Color outlineHover;

  /// Focus ring: the outline drawn around a control that has keyboard focus.
  /// Light: [CoreBorderColors.outlineFocus]. Dark:
  /// [CoreDarkBorderColors.outlineFocus].
  final Color outlineFocus;

  /// Brand teal mark of the selected tab and the selected select button.
  /// Light: [CoreBorderColors.tabsHighlight]. Dark:
  /// [CoreDarkBorderColors.tabsHighlight].
  final Color tabsHighlight;

  /// Orange border of the warning status badge.
  /// Light: [CoreBorderColors.lineOrange]. Dark:
  /// [CoreDarkBorderColors.lineOrange].
  final Color lineOrange;

  // Status Colors
  /// Red error mark, such as a text field's error border and the lock switch.
  /// Light: [CoreStatusColors.error]. Dark: [CoreDarkStatusColors.error].
  final Color statusError;

  /// Green success mark, such as the tick circle of the acknowledgement toast.
  /// Light: [CoreStatusColors.success]. Dark: [CoreDarkStatusColors.success].
  final Color statusSuccess;

  // Button Colors
  /// White fill of a secondary button with a shadow and of a social button.
  /// These buttons use this color in light mode only.
  /// Light: [CoreButtonColors.inverse]. Dark: [CoreDarkButtonColors.inverse].
  final Color buttonInverse;

  /// Brand teal fill of a primary button, and border of a primary or secondary
  /// button.
  /// Light: [CoreButtonColors.surface]. Dark: [CoreDarkButtonColors.surface].
  final Color buttonSurface;

  /// Button fill under a pointer. No coreui component uses it yet.
  /// Light: [CoreButtonColors.hover]. Dark: [CoreDarkButtonColors.hover].
  final Color buttonHover;

  /// Fill of a disabled primary button and border of a disabled secondary
  /// button.
  /// Light: [CoreButtonColors.disable]. Dark: [CoreDarkButtonColors.disable].
  final Color buttonDisable;

  /// Fill of a primary button while it is pressed. Also the border of a pressed
  /// primary or secondary button, and the text of a pressed secondary button.
  /// Light: [CoreButtonColors.press]. Dark: [CoreDarkButtonColors.press].
  final Color buttonPress;

  // Icon Colors
  /// Brand teal, the default color of most icons, such as list row and
  /// navigation icons.
  /// Light: [CoreIconColors.dark]. Dark: [CoreDarkIconColors.dark].
  final Color iconDark;

  /// Near-black icon on a light key or chip, such as a neutral keyboard key or
  /// the active calculator chip.
  /// Light: [CoreIconColors.grayDark]. Dark: [CoreDarkIconColors.grayDark].
  final Color iconGrayDark;

  /// Gray of secondary icons, such as the sheet search box icon and a disabled
  /// calculator chip.
  /// Light: [CoreIconColors.grayMid]. Dark: [CoreDarkIconColors.grayMid].
  final Color iconGrayMid;

  /// Light gray of a quiet icon, such as the drag handle and the icon of a
  /// disabled search box.
  /// Light: [CoreIconColors.grayLight]. Dark: [CoreDarkIconColors.grayLight].
  final Color iconGrayLight;

  /// White icon on a dark fill, such as the bottom nav bar's calculator button.
  /// Light: [CoreIconColors.white]. Dark: [CoreDarkIconColors.white].
  final Color iconWhite;

  /// Red icon for errors, such as the error toast and the inline error row.
  /// Light: [CoreIconColors.red]. Dark: [CoreDarkIconColors.red].
  final Color iconRed;

  /// Green icon for success, such as the success toast.
  /// Light: [CoreIconColors.green]. Dark: [CoreDarkIconColors.green].
  final Color iconGreen;

  /// Orange icon of the warning toast.
  /// Light: [CoreIconColors.orange]. Dark: [CoreDarkIconColors.orange].
  final Color iconOrange;

  /// Blue icon of the info toast.
  /// Light: [CoreIconColors.blue]. Dark: [CoreDarkIconColors.blue].
  final Color iconBlue;

  /// Lighter brand teal icon of an editable, dashed or bracket calculator chip.
  /// Light: [CoreIconColors.orient]. Dark: [CoreDarkIconColors.orient].
  final Color iconOrient;

  // Chip Colors
  /// Fill of a resting chip, such as the input chip and the date filter chip.
  /// Light: [CoreChipColors.gray]. Dark: [CoreDarkChipColors.gray].
  final Color chipGrey;

  /// Light brand teal chip fill. No coreui component uses it yet.
  /// Light: [CoreChipColors.primary]. Dark: [CoreDarkChipColors.primary].
  final Color chipPrimary;

  /// Light red chip fill, such as the error chip in the history panel.
  /// Light: [CoreChipColors.red]. Dark: [CoreDarkChipColors.red].
  final Color chipRed;

  /// Light orange chip fill, behind the regular warning status badge.
  /// Light: [CoreChipColors.orange]. Dark: [CoreDarkChipColors.orange].
  final Color chipOrange;

  /// Light blue chip fill. No coreui component uses it yet.
  /// Light: [CoreChipColors.blue]. Dark: [CoreDarkChipColors.blue].
  final Color chipBlue;

  /// Light green chip fill. No coreui component uses it yet.
  /// Light: [CoreChipColors.green]. Dark: [CoreDarkChipColors.green].
  final Color chipGreen;

  // Alert Colors
  /// Fill of the error toast and the error calculator chip.
  /// Light: [CoreAlertColors.red]. Dark: [CoreDarkAlertColors.red].
  final Color alertRed;

  /// Border of the error calculator chip.
  /// Light: [CoreAlertColors.redOutline]. Dark:
  /// [CoreDarkAlertColors.redOutline].
  final Color alertRedOutline;

  /// Fill of the warning toast.
  /// Light: [CoreAlertColors.orange]. Dark: [CoreDarkAlertColors.orange].
  final Color alertOrange;

  /// Fill of the info toast.
  /// Light: [CoreAlertColors.blue]. Dark: [CoreDarkAlertColors.blue].
  final Color alertBlue;

  /// Fill of the success toast.
  /// Light: [CoreAlertColors.green]. Dark: [CoreDarkAlertColors.green].
  final Color alertGreen;

  // Keyboard Colors
  /// Fill of the digit keys and of the neutral control keys.
  /// Light: [CoreKeyboardColors.numbers]. Dark:
  /// [CoreDarkKeyboardColors.numbers].
  final Color keyboardNumbers;

  /// Fill of the operator keys, of an emphasised digit key and of the outlined
  /// More and bracket keys.
  /// Light: [CoreKeyboardColors.calculate]. Dark:
  /// [CoreDarkKeyboardColors.calculate].
  final Color keyboardCalculate;

  /// Fill of the unit keys on the keyboard. Also the color of a group's dot in
  /// the function key sheet, when the group has no accent color of its own.
  /// Light: [CoreKeyboardColors.units]. Dark: [CoreDarkKeyboardColors.units].
  final Color keyboardUnits;

  /// Accent of the function key strip when its group has no accent color of its
  /// own.
  /// Light: [CoreKeyboardColors.functions]. Dark:
  /// [CoreDarkKeyboardColors.functions].
  final Color keyboardFunctions;

  /// Fill of the Clear all key, and border and text of the outlined More and
  /// bracket keys.
  /// Light: [CoreKeyboardColors.actions]. Dark:
  /// [CoreDarkKeyboardColors.actions].
  final Color keyboardActions;

  /// Fill of the Delete key and of the result key
  /// ([CoreResultButton]).
  /// Light: [CoreKeyboardColors.main]. Dark: [CoreDarkKeyboardColors.main].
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
  /// No color at all, for a fill or border that is turned off.
  /// Light: [CorePrimitiveColors.transparent]. Dark:
  /// [CoreDarkKeyboardColors.transparent].
  final Color transparent;

  // Shadow Colors
  /// Shadow color at 3% opacity, for the faint layer of [CoreShadows.large] and
  /// [CoreShadows.extraLarge].
  /// Both modes: [CoreShadowColors.shadowGrey3].
  final Color shadowGrey3;

  /// Shadow color at 5% opacity, for [CoreShadows.extraSmall] and
  /// [CoreShadows.small].
  /// Both modes: [CoreShadowColors.shadowGrey5].
  final Color shadowGrey5;

  /// Shadow color at 6% opacity, for [CoreShadows.small], [CoreShadows.medium]
  /// and [CoreShadows.sticky].
  /// Both modes: [CoreShadowColors.shadowGrey6].
  final Color shadowGrey6;

  /// Shadow color at 7% opacity, for the outer layer of [CoreShadows.sticky].
  /// Both modes: [CoreShadowColors.shadowGrey7].
  final Color shadowGrey7;

  /// Shadow color at 8% opacity, for the outer layer of [CoreShadows.large] and
  /// [CoreShadows.extraLarge].
  /// Both modes: [CoreShadowColors.shadowGrey8].
  final Color shadowGrey8;

  /// Shadow color at 10% opacity, for [CoreShadows.medium] and the shadows of
  /// the app bar, the bottom nav bar and the sizes table.
  /// Both modes: [CoreShadowColors.shadowGrey10].
  final Color shadowGrey10;

  /// Shadow color at 18% opacity, for [CoreShadows.doubleExtraLarge].
  /// Both modes: [CoreShadowColors.shadowGrey18].
  final Color shadowGrey18;

  /// The indigo accent colour. Used by [_AIToggle] for the gradient fill.
  final Color indigo;

  /// Creates the set from one color per field. Use [CoreTheme.lightAppColors]
  /// or [CoreTheme.darkAppColors] rather than filling every field by hand.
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
