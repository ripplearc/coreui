/// Core stroke-width tokens for the lines the components draw.
///
/// A token is named by what the line is, not by its dp value, so a change to
/// the hairline is made once here and every rule, border and underline that
/// uses it follows.
class CoreStrokes {
  CoreStrokes._();

  /// The 1 px width of every rule, border and underline the components
  /// draw. Not Flutter's `0` device-pixel hairline, so a high-DPR screen
  /// paints it several device pixels wide.
  static const double hairline = 1.0;
}
