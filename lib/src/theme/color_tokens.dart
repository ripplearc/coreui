// ignore_for_file: unused_field

import 'package:flutter/material.dart';

/// Base color palette containing all core color definitions.
abstract class _CoreColorPalette {
  // Brand Colour
  static const Color brandOrient = Color(0xFF015B7C);

  // Gray
  static const Color gray25 = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF2F4F7);
  static const Color gray200 = Color(0xFFEAECF0);
  static const Color gray300 = Color(0xFFD0D5DD);
  static const Color gray400 = Color(0xFF98A2B3);
  static const Color gray500 = Color(0xFF667085);
  static const Color gray600 = Color(0xFF475467);
  static const Color gray700 = Color(0xFF344054);
  static const Color gray800 = Color(0xFF1D2939);
  static const Color gray900 = Color(0xFF101828);

  // Orient
  static const Color orient25 = Color(0xFFE7FFFF);
  static const Color orient50 = Color(0xFFC2FFFF);
  static const Color orient100 = Color(0xFF8DFFFE);
  static const Color orient200 = Color(0xFF00FDFF);
  static const Color orient300 = Color(0xFF00DFFF);
  static const Color orient400 = Color(0xFF00AEE0);
  static const Color orient500 = Color(0xFF00AEE0);
  static const Color orient600 = Color(0xFF0089B4);
  static const Color orient700 = Color(0xFF006D8F);
  static const Color orient800 = Color(0xFF015B7C);
  static const Color orient900 = Color(0xFF003A54);

  // Blue
  static const Color blue25 = Color(0xFFEEFAFF);
  static const Color blue50 = Color(0xFFDCF5FF);
  static const Color blue100 = Color(0xFFB2EEFF);
  static const Color blue200 = Color(0xFF6DE3FF);
  static const Color blue300 = Color(0xFF20D5FF);
  static const Color blue400 = Color(0xFF00C0FF);
  static const Color blue500 = Color(0xFF009BDF);
  static const Color blue600 = Color(0xFF007BB4);
  static const Color blue700 = Color(0xFF006B95);
  static const Color blue800 = Color(0xFF00557A);
  static const Color blue900 = Color(0xFF00344E);
  static const Color blueLine = Color(0xFFC7ECFA);

  // Red
  static const Color red25 = Color(0xFFFEF3F2);
  static const Color red50 = Color(0xFFFEF3F2);
  static const Color red100 = Color(0xFFFEE4E2);
  static const Color red200 = Color(0xFFFECDCA);
  static const Color red300 = Color(0xFFFDA29B);
  static const Color red400 = Color(0xFFF97066);
  static const Color red500 = Color(0xFFF04438);
  static const Color red600 = Color(0xFFD92D20);
  static const Color red700 = Color(0xFFBC3324);
  static const Color red800 = Color(0xFF80231C);
  static const Color red900 = Color(0xFF460D09);

  // Orange
  static const Color orange25 = Color(0xFFFFF6F2);
  static const Color orange50 = Color(0xFFFFF0E9);
  static const Color orange100 = Color(0xFFFAE0D4);
  static const Color orange200 = Color(0xFFF7B999);
  static const Color orange300 = Color(0xFFF39B65);
  static const Color orange400 = Color(0xFFEF7333);
  static const Color orange500 = Color(0xFFEB5000);
  static const Color orange600 = Color(0xFFCD5000);
  static const Color orange700 = Color(0xFFB03C00);
  static const Color orange800 = Color(0xFF822A0C);
  static const Color orange900 = Color(0xFF461204);

  // Green
  static const Color green25 = Color(0xFFEBFEF5);
  static const Color green50 = Color(0xFFCFFCE4);
  static const Color green100 = Color(0xFFA3F7CE);
  static const Color green200 = Color(0xFF68EDB5);
  static const Color green300 = Color(0xFF2CDB97);
  static const Color green400 = Color(0xFF07C280);
  static const Color green500 = Color(0xFF009E69);
  static const Color green600 = Color(0xFF007E57);
  static const Color green700 = Color(0xFF106446);
  static const Color green800 = Color(0xFF02523B);
  static const Color green900 = Color(0xFF002E22);

  // Utility
  static const Color transparent = Color(0x00000000);

  // Accents
  static const Color indigo = Color(0xFF6155F5);

  // Function-key group accents, the prototype's dot colours
  static const Color violet500 = Color(0xFF7A5AF8);
  static const Color royalBlue500 = Color(0xFF2970FF);
  static const Color amber500 = Color(0xFFF79009);
  static const Color emerald500 = Color(0xFF12B76A);

  // Worked-first band, the UX Design Doc's colours (rule 4.6)
  static const Color workedFirstBandFill = Color(0xFFE3E7EE);
  static const Color workedFirstBandEdge = Color(0xFFC4CBD6);
  static const Color workedFirstBandFillDark = Color(0xFF2B313A);
  static const Color workedFirstBandEdgeDark = Color(0xFF434C58);
}
// Text-related color tokens
// https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/Construculator-Visual-Design?node-id=1-601&t=TW26RstPBOLMrBqw-4

/// Light-mode text colors. [CoreTheme.light] puts them in [AppColorsExtension],
/// and widgets read them from there, so dark mode gets [CoreDarkTextColors].
class CoreTextColors {
  /// Darkest text, for titles, headings and large amounts.
  static const Color headline = _CoreColorPalette.gray900;

  /// Strong text one step lighter than [headline], for labels and chip text.
  static const Color dark = _CoreColorPalette.gray800;

  /// Default text for body copy, descriptions and values.
  static const Color body = _CoreColorPalette.gray600;

  /// Text of a disabled button, field or chip.
  static const Color disable = _CoreColorPalette.gray400;

  /// Muted gray text between [body] and [disable], used by the neutral status
  /// badge.
  static const Color grayMid = _CoreColorPalette.gray500;

  /// White text on a dark or brand fill, such as a tooltip or a keyboard key.
  static const Color inverse = _CoreColorPalette.gray25;

  /// Brand teal text of links and text buttons.
  static const Color link = _CoreColorPalette.orient800;

  /// Blue text for information. No coreui component uses it yet.
  static const Color info = _CoreColorPalette.blue600;

  /// Orange warning text on a light page. On an orange fill use
  /// [warningStrong]. No coreui component uses it yet.
  static const Color warning = _CoreColorPalette.orange600;

  /// Text colour for orange fills. Reaches 4.5:1 on them. [warning] stays for
  /// older uses. Mirrors Figma `Text Color/Warning` (Orange/700).
  static const Color warningStrong = _CoreColorPalette.orange700;

  /// Red text of error messages, such as a text field's error line.
  static const Color error = _CoreColorPalette.red600;

  /// Green text for a good or positive state, such as the imperial side of the
  /// unit switch.
  static const Color success = _CoreColorPalette.green600;
}

/// Light-mode background (fill) colors. Widgets read them through
/// [AppColorsExtension]; dark mode uses [CoreDarkBackgroundColors].
class CoreBackgroundColors {
  /// Mirrors Figma `Background/Page BG` (Grey/25, white).
  static const Color pageBackground = _CoreColorPalette.gray25;

  /// Lightest gray fill, for a quiet surface on the white page, such as the
  /// details row and the preference rows.
  static const Color backgroundGrayLight = _CoreColorPalette.gray50;

  /// Gray fill one step darker than [backgroundGrayLight], for a disabled
  /// calculator chip, a disabled search box and the neutral status badge.
  static const Color backgroundGrayMid = _CoreColorPalette.gray100;

  /// Palest blue fill for a highlighted area, such as the receipt toast and a
  /// dashed calculator chip.
  static const Color backgroundBlueLight = _CoreColorPalette.blue25;

  /// Light blue fill one step stronger than [backgroundBlueLight], such as the
  /// display area's history panel and a closed bracket chip.
  static const Color backgroundBlueMid = _CoreColorPalette.blue50;

  /// The fill of the band behind the part of a chain that is worked first
  /// (UX Design Doc rule 4.6), a colour the doc gives rather than a step of
  /// a palette scale.
  static const Color backgroundWorkedFirstBand =
      _CoreColorPalette.workedFirstBandFill;

  /// Palest green fill for a success area. No coreui component uses it yet.
  static const Color backgroundGreenLight = _CoreColorPalette.green25;

  /// Light green fill of the active calculator chip and of an open bracket
  /// chip.
  static const Color backgroundGreenMid = _CoreColorPalette.green50;

  /// Palest red fill for an error area. No coreui component uses it yet.
  static const Color backgroundRedLight = _CoreColorPalette.red25;

  /// Light red fill for a destructive or error area. No coreui component uses
  /// it yet.
  static const Color backgroundRedMid = _CoreColorPalette.red50;

  /// Palest orange fill, behind the compact warning status badge.
  static const Color backgroundOrangeLight = _CoreColorPalette.orange25;

  /// Light orange fill for a warning area. No coreui component uses it yet.
  static const Color backgroundOrangeMid = _CoreColorPalette.orange50;

  /// Dark gray fill for a dark surface on a light page, such as the
  /// acknowledgement toast and the bottom nav bar.
  static const Color backgroundDarkGray = _CoreColorPalette.gray800;

  /// Deepest brand teal fill for a dark brand surface. No coreui component uses
  /// it yet.
  static const Color backgroundDarkOrient = _CoreColorPalette.orient900;

  /// Palest brand teal fill. No coreui component uses it yet.
  static const Color backgroundOrientLight = _CoreColorPalette.orient25;

  /// Light brand teal fill behind the off side of the AI toggle.
  static const Color backgroundOrientMid = _CoreColorPalette.orient50;
}

/// Light-mode border, divider and outline colors. Widgets read them through
/// [AppColorsExtension]; dark mode uses [CoreDarkBorderColors].
class CoreBorderColors {
  /// Lightest line, for dividers and the edges of sheets and rows.
  static const Color lineLight = _CoreColorPalette.gray200;

  /// Gray border of a chip, switch or search box, and of a disabled text field.
  static const Color lineMid = _CoreColorPalette.gray300;

  /// Darker gray outline of a text field and the line under the tabs.
  static const Color lineDarkOutline = _CoreColorPalette.gray400;

  /// Blue border of a highlighted item, such as a focused chip or a highlighted
  /// size card.
  static const Color lineHighlight = _CoreColorPalette.blue200;

  /// Pale blue divider inside a blue card, such as the estimate summary card.
  static const Color lineBlue = _CoreColorPalette.blueLine;

  /// The 1 px edge of the band behind the part of a chain that is worked
  /// first (UX Design Doc rule 4.6), a colour the doc gives rather than a
  /// step of a palette scale.
  static const Color lineWorkedFirstBand =
      _CoreColorPalette.workedFirstBandEdge;

  /// Dark brand teal border of a text field that is being edited, and of a
  /// selected chip.
  static const Color outlineHover = _CoreColorPalette.orient900;

  /// Focus ring: the outline drawn around a control that has keyboard focus.
  static const Color outlineFocus = _CoreColorPalette.orient800;

  /// Brand teal mark of the selected tab and the selected select button.
  static const Color tabsHighlight = _CoreColorPalette.orient500;

  /// Orange border. Mirrors Figma `Boarder Color/Warning`.
  static const Color lineOrange = _CoreColorPalette.orange200;
}

/// Light-mode colors for error and success marks that are not text. Dark mode
/// uses [CoreDarkStatusColors].
class CoreStatusColors {
  /// Red error mark, such as a text field's error border and the lock switch.
  static const Color error = _CoreColorPalette.red500;

  /// Green success mark, such as the tick circle of the acknowledgement toast.
  static const Color success = _CoreColorPalette.green500;
}

/// Light-mode colors of the calculator keyboard keys and of its function
/// groups. Dark mode uses [CoreDarkKeyboardColors].
class CoreKeyboardColors {
  /// Fill of the digit keys and of the neutral control keys.
  static const Color numbers = _CoreColorPalette.gray200;

  /// Fill of the operator keys, of an emphasised digit key and of the outlined
  /// More and bracket keys.
  static const Color calculate = _CoreColorPalette.blue50;

  /// Fill of the unit keys on the keyboard. Also the color of a group's dot in
  /// the function key sheet, when the group has no accent color of its own.
  static const Color units = _CoreColorPalette.blue200;

  /// Accent of the function key strip when its group has no accent color of its
  /// own.
  static const Color functions = _CoreColorPalette.blue600;

  /// Fill of the Clear all key, and border and text of the outlined More and
  /// bracket keys.
  static const Color actions = _CoreColorPalette.blue700;

  /// Fill of the Delete key and of the result key ([CoreResultButton]).
  static const Color main = _CoreColorPalette.blue800;

  /// No fill. Kept to mirror [CoreDarkKeyboardColors.transparent]; the light
  /// theme takes [CorePrimitiveColors.transparent] instead.
  static const Color transparent = _CoreColorPalette.transparent;

  /// The flash drawn over a key while it is pressed.
  static const Color pressFlash = _CoreColorPalette.gray300;

  /// The Basic geometry group's dot, 7.21:1 on the page background.
  static const Color groupGeometry = _CoreColorPalette.orient800;

  /// The Shapes group's dot, 4.33:1 on the page background.
  static const Color groupShapes = _CoreColorPalette.violet500;

  /// The Materials group's dot, 3.54:1 on the page background. The
  /// prototype's amber reaches only 2.25:1 on the light sheet.
  static const Color groupMaterials = _CoreColorPalette.orange500;

  /// The Unit group's dot, 4.14:1 on the page background.
  static const Color groupUnit = _CoreColorPalette.royalBlue500;

  /// The Trigonometry group's dot, 3.30:1 on the page background. The
  /// prototype's green reaches only 2.51:1 on the light sheet.
  static const Color groupTrigonometry = _CoreColorPalette.green500;
}

/// Light-mode icon colors. Dark mode uses [CoreDarkIconColors].
class CoreIconColors {
  /// Brand teal, the default color of most icons, such as list row and
  /// navigation icons.
  static const Color dark = _CoreColorPalette.orient800;

  /// Near-black icon on a light key or chip, such as a neutral keyboard key or
  /// the active calculator chip.
  static const Color grayDark = _CoreColorPalette.gray900;

  /// Gray of secondary icons, such as the sheet search box icon and a disabled
  /// calculator chip.
  static const Color grayMid = _CoreColorPalette.gray500;

  /// Light gray of a quiet icon, such as the drag handle and the icon of a
  /// disabled search box.
  static const Color grayLight = _CoreColorPalette.gray400;

  /// White icon on a dark fill, such as the bottom nav bar's calculator button.
  static const Color white = _CoreColorPalette.gray25;

  /// Red icon for errors, such as the error toast and the inline error row.
  static const Color red = _CoreColorPalette.red600;

  /// Green icon for success, such as the success toast.
  static const Color green = _CoreColorPalette.green500;

  /// Orange icon of the warning toast.
  static const Color orange = _CoreColorPalette.orange500;

  /// Blue icon of the info toast.
  static const Color blue = _CoreColorPalette.blue600;

  /// Lighter brand teal icon of an editable, dashed or bracket calculator chip.
  static const Color orient = _CoreColorPalette.orient600;
}

/// Light-mode chip fill colors. Dark mode uses [CoreDarkChipColors].
class CoreChipColors {
  /// Fill of a resting chip, such as the input chip and the date filter chip.
  static const Color gray = _CoreColorPalette.gray100;

  /// Light brand teal chip fill. No coreui component uses it yet.
  static const Color primary = _CoreColorPalette.orient50;

  /// Light red chip fill, such as the error chip in the history panel.
  static const Color red = _CoreColorPalette.red50;

  /// Light orange chip fill, behind the regular warning status badge.
  static const Color orange = _CoreColorPalette.orange50;

  /// Light blue chip fill. No coreui component uses it yet.
  static const Color blue = _CoreColorPalette.blue50;

  /// Light green chip fill. No coreui component uses it yet.
  static const Color green = _CoreColorPalette.green50;
}

/// Light-mode [CoreButton] colors. Dark mode uses [CoreDarkButtonColors].
class CoreButtonColors {
  /// White fill of a secondary button with a shadow and of a social button.
  static const Color inverse = _CoreColorPalette.gray25;

  /// Brand teal fill of a primary button, and border of a primary or secondary
  /// button.
  static const Color surface = _CoreColorPalette.orient800;

  /// Button fill under a pointer. No coreui component uses it yet.
  static const Color hover = _CoreColorPalette.orient700;

  /// Fill of a disabled primary button and border of a disabled secondary
  /// button.
  static const Color disable = _CoreColorPalette.gray300;

  /// Fill of a primary button while it is pressed. Also the border of a pressed
  /// primary or secondary button, and the text of a pressed secondary button.
  static const Color press = _CoreColorPalette.orient700;
}

/// Light-mode fills of the toasts and of the error calculator chip. Dark mode
/// uses [CoreDarkAlertColors].
class CoreAlertColors {
  /// Fill of the error toast and the error calculator chip.
  static const Color red = _CoreColorPalette.red100;

  /// Border of the error calculator chip.
  static const Color redOutline = _CoreColorPalette.red200;

  /// Fill of the warning toast.
  static const Color orange = _CoreColorPalette.orange100;

  /// Fill of the info toast.
  static const Color blue = _CoreColorPalette.blue100;

  /// Fill of the success toast.
  static const Color green = _CoreColorPalette.green100;
}

/// Shadow colors: the darkest gray of the palette at a low opacity. The number
/// in each name is the opacity in percent. [CoreShadows] builds its shadows
/// from them.
class CoreShadowColors {
  /// 3% opacity, for the faint layer of [CoreShadows.large] and
  /// [CoreShadows.extraLarge].
  static final Color shadowGrey3 =
      _CoreColorPalette.gray900.withAlpha((0.03 * 255).toInt());

  /// 5% opacity, for [CoreShadows.extraSmall] and [CoreShadows.small].
  static final Color shadowGrey5 =
      _CoreColorPalette.gray900.withAlpha((0.05 * 255).toInt());

  /// 6% opacity, for [CoreShadows.small], [CoreShadows.medium] and
  /// [CoreShadows.sticky].
  static final Color shadowGrey6 =
      _CoreColorPalette.gray900.withAlpha((0.06 * 255).toInt());

  /// 7% opacity, for the outer layer of [CoreShadows.sticky].
  static final Color shadowGrey7 =
      _CoreColorPalette.gray900.withAlpha((0.07 * 255).toInt());

  /// 8% opacity, for the outer layer of [CoreShadows.large] and
  /// [CoreShadows.extraLarge].
  static final Color shadowGrey8 =
      _CoreColorPalette.gray900.withAlpha((0.08 * 255).toInt());

  /// 10% opacity, for [CoreShadows.medium] and the shadows of the app bar,
  /// the bottom nav bar and the sizes table.
  static final Color shadowGrey10 =
      _CoreColorPalette.gray900.withAlpha((0.10 * 255).toInt());

  /// 18% opacity, for [CoreShadows.doubleExtraLarge].
  static final Color shadowGrey18 =
      _CoreColorPalette.gray900.withAlpha((0.18 * 255).toInt());

  /// 28% opacity, for [CoreShadows.floating], the shadow under a dark surface
  /// such as the acknowledgement toast.
  static final Color shadowGrey28 =
      _CoreColorPalette.gray900.withAlpha((0.28 * 255).toInt());
}

/// Brand colors that sit outside the light and dark token classes. It holds
/// [orient], the color [CoreTheme] uses as [ThemeData.primaryColor].
class CoreBrandColors {
  /// Deepest brand teal. [CoreTheme] sets it as [ThemeData.primaryColor] in
  /// both modes.
  static const Color orient = _CoreColorPalette.orient900;
}

/// Primitive color tokens used as foundational values in the design system.
class CorePrimitiveColors {
  /// No color at all, for a fill or border that is turned off, such as a
  /// secondary button with no shadow.
  static const Color transparent = _CoreColorPalette.transparent;
}

/// Accent colour tokens used for branded UI elements.
class CoreAccentsColors {
  /// The indigo accent colour, used for the AI toggle gradient.
  static const Color indigo = _CoreColorPalette.indigo;
}

// ─────────────────────────────────────────────────────────────────────────────
// Dark theme semantic tokens
// Mirrors every light-mode token class; values are the inverted palette steps.
// Figma source: "Dark Theme Tokens" collection, 2026-06-24 audit.
// Note: Figma's Orient/400 (#00dfff) maps to code orient300; the palette
// numbering diverges by one step for Orient and Blue families.
// ─────────────────────────────────────────────────────────────────────────────

/// Dark-mode text color tokens. Mirror of the light text classes using
/// inverted palette steps — gray25 for headline, gray300 for body.
class CoreDarkTextColors {
  /// Dark-mode [CoreTextColors.headline]: near-white titles and large amounts.
  static const Color headline = _CoreColorPalette.gray25;

  /// Dark-mode [CoreTextColors.dark]: very light gray labels and chip text.
  static const Color dark = _CoreColorPalette.gray100;

  /// Dark-mode [CoreTextColors.body]: light gray body text.
  static const Color body = _CoreColorPalette.gray300;

  /// Dark-mode [CoreTextColors.disable]: mid gray disabled text.
  static const Color disable = _CoreColorPalette.gray500;

  /// Dark-mode [CoreTextColors.grayMid]: light gray muted text, the same as
  /// [body].
  static const Color grayMid = _CoreColorPalette.gray300;

  /// Dark-mode [CoreTextColors.inverse]: near-black text on a light fill.
  static const Color inverse = _CoreColorPalette.gray900;

  /// Dark-mode [CoreTextColors.link]: a lighter teal that stays readable on the
  /// dark page.
  static const Color link = _CoreColorPalette.orient300;

  /// Dark-mode [CoreTextColors.info]: light blue information text.
  static const Color info = _CoreColorPalette.blue300;

  /// Dark-mode [CoreTextColors.warning]: light orange warning text.
  static const Color warning = _CoreColorPalette.orange300;

  /// Dark-mode text colour for orange fills. Reaches 4.5:1 on them. [warning]
  /// stays for older uses. Mirrors Figma `Text Color/Warning`.
  static const Color warningStrong = _CoreColorPalette.orange200;

  /// Dark-mode [CoreTextColors.error]: light red error text.
  static const Color error = _CoreColorPalette.red300;

  /// Dark-mode [CoreTextColors.success]: light green success text.
  static const Color success = _CoreColorPalette.green300;
}

/// Dark-mode background color tokens. Surfaces shift to deep gray and
/// saturated palette steps (e.g. blue900, green900) for tinted areas.
class CoreDarkBackgroundColors {
  /// Dark-mode [CoreBackgroundColors.pageBackground]: the near-black page.
  static const Color pageBackground = _CoreColorPalette.gray900;

  /// Dark-mode [CoreBackgroundColors.backgroundGrayLight]: a dark gray surface
  /// on the page.
  static const Color backgroundGrayLight = _CoreColorPalette.gray800;

  /// Dark-mode [CoreBackgroundColors.backgroundGrayMid]: a gray one step
  /// lighter than [backgroundGrayLight].
  static const Color backgroundGrayMid = _CoreColorPalette.gray700;

  /// Dark-mode [CoreBackgroundColors.backgroundBlueLight]: a deep blue selected
  /// or highlighted area.
  static const Color backgroundBlueLight = _CoreColorPalette.blue900;

  /// Dark-mode [CoreBackgroundColors.backgroundBlueMid]: a blue one step
  /// lighter than [backgroundBlueLight].
  static const Color backgroundBlueMid = _CoreColorPalette.blue800;

  /// The dark-mode fill of the band behind the part of a chain that is
  /// worked first (UX Design Doc rule 4.6), a colour the doc gives rather
  /// than a step of a palette scale.
  static const Color backgroundWorkedFirstBand =
      _CoreColorPalette.workedFirstBandFillDark;

  /// Dark-mode [CoreBackgroundColors.backgroundGreenLight]: a deep green
  /// success area.
  static const Color backgroundGreenLight = _CoreColorPalette.green900;

  /// Dark-mode [CoreBackgroundColors.backgroundGreenMid]: the green of the
  /// active calculator chip.
  static const Color backgroundGreenMid = _CoreColorPalette.green800;

  /// Dark-mode [CoreBackgroundColors.backgroundRedLight]: a deep red error
  /// area.
  static const Color backgroundRedLight = _CoreColorPalette.red900;

  /// Dark-mode [CoreBackgroundColors.backgroundRedMid]: a red one step lighter
  /// than [backgroundRedLight].
  static const Color backgroundRedMid = _CoreColorPalette.red800;

  /// Dark-mode [CoreBackgroundColors.backgroundOrangeLight]: a deep orange
  /// warning area.
  static const Color backgroundOrangeLight = _CoreColorPalette.orange900;

  /// Dark-mode [CoreBackgroundColors.backgroundOrangeMid]: an orange one step
  /// lighter than [backgroundOrangeLight].
  static const Color backgroundOrangeMid = _CoreColorPalette.orange800;

  /// Dark-mode [CoreBackgroundColors.backgroundDarkGray]: the same near-black
  /// as [pageBackground].
  static const Color backgroundDarkGray = _CoreColorPalette.gray900;

  /// Dark-mode [CoreBackgroundColors.backgroundDarkOrient]: a deep brand teal
  /// surface.
  static const Color backgroundDarkOrient = _CoreColorPalette.orient700;

  /// Dark-mode [CoreBackgroundColors.backgroundOrientLight]: the deepest brand
  /// teal.
  static const Color backgroundOrientLight = _CoreColorPalette.orient900;

  /// Dark-mode [CoreBackgroundColors.backgroundOrientMid]: a brand teal one
  /// step lighter than [backgroundOrientLight].
  static const Color backgroundOrientMid = _CoreColorPalette.orient800;
}

/// Dark-mode border and outline color tokens. Lines use mid-gray steps;
/// focus and highlight outlines use orient300/200 for sufficient contrast.
class CoreDarkBorderColors {
  /// Dark-mode [CoreBorderColors.lineLight]: a dark gray divider.
  static const Color lineLight = _CoreColorPalette.gray700;

  /// Dark-mode [CoreBorderColors.lineMid]: a gray border one step lighter than
  /// [lineLight].
  static const Color lineMid = _CoreColorPalette.gray600;

  /// Dark-mode [CoreBorderColors.lineDarkOutline]: the mid gray outline of a
  /// text field.
  static const Color lineDarkOutline = _CoreColorPalette.gray500;

  /// Dark-mode [CoreBorderColors.lineHighlight]: a bright blue highlight
  /// border.
  static const Color lineHighlight = _CoreColorPalette.blue400;

  /// Dark-mode [CoreBorderColors.lineBlue]: a deep blue divider inside a blue
  /// card.
  static const Color lineBlue = _CoreColorPalette.blue800;

  /// The dark-mode edge of the band behind the part of a chain that is
  /// worked first (UX Design Doc rule 4.6), a colour the doc gives rather
  /// than a step of a palette scale.
  static const Color lineWorkedFirstBand =
      _CoreColorPalette.workedFirstBandEdgeDark;

  /// Dark-mode [CoreBorderColors.outlineHover]: a light teal border of a field
  /// being edited.
  static const Color outlineHover = _CoreColorPalette.orient300;

  /// Dark-mode [CoreBorderColors.outlineFocus]: a bright teal focus ring.
  static const Color outlineFocus = _CoreColorPalette.orient200;

  /// Dark-mode [CoreBorderColors.tabsHighlight]: a light teal mark of the
  /// selected tab.
  static const Color tabsHighlight = _CoreColorPalette.orient300;

  /// Dark-mode orange border. Mirrors Figma `Boarder Color/Warning`.
  static const Color lineOrange = _CoreColorPalette.orange300;
}

/// Dark-mode status color tokens for error and success states.
class CoreDarkStatusColors {
  /// Dark-mode [CoreStatusColors.error]: a lighter red error mark.
  static const Color error = _CoreColorPalette.red400;

  /// Dark-mode [CoreStatusColors.success]: a lighter green success mark.
  static const Color success = _CoreColorPalette.green400;
}

/// Dark-mode keyboard key color tokens. Key surfaces use deep blue and gray
/// steps to remain legible on the dark scaffold.
class CoreDarkKeyboardColors {
  /// Dark-mode [CoreKeyboardColors.numbers]: dark gray digit keys.
  static const Color numbers = _CoreColorPalette.gray700;

  /// Dark-mode [CoreKeyboardColors.calculate]: deep blue operator keys.
  static const Color calculate = _CoreColorPalette.blue800;

  /// Dark-mode [CoreKeyboardColors.units]: blue unit keys.
  static const Color units = _CoreColorPalette.blue700;

  /// Dark-mode [CoreKeyboardColors.functions]: a dark gray function key strip
  /// accent.
  static const Color functions = _CoreColorPalette.gray800;

  /// Dark-mode [CoreKeyboardColors.actions]: the light blue Clear all key.
  static const Color actions = _CoreColorPalette.blue300;

  /// Dark-mode [CoreKeyboardColors.main]: the teal Delete and result keys.
  static const Color main = _CoreColorPalette.orient400;

  /// Dark-mode [CoreKeyboardColors.transparent]: no fill. The dark theme uses
  /// it as [AppColorsExtension.transparent].
  static const Color transparent = _CoreColorPalette.transparent;

  /// The flash drawn over a key while it is pressed.
  static const Color pressFlash = _CoreColorPalette.gray500;

  /// The Basic geometry group's dot, 6.87:1 on the dark page background.
  /// The prototype's deep teal reaches only 2.36:1 there, and `orient700`,
  /// the nearest step that passes, does so at 3.03:1 with no margin, so the
  /// dot takes the teal the dark keyboard already uses for [main].
  static const Color groupGeometry = _CoreColorPalette.orient400;

  /// The Shapes group's dot, 3.93:1 on the dark page background.
  static const Color groupShapes = _CoreColorPalette.violet500;

  /// The Materials group's dot, 7.56:1 on the dark page background.
  static const Color groupMaterials = _CoreColorPalette.amber500;

  /// The Unit group's dot, 4.10:1 on the dark page background.
  static const Color groupUnit = _CoreColorPalette.royalBlue500;

  /// The Trigonometry group's dot, 6.77:1 on the dark page background.
  static const Color groupTrigonometry = _CoreColorPalette.emerald500;
}

/// Dark-mode icon color tokens. Primary icon color shifts to orient300;
/// gray variants use light palette steps for contrast on dark surfaces.
class CoreDarkIconColors {
  /// Dark-mode [CoreIconColors.dark]: a light teal default icon.
  static const Color dark = _CoreColorPalette.orient300;

  /// Dark-mode [CoreIconColors.grayDark]: a very light gray icon on a dark key
  /// or chip.
  static const Color grayDark = _CoreColorPalette.gray100;

  /// Dark-mode [CoreIconColors.grayMid]: a gray secondary icon.
  static const Color grayMid = _CoreColorPalette.gray400;

  /// Dark-mode [CoreIconColors.grayLight]: a darker gray quiet icon.
  static const Color grayLight = _CoreColorPalette.gray500;

  /// Dark-mode [CoreIconColors.white]: stays white.
  static const Color white = _CoreColorPalette.gray25;

  /// Dark-mode [CoreIconColors.red]: a light red error icon.
  static const Color red = _CoreColorPalette.red300;

  /// Dark-mode [CoreIconColors.green]: a light green success icon.
  static const Color green = _CoreColorPalette.green300;

  /// Dark-mode [CoreIconColors.orange]: a light orange warning icon.
  static const Color orange = _CoreColorPalette.orange300;

  /// Dark-mode [CoreIconColors.blue]: a light blue info icon.
  static const Color blue = _CoreColorPalette.blue300;

  /// Dark-mode [CoreIconColors.orient]: the same light teal as [dark].
  static const Color orient = _CoreColorPalette.orient300;
}

/// Dark-mode chip color tokens. Chip backgrounds use deep palette steps
/// (e.g. orient800, blue800) so chips remain distinct on dark surfaces.
class CoreDarkChipColors {
  /// Dark-mode [CoreChipColors.gray]: a dark gray resting chip.
  static const Color gray = _CoreColorPalette.gray700;

  /// Dark-mode [CoreChipColors.primary]: a deep brand teal chip.
  static const Color primary = _CoreColorPalette.orient800;

  /// Dark-mode [CoreChipColors.red]: a deep red chip.
  static const Color red = _CoreColorPalette.red800;

  /// Dark-mode [CoreChipColors.orange]: a deep orange chip.
  static const Color orange = _CoreColorPalette.orange800;

  /// Dark-mode [CoreChipColors.blue]: a deep blue chip.
  static const Color blue = _CoreColorPalette.blue800;

  /// Dark-mode [CoreChipColors.green]: a deep green chip.
  static const Color green = _CoreColorPalette.green800;
}

/// Dark-mode button color tokens. Primary surface uses orient400; disabled
/// state uses gray700 to stay visually muted on dark backgrounds.
class CoreDarkButtonColors {
  /// Dark-mode [CoreButtonColors.inverse]: stays white.
  static const Color inverse = _CoreColorPalette.gray25;

  /// Dark-mode [CoreButtonColors.surface]: a bright teal primary button.
  static const Color surface = _CoreColorPalette.orient400;

  /// Dark-mode [CoreButtonColors.hover]: a lighter teal under a pointer.
  static const Color hover = _CoreColorPalette.orient300;

  /// Dark-mode [CoreButtonColors.disable]: a dark gray disabled button.
  static const Color disable = _CoreColorPalette.gray700;

  /// Dark-mode [CoreButtonColors.press]: a light teal while pressed.
  static const Color press = _CoreColorPalette.orient200;
}

/// Dark-mode alert background color tokens. Deep palette steps (800) keep
/// alert surfaces tinted but not overpowering on dark scaffolds.
class CoreDarkAlertColors {
  /// Dark-mode [CoreAlertColors.red]: a deep red error toast.
  static const Color red = _CoreColorPalette.red800;

  /// Dark-mode [CoreAlertColors.redOutline]: a red border one step lighter than
  /// [red].
  static const Color redOutline = _CoreColorPalette.red700;

  /// Dark-mode [CoreAlertColors.orange]: a deep orange warning toast.
  static const Color orange = _CoreColorPalette.orange800;

  /// Dark-mode [CoreAlertColors.blue]: a deep blue info toast.
  static const Color blue = _CoreColorPalette.blue800;

  /// Dark-mode [CoreAlertColors.green]: a deep green success toast.
  static const Color green = _CoreColorPalette.green800;
}
