import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../themed_lottie_fills.dart';

/// A reusable loading indicator widget that displays a Lottie animation.
///
/// This widget wraps a Lottie animation file and provides consistent sizing
/// and centering across the application.
///
/// The dots take their colour from the theme, [AppColorsExtension.iconDark],
/// so they are visible in both themes: at least 3:1 on `pageBackground`
/// (WCAG 1.4.11), where the colour fixed inside the animation file read
/// 2.36:1 in the dark theme. In the light theme `iconDark` is that same
/// colour, so the light indicator does not change. [color] overrides the
/// token.
///
/// Example:
/// ```dart
/// CoreLoadingIndicator()
/// CoreLoadingIndicator(size: 100)
/// ```
class CoreLoadingIndicator extends StatelessWidget {
  /// Creates a [CoreLoadingIndicator].
  ///
  /// The [size] parameter controls both width and height of the animation.
  /// The [fit] parameter determines how the animation should be inscribed into the space.
  const CoreLoadingIndicator({
    super.key,
    this.size = 80.0,
    this.fit = BoxFit.contain,
    this.color,
  });

  /// The width and height of the loading indicator.
  ///
  /// Defaults to 80.0, which matches the native size of the loading animation.
  final double size;

  /// How the animation should be inscribed into the allocated space.
  ///
  /// Defaults to [BoxFit.contain].
  final BoxFit fit;

  /// The colour of the dots. Defaults to `null`, which draws them in the
  /// theme's [AppColorsExtension.iconDark]: the animation file's own colour
  /// in the light theme, and a colour that meets 3:1 on `pageBackground` in
  /// the dark theme. A colour that is partly see-through draws the dots that
  /// much see-through.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Lottie.asset(
            'assets/animations/loading.json',
            package: 'ripplearc_coreui',
            fit: fit,
            delegates: ThemedLottieFills.delegates(
              ThemedLottieFills.resolveColor(context, color),
            ),
          ),
        ),
      ),
    );
  }
}
