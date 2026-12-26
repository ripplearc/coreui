import 'package:flutter/material.dart';

import 'color_tokens.dart';

/// Core Typography class that defines text styles for the application
class CoreTypography {

  // Font Weights
  /// Regular weight (400), for most body text.
  static const FontWeight regular = FontWeight.w400;

  /// Medium weight (500), for labels that need a little weight.
  static const FontWeight medium = FontWeight.w500;

  /// Semi-bold weight (600), for titles, amounts and buttons.
  static const FontWeight semiBold = FontWeight.w600;

  // Helper method to create text styles
  static TextStyle _createStyle({
    required double fontSize,
    required double height,
    required FontWeight weight,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      height: height / fontSize,
      fontWeight: weight,
      color: color,
    );
  }

  // Headline Large (32/40)
  /// 32 px text on a 40 px line, regular (400). Used for the date picker
  /// header. The color is [CoreTextColors.headline] unless [color] is given.
  static TextStyle headlineLargeRegular({Color? color}) => _createStyle(
        fontSize: 32,
        height: 40,
        weight: regular,
        color: color ?? CoreTextColors.headline,
      );

  /// 32 px text on a 40 px line, semi-bold (600). Used for large amounts, such
  /// as the display area value and the estimate summary card. The color is
  /// [CoreTextColors.headline] unless [color] is given.
  static TextStyle headlineLargeSemiBold({Color? color}) => _createStyle(
        fontSize: 32,
        height: 40,
        weight: semiBold,
        color: color ?? CoreTextColors.headline,
      );

  // Headline Medium (24/32)
  /// 24 px text on a 32 px line, regular (400). No coreui component uses it
  /// yet. The color is [CoreTextColors.headline] unless [color] is given.
  static TextStyle headlineMediumRegular({Color? color}) => _createStyle(
        fontSize: 24,
        height: 32,
        weight: regular,
        color: color ?? CoreTextColors.headline,
      );

  /// 24 px text on a 32 px line, semi-bold (600). Used for the value of a large
  /// underline text field. The color is [CoreTextColors.headline] unless
  /// [color] is given.
  static TextStyle headlineMediumSemiBold({Color? color}) => _createStyle(
        fontSize: 24,
        height: 32,
        weight: semiBold,
        color: color ?? CoreTextColors.headline,
      );

  // Title Large (20/28)
  /// 20 px text on a 28 px line, regular (400). No coreui component uses it
  /// yet. The color is [CoreTextColors.dark] unless [color] is given.
  static TextStyle titleLargeRegular({Color? color}) => _createStyle(
        fontSize: 20,
        height: 28,
        weight: regular,
        color: color ?? CoreTextColors.dark,
      );

  /// 20 px text on a 28 px line, medium (500). Used for the digit keys of the
  /// keyboard and the number keypad. The color is [CoreTextColors.dark] unless
  /// [color] is given.
  static TextStyle titleLargeMedium({Color? color}) => _createStyle(
        fontSize: 20,
        height: 28,
        weight: medium,
        color: color ?? CoreTextColors.dark,
      );

  /// 20 px text on a 28 px line, semi-bold (600). Used for the large app bar
  /// title, keyboard keys and the estimate summary card. The color is
  /// [CoreTextColors.dark] unless [color] is given.
  static TextStyle titleLargeSemiBold({Color? color}) => _createStyle(
        fontSize: 20,
        height: 28,
        weight: semiBold,
        color: color ?? CoreTextColors.dark,
      );

  // Title Medium (18/26)
  /// 18 px text on a 26 px line, regular (400). No coreui component uses it
  /// yet. The color is [CoreTextColors.dark] unless [color] is given.
  static TextStyle titleMediumRegular({Color? color}) => _createStyle(
        fontSize: 18,
        height: 26,
        weight: regular,
        color: color ?? CoreTextColors.dark,
      );

  /// 18 px text on a 26 px line, medium (500). No coreui component uses it yet.
  /// The color is [CoreTextColors.dark] unless [color] is given.
  static TextStyle titleMediumMedium({Color? color}) => _createStyle(
        fontSize: 18,
        height: 26,
        weight: medium,
        color: color ?? CoreTextColors.dark,
      );

  /// 18 px text on a 26 px line, semi-bold (600). Used for titles, such as the
  /// app bar, the multi-select sheet and the function key sheet. The color is
  /// [CoreTextColors.dark] unless [color] is given.
  static TextStyle titleMediumSemiBold({Color? color}) => _createStyle(
        fontSize: 18,
        height: 26,
        weight: semiBold,
        color: color ?? CoreTextColors.dark,
      );

  // Body Large (16/24)
  /// 16 px text on a 24 px line, regular (400). Used for text in a text field
  /// and in the sheet search box. The color is [CoreTextColors.body] unless
  /// [color] is given.
  static TextStyle bodyLargeRegular({Color? color}) => _createStyle(
        fontSize: 16,
        height: 24,
        weight: regular,
        color: color ?? CoreTextColors.body,
      );

  /// 16 px text on a 24 px line, medium (500). Used for labels, such as a
  /// social button, a check row, the selected calendar day and the weekday
  /// names. The color is [CoreTextColors.body] unless [color] is given.
  static TextStyle bodyLargeMedium({Color? color}) => _createStyle(
        fontSize: 16,
        height: 24,
        weight: medium,
        color: color ?? CoreTextColors.body,
      );

  /// 16 px text on a 24 px line, semi-bold (600). Used for a large or medium
  /// button label and toast text. The color is [CoreTextColors.body] unless
  /// [color] is given.
  static TextStyle bodyLargeSemiBold({Color? color}) => _createStyle(
        fontSize: 16,
        height: 24,
        weight: semiBold,
        color: color ?? CoreTextColors.body,
      );

  // Body Medium (14/20)
  /// 14 px text on a 20 px line, regular (400). Used for most body text, such
  /// as tab labels, chip labels and details rows. The color is
  /// [CoreTextColors.body] unless [color] is given.
  static TextStyle bodyMediumRegular({Color? color}) => _createStyle(
        fontSize: 14,
        height: 20,
        weight: regular,
        color: color ?? CoreTextColors.body,
      );

  /// 14 px text on a 20 px line, medium (500). Used for toast text and chip
  /// labels. The color is [CoreTextColors.body] unless [color] is given.
  static TextStyle bodyMediumMedium({Color? color}) => _createStyle(
        fontSize: 14,
        height: 20,
        weight: medium,
        color: color ?? CoreTextColors.body,
      );

  /// 14 px text on a 20 px line, semi-bold (600). Used for tab labels, button
  /// labels and preferences sheet values. The color is [CoreTextColors.body]
  /// unless [color] is given.
  static TextStyle bodyMediumSemiBold({Color? color}) => _createStyle(
        fontSize: 14,
        height: 20,
        weight: semiBold,
        color: color ?? CoreTextColors.body,
      );

  // Body Small (12/16)
  /// 12 px text on a 16 px line, regular (400). Used for helper and error lines
  /// under a field, and tooltips. The color is [CoreTextColors.body] unless
  /// [color] is given.
  static TextStyle bodySmallRegular({Color? color}) => _createStyle(
        fontSize: 12,
        height: 16,
        weight: regular,
        color: color ?? CoreTextColors.body,
      );

  /// 12 px text on a 16 px line, medium (500). Used for bottom nav bar labels
  /// and small keyboard labels. The color is [CoreTextColors.body] unless
  /// [color] is given.
  static TextStyle bodySmallMedium({Color? color}) => _createStyle(
        fontSize: 12,
        height: 16,
        weight: medium,
        color: color ?? CoreTextColors.body,
      );

  /// 12 px text on a 16 px line, semi-bold (600). Used for the status badge,
  /// the switch and the suggestion area toggle. The color is
  /// [CoreTextColors.body] unless [color] is given.
  static TextStyle bodySmallSemiBold({Color? color}) => _createStyle(
        fontSize: 12,
        height: 16,
        weight: semiBold,
        color: color ?? CoreTextColors.body,
      );
}
