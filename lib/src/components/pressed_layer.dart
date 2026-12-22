import 'package:flutter/material.dart';

import '../../ripplearc_coreui.dart';

const double _pressedOpacity = 0.08;

/// The layer a pressed part of the calculator shows over its fill: 8% of
/// `backgroundDarkGray`, and 8% of `textHeadline` in the dark theme, where
/// dark grey is as dark as the surfaces.
Color pressedLayer(BuildContext context) {
  final colors = AppColorsExtension.of(context);
  final layer = Theme.of(context).brightness == Brightness.dark
      ? colors.textHeadline
      : colors.backgroundDarkGray;
  return layer.withValues(alpha: _pressedOpacity);
}
