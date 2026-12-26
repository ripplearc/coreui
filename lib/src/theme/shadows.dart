import 'package:flutter/material.dart';

import 'color_tokens.dart';

/// Core Shadows class that defines shadow styles for the application
/// https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/Construculator-Visual-Design?node-id=4-84&t=zZdz9haSNp4XklEm-4
class CoreShadows {
  /// Extra small (xs) shadow: 1 px down, 2 px blur. Used by the pill search
  /// box.
  static List<BoxShadow> extraSmall = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey5,
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  /// Small (sm) shadow: two soft layers 1 px down. Used by cards and chips,
  /// such as the size card and the select button.
  static List<BoxShadow> small = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey5,
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: CoreShadowColors.shadowGrey6,
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
  ];

  /// Medium (md) shadow: two layers 2 and 4 px down. Used by the app bar, the
  /// toast and the select button.
  static List<BoxShadow> medium = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey6,
      blurRadius: 4,
      spreadRadius: -2,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: CoreShadowColors.shadowGrey10,
      blurRadius: 8,
      spreadRadius: -2,
      offset: const Offset(0, 4),
    ),
  ];

  /// Large (lg) shadow: two layers 4 and 12 px down. No coreui component uses
  /// it yet.
  static List<BoxShadow> large = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey3,
      blurRadius: 6,
      spreadRadius: -2,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: CoreShadowColors.shadowGrey8,
      blurRadius: 16,
      spreadRadius: -4,
      offset: const Offset(0, 12),
    ),
  ];

  /// Extra large (xl) shadow: two layers 8 and 20 px down. No coreui component
  /// uses it yet.
  static List<BoxShadow> extraLarge = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey3,
      blurRadius: 8,
      spreadRadius: -4,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: CoreShadowColors.shadowGrey8,
      blurRadius: 24,
      spreadRadius: -4,
      offset: const Offset(0, 20),
    ),
  ];

  /// Double extra large (2xl) shadow: one layer 24 px down with a 48 px blur.
  /// No coreui component uses it yet.
  static List<BoxShadow> doubleExtraLarge = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey18,
      blurRadius: 48,
      spreadRadius: -12,
      offset: const Offset(0, 24),
    ),
  ];

  /// Floating shadow: one layer 8 px down with a 24 px blur. It lifts a dark
  /// surface off the page, such as [Toast.acknowledgement].
  static List<BoxShadow> floating = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey28,
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  /// Sticky shadow: two layers 2 and 4 px up, for a bar pinned to the bottom
  /// of the screen, such as the calculator keyboard.
  static List<BoxShadow> sticky = [
    BoxShadow(
      color: CoreShadowColors.shadowGrey6,
      blurRadius: 4,
      offset: const Offset(0, -2),
    ),
    BoxShadow(
      color: CoreShadowColors.shadowGrey7,
      blurRadius: 8,
      offset: const Offset(0, -4),
    ),
  ];
}
