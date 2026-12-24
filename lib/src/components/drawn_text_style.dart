import 'package:flutter/widgets.dart';

/// The style a [Text] draws with in this context, for a part that measures
/// text before it lays it out.
extension DrawnTextStyle on BuildContext {
  /// [style] as a [Text] here draws it: merged into the ambient
  /// [DefaultTextStyle], with the system's bold text and its letter and word
  /// spacing overrides, the way [Text] builds its own style. Text measured
  /// with this style, [MediaQuery.textScalerOf] and
  /// [Localizations.maybeLocaleOf] is as wide as the text that is drawn.
  TextStyle drawnTextStyle(TextStyle style) =>
      DefaultTextStyle.of(this).style.merge(style).copyWith(
            fontWeight: MediaQuery.boldTextOf(this) ? FontWeight.bold : null,
            letterSpacing: MediaQuery.maybeLetterSpacingOverrideOf(this),
            wordSpacing: MediaQuery.maybeWordSpacingOverrideOf(this),
          );
}
