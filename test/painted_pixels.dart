import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The WCAG contrast ratio between [a] and [b], from 1 to 21.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// A colour channel from 0 to 1 as the 0 to 255 byte a painted pixel holds.
int channel(double value) => (value * 255).round();

/// [color] as a fully opaque painted pixel: red, green, blue and alpha bytes.
(int, int, int, int) opaque(Color color) =>
    (channel(color.r), channel(color.g), channel(color.b), 255);

/// The painted colour at ([x], [y]) in logical pixels of the
/// [RepaintBoundary] keyed [boundaryKey].
Future<(int, int, int, int)> pixelAt(
  WidgetTester tester,
  Key boundaryKey, {
  required int x,
  required int y,
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  final (bytes, width) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    final width = image.width;
    image.dispose();
    return (data!, width);
  }))!;
  final offset = (y * width + x) * 4;
  return (
    bytes.getUint8(offset),
    bytes.getUint8(offset + 1),
    bytes.getUint8(offset + 2),
    bytes.getUint8(offset + 3),
  );
}

/// Every pixel that is not fully see-through in the [RepaintBoundary] keyed
/// [boundaryKey], as red, green, blue and alpha bytes.
Future<List<(int, int, int, int)>> paintedPixels(
  WidgetTester tester,
  Key boundaryKey,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  final ByteData bytes = (await tester.runAsync<ByteData>(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!;
  }))!;
  return [
    for (var i = 0; i < bytes.lengthInBytes; i += 4)
      if (bytes.getUint8(i + 3) > 0)
        (
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
          bytes.getUint8(i + 3),
        ),
  ];
}
