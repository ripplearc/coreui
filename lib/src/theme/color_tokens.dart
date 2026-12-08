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

class CoreTextColors {
  static const Color headline = _CoreColorPalette.gray900;
  static const Color dark = _CoreColorPalette.gray800;
  static const Color body = _CoreColorPalette.gray600;
  static const Color disable = _CoreColorPalette.gray400;
  static const Color grayMid = _CoreColorPalette.gray500;
  static const Color inverse = _CoreColorPalette.gray25;
  static const Color link = _CoreColorPalette.orient800;
  static const Color info = _CoreColorPalette.blue600;
  static const Color warning = _CoreColorPalette.orange600;

  /// Text colour for orange fills. Reaches 4.5:1 on them. [warning] stays for
  /// older uses. Mirrors Figma `Text Color/Warning` (Orange/700).
  static const Color warningStrong = _CoreColorPalette.orange700;
  static const Color error = _CoreColorPalette.red600;
  static const Color success = _CoreColorPalette.green600;
}

// Background-related color tokens
class CoreBackgroundColors {
  /// Mirrors Figma `Background/Page BG` (Grey/25, white).
  static const Color pageBackground = _CoreColorPalette.gray25;
  static const Color backgroundGrayLight = _CoreColorPalette.gray50;
  static const Color backgroundGrayMid = _CoreColorPalette.gray100;
  static const Color backgroundBlueLight = _CoreColorPalette.blue25;
  static const Color backgroundBlueMid = _CoreColorPalette.blue50;

  /// The fill of the band behind the part of a chain that is worked first
  /// (UX Design Doc rule 4.6), a colour the doc gives rather than a step of
  /// a palette scale.
  static const Color backgroundWorkedFirstBand =
      _CoreColorPalette.workedFirstBandFill;
  static const Color backgroundGreenLight = _CoreColorPalette.green25;
  static const Color backgroundGreenMid = _CoreColorPalette.green50;
  static const Color backgroundRedLight = _CoreColorPalette.red25;
  static const Color backgroundRedMid = _CoreColorPalette.red50;
  static const Color backgroundOrangeLight = _CoreColorPalette.orange25;
  static const Color backgroundOrangeMid = _CoreColorPalette.orange50;
  static const Color backgroundDarkGray = _CoreColorPalette.gray800;
  static const Color backgroundDarkOrient = _CoreColorPalette.orient900;
  static const Color backgroundOrientLight = _CoreColorPalette.orient25;
  static const Color backgroundOrientMid = _CoreColorPalette.orient50;
}

// Border-related color tokens
class CoreBorderColors {
  static const Color lineLight = _CoreColorPalette.gray200;
  static const Color lineMid = _CoreColorPalette.gray300;
  static const Color lineDarkOutline = _CoreColorPalette.gray400;
  static const Color lineHighlight = _CoreColorPalette.blue200;
  static const Color lineBlue = _CoreColorPalette.blueLine;

  /// The 1 px edge of the band behind the part of a chain that is worked
  /// first (UX Design Doc rule 4.6), a colour the doc gives rather than a
  /// step of a palette scale.
  static const Color lineWorkedFirstBand =
      _CoreColorPalette.workedFirstBandEdge;
  static const Color outlineHover = _CoreColorPalette.orient900;
  static const Color outlineFocus = _CoreColorPalette.orient800;
  static const Color tabsHighlight = _CoreColorPalette.orient500;

  /// Orange border. Mirrors Figma `Boarder Color/Warning`.
  static const Color lineOrange = _CoreColorPalette.orange200;
}

// Status-related color tokens
class CoreStatusColors {
  static const Color error = _CoreColorPalette.red500;
  static const Color success = _CoreColorPalette.green500;
}

// Keyboard-related color tokens
class CoreKeyboardColors {
  static const Color numbers = _CoreColorPalette.gray200;
  static const Color calculate = _CoreColorPalette.blue50;
  static const Color units = _CoreColorPalette.blue200;
  static const Color functions = _CoreColorPalette.blue600;
  static const Color actions = _CoreColorPalette.blue700;
  static const Color main = _CoreColorPalette.blue800;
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

// Icon-related color tokens
class CoreIconColors {
  static const Color dark = _CoreColorPalette.orient800;
  static const Color grayDark = _CoreColorPalette.gray900;
  static const Color grayMid = _CoreColorPalette.gray500;
  static const Color grayLight = _CoreColorPalette.gray400;
  static const Color white = _CoreColorPalette.gray25;
  static const Color red = _CoreColorPalette.red600;
  static const Color green = _CoreColorPalette.green500;
  static const Color orange = _CoreColorPalette.orange500;
  static const Color blue = _CoreColorPalette.blue600;
  static const Color orient = _CoreColorPalette.orient600;
}

// Chip-related color tokens
class CoreChipColors {
  static const Color gray = _CoreColorPalette.gray100;
  static const Color primary = _CoreColorPalette.orient50;
  static const Color red = _CoreColorPalette.red50;
  static const Color orange = _CoreColorPalette.orange50;
  static const Color blue = _CoreColorPalette.blue50;
  static const Color green = _CoreColorPalette.green50;
}

// Button-related color tokens
class CoreButtonColors {
  static const Color inverse = _CoreColorPalette.gray25;
  static const Color surface = _CoreColorPalette.orient800;
  static const Color hover = _CoreColorPalette.orient700;
  static const Color disable = _CoreColorPalette.gray300;
  static const Color press = _CoreColorPalette.orient700;
}

// Alert-related color tokens
class CoreAlertColors {
  static const Color red = _CoreColorPalette.red100;
  static const Color redOutline = _CoreColorPalette.red200;
  static const Color orange = _CoreColorPalette.orange100;
  static const Color blue = _CoreColorPalette.blue100;
  static const Color green = _CoreColorPalette.green100;
}

class CoreShadowColors {
  static final Color shadowGrey3 =
      _CoreColorPalette.gray900.withAlpha((0.03 * 255).toInt());
  static final Color shadowGrey5 =
      _CoreColorPalette.gray900.withAlpha((0.05 * 255).toInt());
  static final Color shadowGrey6 =
      _CoreColorPalette.gray900.withAlpha((0.06 * 255).toInt());
  static final Color shadowGrey7 =
      _CoreColorPalette.gray900.withAlpha((0.07 * 255).toInt());
  static final Color shadowGrey8 =
      _CoreColorPalette.gray900.withAlpha((0.08 * 255).toInt());
  static final Color shadowGrey10 =
      _CoreColorPalette.gray900.withAlpha((0.10 * 255).toInt());
  static final Color shadowGrey18 =
      _CoreColorPalette.gray900.withAlpha((0.18 * 255).toInt());
  static final Color shadowGrey28 =
      _CoreColorPalette.gray900.withAlpha((0.28 * 255).toInt());
}

class CoreBrandColors {
  static const Color orient = _CoreColorPalette.orient900;
}

/// Primitive color tokens used as foundational values in the design system.
class CorePrimitiveColors {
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
  static const Color headline = _CoreColorPalette.gray25;
  static const Color dark = _CoreColorPalette.gray100;
  static const Color body = _CoreColorPalette.gray300;
  static const Color disable = _CoreColorPalette.gray500;
  static const Color grayMid = _CoreColorPalette.gray300;
  static const Color inverse = _CoreColorPalette.gray900;
  static const Color link = _CoreColorPalette.orient300;
  static const Color info = _CoreColorPalette.blue300;
  static const Color warning = _CoreColorPalette.orange300;

  /// Dark-mode text colour for orange fills. Reaches 4.5:1 on them. [warning]
  /// stays for older uses. Mirrors Figma `Text Color/Warning`.
  static const Color warningStrong = _CoreColorPalette.orange200;
  static const Color error = _CoreColorPalette.red300;
  static const Color success = _CoreColorPalette.green300;
}

/// Dark-mode background color tokens. Surfaces shift to deep gray and
/// saturated palette steps (e.g. blue900, green900) for tinted areas.
class CoreDarkBackgroundColors {
  static const Color pageBackground = _CoreColorPalette.gray900;
  static const Color backgroundGrayLight = _CoreColorPalette.gray800;
  static const Color backgroundGrayMid = _CoreColorPalette.gray700;
  static const Color backgroundBlueLight = _CoreColorPalette.blue900;
  static const Color backgroundBlueMid = _CoreColorPalette.blue800;

  /// The dark-mode fill of the band behind the part of a chain that is
  /// worked first (UX Design Doc rule 4.6), a colour the doc gives rather
  /// than a step of a palette scale.
  static const Color backgroundWorkedFirstBand =
      _CoreColorPalette.workedFirstBandFillDark;
  static const Color backgroundGreenLight = _CoreColorPalette.green900;
  static const Color backgroundGreenMid = _CoreColorPalette.green800;
  static const Color backgroundRedLight = _CoreColorPalette.red900;
  static const Color backgroundRedMid = _CoreColorPalette.red800;
  static const Color backgroundOrangeLight = _CoreColorPalette.orange900;
  static const Color backgroundOrangeMid = _CoreColorPalette.orange800;
  static const Color backgroundDarkGray = _CoreColorPalette.gray900;
  static const Color backgroundDarkOrient = _CoreColorPalette.orient700;
  static const Color backgroundOrientLight = _CoreColorPalette.orient900;
  static const Color backgroundOrientMid = _CoreColorPalette.orient800;
}

/// Dark-mode border and outline color tokens. Lines use mid-gray steps;
/// focus and highlight outlines use orient300/200 for sufficient contrast.
class CoreDarkBorderColors {
  static const Color lineLight = _CoreColorPalette.gray700;
  static const Color lineMid = _CoreColorPalette.gray600;
  static const Color lineDarkOutline = _CoreColorPalette.gray500;
  static const Color lineHighlight = _CoreColorPalette.blue400;
  static const Color lineBlue = _CoreColorPalette.blue800;

  /// The dark-mode edge of the band behind the part of a chain that is
  /// worked first (UX Design Doc rule 4.6), a colour the doc gives rather
  /// than a step of a palette scale.
  static const Color lineWorkedFirstBand =
      _CoreColorPalette.workedFirstBandEdgeDark;
  static const Color outlineHover = _CoreColorPalette.orient300;
  static const Color outlineFocus = _CoreColorPalette.orient200;
  static const Color tabsHighlight = _CoreColorPalette.orient300;

  /// Dark-mode orange border. Mirrors Figma `Boarder Color/Warning`.
  static const Color lineOrange = _CoreColorPalette.orange300;
}

/// Dark-mode status color tokens for error and success states.
class CoreDarkStatusColors {
  static const Color error = _CoreColorPalette.red400;
  static const Color success = _CoreColorPalette.green400;
}

/// Dark-mode keyboard key color tokens. Key surfaces use deep blue and gray
/// steps to remain legible on the dark scaffold.
class CoreDarkKeyboardColors {
  static const Color numbers = _CoreColorPalette.gray700;
  static const Color calculate = _CoreColorPalette.blue800;
  static const Color units = _CoreColorPalette.blue700;
  static const Color functions = _CoreColorPalette.gray800;
  static const Color actions = _CoreColorPalette.blue300;
  static const Color main = _CoreColorPalette.orient400;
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
  static const Color dark = _CoreColorPalette.orient300;
  static const Color grayDark = _CoreColorPalette.gray100;
  static const Color grayMid = _CoreColorPalette.gray400;
  static const Color grayLight = _CoreColorPalette.gray500;
  static const Color white = _CoreColorPalette.gray25;
  static const Color red = _CoreColorPalette.red300;
  static const Color green = _CoreColorPalette.green300;
  static const Color orange = _CoreColorPalette.orange300;
  static const Color blue = _CoreColorPalette.blue300;
  static const Color orient = _CoreColorPalette.orient300;
}

/// Dark-mode chip color tokens. Chip backgrounds use deep palette steps
/// (e.g. orient800, blue800) so chips remain distinct on dark surfaces.
class CoreDarkChipColors {
  static const Color gray = _CoreColorPalette.gray700;
  static const Color primary = _CoreColorPalette.orient800;
  static const Color red = _CoreColorPalette.red800;
  static const Color orange = _CoreColorPalette.orange800;
  static const Color blue = _CoreColorPalette.blue800;
  static const Color green = _CoreColorPalette.green800;
}

/// Dark-mode button color tokens. Primary surface uses orient400; disabled
/// state uses gray700 to stay visually muted on dark backgrounds.
class CoreDarkButtonColors {
  static const Color inverse = _CoreColorPalette.gray25;
  static const Color surface = _CoreColorPalette.orient400;
  static const Color hover = _CoreColorPalette.orient300;
  static const Color disable = _CoreColorPalette.gray700;
  static const Color press = _CoreColorPalette.orient200;
}

/// Dark-mode alert background color tokens. Deep palette steps (800) keep
/// alert surfaces tinted but not overpowering on dark scaffolds.
class CoreDarkAlertColors {
  static const Color red = _CoreColorPalette.red800;
  static const Color redOutline = _CoreColorPalette.red700;
  static const Color orange = _CoreColorPalette.orange800;
  static const Color blue = _CoreColorPalette.blue800;
  static const Color green = _CoreColorPalette.green800;
}
