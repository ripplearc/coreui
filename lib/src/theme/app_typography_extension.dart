import 'package:flutter/material.dart';

import 'color_tokens.dart';
import 'typography.dart';

/// Extension for the Typography system that provides all text styles
/// with different weights (Regular, Medium, SemiBold)
class AppTypographyExtension extends ThemeExtension<AppTypographyExtension> {
  // Headline Large
  /// 32/40 px, regular (400). Used for the date picker header.
  /// Built by [CoreTypography.headlineLargeRegular]; light color
  /// [CoreTextColors.headline], dark [CoreDarkTextColors.headline].
  final TextStyle headlineLargeRegular;

  /// 32/40 px, semi-bold (600). Used for large amounts, such as the display
  /// area value and the estimate summary card.
  /// Built by [CoreTypography.headlineLargeSemiBold]; light color
  /// [CoreTextColors.headline], dark [CoreDarkTextColors.headline].
  final TextStyle headlineLargeSemiBold;

  // Headline Medium
  /// 24/32 px, regular (400). No coreui component uses it yet.
  /// Built by [CoreTypography.headlineMediumRegular]; light color
  /// [CoreTextColors.headline], dark [CoreDarkTextColors.headline].
  final TextStyle headlineMediumRegular;

  /// 24/32 px, semi-bold (600). Used for the value of a large underline text
  /// field.
  /// Built by [CoreTypography.headlineMediumSemiBold]; light color
  /// [CoreTextColors.headline], dark [CoreDarkTextColors.headline].
  final TextStyle headlineMediumSemiBold;

  // Title Large
  /// 20/28 px, regular (400). No coreui component uses it yet.
  /// Built by [CoreTypography.titleLargeRegular]; light color
  /// [CoreTextColors.dark], dark [CoreDarkTextColors.dark].
  final TextStyle titleLargeRegular;

  /// 20/28 px, medium (500). Used for the digit keys of the keyboard and the
  /// number keypad.
  /// Built by [CoreTypography.titleLargeMedium]; light color
  /// [CoreTextColors.dark], dark [CoreDarkTextColors.dark].
  final TextStyle titleLargeMedium;

  /// 20/28 px, semi-bold (600). Used for the large app bar title, keyboard keys
  /// and the estimate summary card.
  /// Built by [CoreTypography.titleLargeSemiBold]; light color
  /// [CoreTextColors.dark], dark [CoreDarkTextColors.dark].
  final TextStyle titleLargeSemiBold;

  // Title Medium
  /// 18/26 px, regular (400). No coreui component uses it yet.
  /// Built by [CoreTypography.titleMediumRegular]; light color
  /// [CoreTextColors.dark], dark [CoreDarkTextColors.dark].
  final TextStyle titleMediumRegular;

  /// 18/26 px, medium (500). No coreui component uses it yet.
  /// Built by [CoreTypography.titleMediumMedium]; light color
  /// [CoreTextColors.dark], dark [CoreDarkTextColors.dark].
  final TextStyle titleMediumMedium;

  /// 18/26 px, semi-bold (600). Used for titles, such as the app bar, the
  /// multi-select sheet and the function key sheet.
  /// Built by [CoreTypography.titleMediumSemiBold]; light color
  /// [CoreTextColors.dark], dark [CoreDarkTextColors.dark].
  final TextStyle titleMediumSemiBold;

  // Body Large
  /// 16/24 px, regular (400). Used for text in a text field and in the sheet
  /// search box.
  /// Built by [CoreTypography.bodyLargeRegular]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodyLargeRegular;

  /// 16/24 px, medium (500). Used for labels, such as a social button, a check
  /// row, the selected calendar day and the weekday names.
  /// Built by [CoreTypography.bodyLargeMedium]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodyLargeMedium;

  /// 16/24 px, semi-bold (600). Used for a large or medium button label and
  /// toast text.
  /// Built by [CoreTypography.bodyLargeSemiBold]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodyLargeSemiBold;

  // Body Medium
  /// 14/20 px, regular (400). Used for most body text, such as tab labels, chip
  /// labels and details rows.
  /// Built by [CoreTypography.bodyMediumRegular]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodyMediumRegular;

  /// 14/20 px, medium (500). Used for toast text and chip labels.
  /// Built by [CoreTypography.bodyMediumMedium]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodyMediumMedium;

  /// 14/20 px, semi-bold (600). Used for tab labels, button labels and
  /// preferences sheet values.
  /// Built by [CoreTypography.bodyMediumSemiBold]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodyMediumSemiBold;

  // Body Small
  /// 12/16 px, regular (400). Used for helper and error lines under a field,
  /// and tooltips.
  /// Built by [CoreTypography.bodySmallRegular]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodySmallRegular;

  /// 12/16 px, medium (500). Used for bottom nav bar labels and small keyboard
  /// labels.
  /// Built by [CoreTypography.bodySmallMedium]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodySmallMedium;

  /// 12/16 px, semi-bold (600). Used for the status badge, the switch and the
  /// suggestion area toggle.
  /// Built by [CoreTypography.bodySmallSemiBold]; light color
  /// [CoreTextColors.body], dark [CoreDarkTextColors.body].
  final TextStyle bodySmallSemiBold;

  /// Creates the set from one style per field. Use [create] or [createDark]
  /// rather than filling every field by hand.
  const AppTypographyExtension({
    required this.headlineLargeRegular,
    required this.headlineLargeSemiBold,
    required this.headlineMediumRegular,
    required this.headlineMediumSemiBold,
    required this.titleLargeRegular,
    required this.titleLargeMedium,
    required this.titleLargeSemiBold,
    required this.titleMediumRegular,
    required this.titleMediumMedium,
    required this.titleMediumSemiBold,
    required this.bodyLargeRegular,
    required this.bodyLargeMedium,
    required this.bodyLargeSemiBold,
    required this.bodyMediumRegular,
    required this.bodyMediumMedium,
    required this.bodyMediumSemiBold,
    required this.bodySmallRegular,
    required this.bodySmallMedium,
    required this.bodySmallSemiBold,
  });

  /// Static method to get the extension from the current theme
  static AppTypographyExtension of(BuildContext context) {
    final AppTypographyExtension? extension = Theme.of(
      context,
    ).extension<AppTypographyExtension>();
    if (extension == null) {
      throw FlutterError(
        'AppTypographyExtension not found in Theme. Did you wrap your widget tree '
        'with a Theme that includes this extension?',
      );
    }
    return extension;
  }

  @override
  AppTypographyExtension copyWith({
    TextStyle? headlineLargeRegular,
    TextStyle? headlineLargeSemiBold,
    TextStyle? headlineMediumRegular,
    TextStyle? headlineMediumSemiBold,
    TextStyle? titleLargeRegular,
    TextStyle? titleLargeMedium,
    TextStyle? titleLargeSemiBold,
    TextStyle? titleMediumRegular,
    TextStyle? titleMediumMedium,
    TextStyle? titleMediumSemiBold,
    TextStyle? bodyLargeRegular,
    TextStyle? bodyLargeMedium,
    TextStyle? bodyLargeSemiBold,
    TextStyle? bodyMediumRegular,
    TextStyle? bodyMediumMedium,
    TextStyle? bodyMediumSemiBold,
    TextStyle? bodySmallRegular,
    TextStyle? bodySmallMedium,
    TextStyle? bodySmallSemiBold,
  }) {
    return AppTypographyExtension(
      headlineLargeRegular: headlineLargeRegular ?? this.headlineLargeRegular,
      headlineLargeSemiBold:
          headlineLargeSemiBold ?? this.headlineLargeSemiBold,
      headlineMediumRegular:
          headlineMediumRegular ?? this.headlineMediumRegular,
      headlineMediumSemiBold:
          headlineMediumSemiBold ?? this.headlineMediumSemiBold,
      titleLargeRegular: titleLargeRegular ?? this.titleLargeRegular,
      titleLargeMedium: titleLargeMedium ?? this.titleLargeMedium,
      titleLargeSemiBold: titleLargeSemiBold ?? this.titleLargeSemiBold,
      titleMediumRegular: titleMediumRegular ?? this.titleMediumRegular,
      titleMediumMedium: titleMediumMedium ?? this.titleMediumMedium,
      titleMediumSemiBold: titleMediumSemiBold ?? this.titleMediumSemiBold,
      bodyLargeRegular: bodyLargeRegular ?? this.bodyLargeRegular,
      bodyLargeMedium: bodyLargeMedium ?? this.bodyLargeMedium,
      bodyLargeSemiBold: bodyLargeSemiBold ?? this.bodyLargeSemiBold,
      bodyMediumRegular: bodyMediumRegular ?? this.bodyMediumRegular,
      bodyMediumMedium: bodyMediumMedium ?? this.bodyMediumMedium,
      bodyMediumSemiBold: bodyMediumSemiBold ?? this.bodyMediumSemiBold,
      bodySmallRegular: bodySmallRegular ?? this.bodySmallRegular,
      bodySmallMedium: bodySmallMedium ?? this.bodySmallMedium,
      bodySmallSemiBold: bodySmallSemiBold ?? this.bodySmallSemiBold,
    );
  }

  @override
  ThemeExtension<AppTypographyExtension> lerp(
    ThemeExtension<AppTypographyExtension>? other,
    double t,
  ) {
    if (other is! AppTypographyExtension) {
      return this;
    }

    return AppTypographyExtension(
      headlineLargeRegular:
          TextStyle.lerp(headlineLargeRegular, other.headlineLargeRegular, t) ??
              headlineLargeRegular,
      headlineLargeSemiBold: TextStyle.lerp(
            headlineLargeSemiBold,
            other.headlineLargeSemiBold,
            t,
          ) ??
          headlineLargeSemiBold,
      headlineMediumRegular: TextStyle.lerp(
            headlineMediumRegular,
            other.headlineMediumRegular,
            t,
          ) ??
          headlineMediumRegular,
      headlineMediumSemiBold: TextStyle.lerp(
            headlineMediumSemiBold,
            other.headlineMediumSemiBold,
            t,
          ) ??
          headlineMediumSemiBold,
      titleLargeRegular:
          TextStyle.lerp(titleLargeRegular, other.titleLargeRegular, t) ??
              titleLargeRegular,
      titleLargeMedium:
          TextStyle.lerp(titleLargeMedium, other.titleLargeMedium, t) ??
              titleLargeMedium,
      titleLargeSemiBold:
          TextStyle.lerp(titleLargeSemiBold, other.titleLargeSemiBold, t) ??
              titleLargeSemiBold,
      titleMediumRegular:
          TextStyle.lerp(titleMediumRegular, other.titleMediumRegular, t) ??
              titleMediumRegular,
      titleMediumMedium:
          TextStyle.lerp(titleMediumMedium, other.titleMediumMedium, t) ??
              titleMediumMedium,
      titleMediumSemiBold:
          TextStyle.lerp(titleMediumSemiBold, other.titleMediumSemiBold, t) ??
              titleMediumSemiBold,
      bodyLargeRegular:
          TextStyle.lerp(bodyLargeRegular, other.bodyLargeRegular, t) ??
              bodyLargeRegular,
      bodyLargeMedium:
          TextStyle.lerp(bodyLargeMedium, other.bodyLargeMedium, t) ??
              bodyLargeMedium,
      bodyLargeSemiBold:
          TextStyle.lerp(bodyLargeSemiBold, other.bodyLargeSemiBold, t) ??
              bodyLargeSemiBold,
      bodyMediumRegular:
          TextStyle.lerp(bodyMediumRegular, other.bodyMediumRegular, t) ??
              bodyMediumRegular,
      bodyMediumMedium:
          TextStyle.lerp(bodyMediumMedium, other.bodyMediumMedium, t) ??
              bodyMediumMedium,
      bodyMediumSemiBold:
          TextStyle.lerp(bodyMediumSemiBold, other.bodyMediumSemiBold, t) ??
              bodyMediumSemiBold,
      bodySmallRegular:
          TextStyle.lerp(bodySmallRegular, other.bodySmallRegular, t) ??
              bodySmallRegular,
      bodySmallMedium:
          TextStyle.lerp(bodySmallMedium, other.bodySmallMedium, t) ??
              bodySmallMedium,
      bodySmallSemiBold:
          TextStyle.lerp(bodySmallSemiBold, other.bodySmallSemiBold, t) ??
              bodySmallSemiBold,
    );
  }

  /// Creates the light-mode typography extension with all 19 text styles
  /// using default [CoreTextColors] values.
  static AppTypographyExtension create() {
    return AppTypographyExtension(
      // Headline Large - 32/40
      headlineLargeRegular: CoreTypography.headlineLargeRegular(),
      headlineLargeSemiBold: CoreTypography.headlineLargeSemiBold(),

      // Headline Medium - 24/32
      headlineMediumRegular: CoreTypography.headlineMediumRegular(),
      headlineMediumSemiBold: CoreTypography.headlineMediumSemiBold(),

      // Title Large - 20/28
      titleLargeRegular: CoreTypography.titleLargeRegular(),
      titleLargeMedium: CoreTypography.titleLargeMedium(),
      titleLargeSemiBold: CoreTypography.titleLargeSemiBold(),

      // Title Medium - 18/26
      titleMediumRegular: CoreTypography.titleMediumRegular(),
      titleMediumMedium: CoreTypography.titleMediumMedium(),
      titleMediumSemiBold: CoreTypography.titleMediumSemiBold(),

      // Body Large - 16/24
      bodyLargeRegular: CoreTypography.bodyLargeRegular(),
      bodyLargeMedium: CoreTypography.bodyLargeMedium(),
      bodyLargeSemiBold: CoreTypography.bodyLargeSemiBold(),

      // Body Medium - 14/20
      bodyMediumRegular: CoreTypography.bodyMediumRegular(),
      bodyMediumMedium: CoreTypography.bodyMediumMedium(),
      bodyMediumSemiBold: CoreTypography.bodyMediumSemiBold(),

      // Body Small - 12/16
      bodySmallRegular: CoreTypography.bodySmallRegular(),
      bodySmallMedium: CoreTypography.bodySmallMedium(),
      bodySmallSemiBold: CoreTypography.bodySmallSemiBold(),
    );
  }

  /// Creates the dark-mode typography extension with all 19 text styles
  /// substituted with [CoreDarkTextColors] values (gray25 headlines,
  /// gray100 titles, gray300 body). Use via [CoreTheme.dark].
  static AppTypographyExtension createDark() {
    return AppTypographyExtension(
      // Headline Large - 32/40
      headlineLargeRegular: CoreTypography.headlineLargeRegular(color: CoreDarkTextColors.headline),
      headlineLargeSemiBold: CoreTypography.headlineLargeSemiBold(color: CoreDarkTextColors.headline),

      // Headline Medium - 24/32
      headlineMediumRegular: CoreTypography.headlineMediumRegular(color: CoreDarkTextColors.headline),
      headlineMediumSemiBold: CoreTypography.headlineMediumSemiBold(color: CoreDarkTextColors.headline),

      // Title Large - 20/28
      titleLargeRegular: CoreTypography.titleLargeRegular(color: CoreDarkTextColors.dark),
      titleLargeMedium: CoreTypography.titleLargeMedium(color: CoreDarkTextColors.dark),
      titleLargeSemiBold: CoreTypography.titleLargeSemiBold(color: CoreDarkTextColors.dark),

      // Title Medium - 18/26
      titleMediumRegular: CoreTypography.titleMediumRegular(color: CoreDarkTextColors.dark),
      titleMediumMedium: CoreTypography.titleMediumMedium(color: CoreDarkTextColors.dark),
      titleMediumSemiBold: CoreTypography.titleMediumSemiBold(color: CoreDarkTextColors.dark),

      // Body Large - 16/24
      bodyLargeRegular: CoreTypography.bodyLargeRegular(color: CoreDarkTextColors.body),
      bodyLargeMedium: CoreTypography.bodyLargeMedium(color: CoreDarkTextColors.body),
      bodyLargeSemiBold: CoreTypography.bodyLargeSemiBold(color: CoreDarkTextColors.body),

      // Body Medium - 14/20
      bodyMediumRegular: CoreTypography.bodyMediumRegular(color: CoreDarkTextColors.body),
      bodyMediumMedium: CoreTypography.bodyMediumMedium(color: CoreDarkTextColors.body),
      bodyMediumSemiBold: CoreTypography.bodyMediumSemiBold(color: CoreDarkTextColors.body),

      // Body Small - 12/16
      bodySmallRegular: CoreTypography.bodySmallRegular(color: CoreDarkTextColors.body),
      bodySmallMedium: CoreTypography.bodySmallMedium(color: CoreDarkTextColors.body),
      bodySmallSemiBold: CoreTypography.bodySmallSemiBold(color: CoreDarkTextColors.body),
    );
  }
}

/// Extension on [ThemeData] to easily access the [AppTypographyExtension].
extension TypographyTheme on ThemeData {
  /// Gets the core typography styles.
  AppTypographyExtension get coreTypography =>
      extension<AppTypographyExtension>() ?? AppTypographyExtension.create();
}
