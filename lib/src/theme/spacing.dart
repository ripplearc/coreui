/// Core Spacing class that defines spacing values for the application
///
/// The spacing system is based on a 4px grid (0.25rem with 16px base)
/// Each value is named by its multiplier of the base unit
/// @see https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/Construculator-Visual-Design?node-id=7-2716&t=zZdz9haSNp4XklEm-4
class CoreSpacing {
  CoreSpacing._();

  // Base unit (0.25rem = 4px with 16px base)
  /// 4 px: the smallest step, such as the padding inside the AI toggle.
  static const double space1 = 4.0; // 0.25rem = 4px

  /// 8 px: a small gap, such as in a check row item and between the icon and
  /// the label of a [CoreButton].
  static const double space2 = 8.0; // 0.5rem = 8px

  /// 12 px: the vertical padding of a check row item and of the multi-select
  /// sheet title.
  static const double space3 = 12.0; // 0.75rem = 12px

  /// 16 px: standard side padding, such as the multi-select sheet title.
  static const double space4 = 16.0; // 1rem = 16px

  /// 20 px: the side padding of a check row and the radius of its avatar.
  static const double space5 = 20.0; // 1.25rem = 20px

  /// 24 px: a large size, such as the padding in the multi-select sheet and the
  /// corner radius of the AI toggle.
  static const double space6 = 24.0; // 1.5rem = 24px

  /// 28 px: the corner radius of the display area.
  static const double space7 = 28.0; // 1.75rem = 28px

  /// 32 px: a large size, such as the top corner radius of the value editor
  /// sheet and the bottom padding of the function key sheet.
  static const double space8 = 32.0; // 2rem = 32px

  /// 36 px: the height of a small [CoreButton] and the box of the outlined icon
  /// button.
  static const double space9 = 36.0; // 2.25rem = 36px

  /// 40 px: the height of a medium [CoreButton] and the size of the AI toggle's
  /// parts.
  static const double space10 = 40.0; // 2.5rem = 40px

  /// 48 px: the minimum tap target and the height of a large [CoreButton].
  static const double space12 = 48.0; // 3rem = 48px

  /// 56 px: the default app bar height and the keyboard's key height.
  static const double space14 = 56.0; // 3.5rem = 56px

  /// 64 px: the default size of a keyboard key and the minimum height of the
  /// suggestion area.
  static const double space16 = 64.0; // 4rem = 64px

  /// 80 px: the largest size a keyboard key can grow to.
  static const double space20 = 80.0; // 5rem = 80px

  /// 96 px. No coreui component uses it yet.
  static const double space24 = 96.0; // 6rem = 96px

  /// 128 px. No coreui component uses it yet.
  static const double space32 = 128.0; // 8rem = 128px

  /// 160 px. No coreui component uses it yet.
  static const double space40 = 160.0; // 10rem = 160px

  /// 192 px. No coreui component uses it yet.
  static const double space48 = 192.0; // 12rem = 192px

  /// 224 px. No coreui component uses it yet.
  static const double space56 = 224.0; // 14rem = 224px

  /// 228 px: the minimum height of the display area.
  static const double space57 = 228.0; // 14.25rem = 228px

  /// 256 px. No coreui component uses it yet.
  static const double space64 = 256.0; // 16rem = 256px
}
