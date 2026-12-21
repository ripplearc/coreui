import 'package:flutter/material.dart';

/// Represents either a Material icon or an SVG icon path
class CoreIconData {
  /// The Material icon to draw, or null for an SVG icon.
  final IconData? materialIcon;

  /// The asset path of the SVG to draw, or null for a Material icon.
  final String? svgPath;

  /// An icon drawn from a Material [IconData].
  const CoreIconData.material(this.materialIcon) : svgPath = null;

  /// An icon drawn from an SVG asset at [svgPath].
  const CoreIconData.svg(this.svgPath) : materialIcon = null;

  /// Whether this icon is an SVG, so [CoreIconWidget] draws it from [svgPath].
  bool get isSvg => svgPath != null;
}
