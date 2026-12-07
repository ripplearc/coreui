import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// The theme colour CoreUI's Lottie animations paint their fills in, in
/// place of the colour fixed inside the animation file, and the delegates
/// that paint it.
///
/// An animation opts in by naming each fill `Fill`; [delegates] recolours
/// every fill of that name. [CoreWritingDots] and [CoreLoadingIndicator] use
/// it, so both read at least 3:1 on their backgrounds in the dark theme.
abstract final class ThemedLottieFills {
  /// The key path of every fill named `Fill`, at any depth of the animation.
  static const List<String> keyPath = ['**', 'Fill'];

  /// The colour the fills are drawn in: [color], else the theme's
  /// [AppColorsExtension.iconDark]. Under a theme without
  /// [AppColorsExtension] that is the `iconDark` of the CoreUI colours that
  /// match the theme's brightness, so the fills are visible on a plain dark
  /// theme too.
  static Color resolveColor(BuildContext context, Color? color) {
    if (color != null) return color;
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorsExtension>() ??
        (theme.brightness == Brightness.dark
            ? AppColorsExtension.createDark()
            : AppColorsExtension.create());
    return colors.iconDark;
  }

  /// Delegates that paint every fill named `Fill` in [color]. Lottie drops a
  /// fill colour's alpha, so the alpha goes in as the fills' opacity, and a
  /// colour that is partly see-through draws the fills that much
  /// see-through.
  static LottieDelegates delegates(Color color) => LottieDelegates(
        values: [
          ValueDelegate.color(keyPath, value: color),
          ValueDelegate.opacity(keyPath, value: (color.a * 100).round()),
        ],
      );
}
