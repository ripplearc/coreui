import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// A picture of a [RepaintBoundary] at the view's pixel ratio, so a press
/// can be compared with the same part at rest pixel by pixel.
class BoundaryShot {
  BoundaryShot._(this.origin, this.pixelRatio, this.width, this.bytes);

  /// Takes the picture of the [RepaintBoundary] that [boundary] finds.
  static Future<BoundaryShot> take(WidgetTester tester, Finder boundary) async {
    final render = tester.renderObject<RenderRepaintBoundary>(boundary);
    final pixelRatio = tester.view.devicePixelRatio;
    final shot = await tester.runAsync(() async {
      final image = await render.toImage(pixelRatio: pixelRatio);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final width = image.width;
      image.dispose();
      return (width, data!.buffer.asUint8List());
    });
    return BoundaryShot._(
      tester.getTopLeft(boundary),
      pixelRatio,
      shot!.$1,
      shot.$2,
    );
  }

  /// The global top left of the picture, in logical pixels.
  final Offset origin;

  /// Device pixels per logical pixel in the picture.
  final double pixelRatio;

  /// The picture's width in device pixels.
  final int width;

  /// Red, green, blue and alpha bytes, row by row.
  final Uint8List bytes;

  /// The global centre, in logical pixels, of every device pixel whose
  /// colour differs from [other], a picture of the same boundary.
  List<Offset> changedFrom(BoundaryShot other) {
    assert(other.bytes.length == bytes.length && other.width == width);
    return [
      for (var i = 0; i < bytes.length; i += 4)
        if (bytes[i] != other.bytes[i] ||
            bytes[i + 1] != other.bytes[i + 1] ||
            bytes[i + 2] != other.bytes[i + 2] ||
            bytes[i + 3] != other.bytes[i + 3])
          origin +
              Offset(
                ((i ~/ 4) % width + 0.5) / pixelRatio,
                ((i ~/ 4) ~/ width + 0.5) / pixelRatio,
              ),
    ];
  }

  /// The colour at the global logical [point], as 32-bit ARGB.
  int argbAt(Offset point) {
    final local = (point - origin) * pixelRatio;
    final i = (local.dy.floor() * width + local.dx.floor()) * 4;
    return bytes[i + 3] << 24 |
        bytes[i] << 16 |
        bytes[i + 1] << 8 |
        bytes[i + 2];
  }
}
