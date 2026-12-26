/// Core corner radius tokens for rounded surfaces.
///
/// A token is named by its dp value, so `radius8` is 8 dp. This differs from
/// `CoreSpacing`, which names a token by a multiplier of 4 dp (`space8` is
/// 32 dp). Do not swap a `CoreSpacing` radius for the `CoreRadius` token with
/// the same number.
class CoreRadius {
  CoreRadius._();

  /// 6 dp: the compact, neutral and info status badges.
  static const double radius6 = 6.0;

  /// 8 dp: the regular warning status badge.
  static const double radius8 = 8.0;

  /// 12 dp: the corners of the worked-first band behind the display area's
  /// chips.
  static const double radius12 = 12.0;
}
