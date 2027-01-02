import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Draws [child], a [Text], without ever splitting a word of it.
///
/// The text wraps between words as usual. When its longest word is wider than
/// the space, the text is laid out as wide as that word and scaled down to fit,
/// so an amount such as "$1,654,321.00" is never broken (CUJ 7: "A number never
/// breaks inside itself.").
///
/// The text is never scaled below [minScale]. A line still too wide then starts
/// at the leading edge and its end fades.
class WordFit extends SingleChildRenderObjectWidget {
  /// The smallest scale the text is drawn at. Zero scales as far as it takes,
  /// so nothing is cut.
  final double minScale;

  /// Creates a word fit around [child].
  const WordFit({super.key, this.minScale = 0, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordFit(minScale, Directionality.maybeOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderWordFit)
      ..minScale = minScale
      ..textDirection = Directionality.maybeOf(context);
  }
}

class _RenderWordFit extends RenderProxyBox {
  _RenderWordFit(this._minScale, this._textDirection);

  static const double _fadeWidth = 16;

  double _minScale;
  set minScale(double value) {
    if (value == _minScale) return;
    _minScale = value;
    markNeedsLayout();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  BoxConstraints _childConstraints(
    RenderBox child,
    BoxConstraints constraints,
  ) =>
      BoxConstraints(
        maxWidth: math.max(
          constraints.maxWidth,
          child.getMinIntrinsicWidth(double.infinity),
        ),
      );

  Size _fittedSize(BoxConstraints constraints, ChildLayouter layoutChild) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = layoutChild(child, _childConstraints(child, constraints));
    final fitted =
        constraints.constrainSizeAndAttemptToPreserveAspectRatio(childSize);
    if (fitted.width >= childSize.width * _minScale) return fitted;
    return constraints.constrain(childSize * _minScale);
  }

  double _scaleFor(Size fitted, Size childSize) => childSize.isEmpty
      ? 1
      : math.max(fitted.width / childSize.width, _minScale);

  double get _scale => _scaleFor(size, child?.size ?? Size.zero);

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void performLayout() {
    size = _fittedSize(constraints, ChildLayoutHelper.layoutChild);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _fittedSize(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getMinIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child?.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance * _scale;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final childConstraints = _childConstraints(child, constraints);
    final distance = child.getDryBaseline(childConstraints, baseline);
    if (distance == null) return null;
    final childSize = child.getDryLayout(childConstraints);
    return distance * _scaleFor(getDryLayout(constraints), childSize);
  }

  bool get _isCut =>
      (child?.size.width ?? 0) * _scale > size.width + precisionErrorTolerance;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_isCut) {
      _paintLineByLine(context.canvas, context, offset);
      return;
    }
    context.pushTransform(needsCompositing, offset, _transform, super.paint);
  }

  RenderParagraph? get _paragraph {
    RenderObject? node = child;
    while (node != null && node is! RenderParagraph) {
      RenderObject? next;
      node.visitChildren((inner) => next ??= inner);
      node = next;
    }
    return node as RenderParagraph?;
  }

  List<Rect> _lines(RenderParagraph paragraph) {
    final lines = <double, Rect>{};
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: paragraph.text.toPlainText().length,
      ),
      boxHeightStyle: ui.BoxHeightStyle.max,
    )) {
      final rect = box.toRect();
      lines[rect.top] = lines[rect.top]?.expandToInclude(rect) ?? rect;
    }
    return lines.values.toList();
  }

  void _paintLineByLine(
    Canvas canvas,
    PaintingContext context,
    Offset offset,
  ) {
    final paragraph = _paragraph;
    if (paragraph == null) return;
    final isLeftToRight = _textDirection != TextDirection.rtl;
    for (final line in _lines(paragraph)) {
      final width = line.width * _scale;
      final isCut = width > size.width + precisionErrorTolerance;
      final left = !isCut
          ? (size.width - width) / 2
          : isLeftToRight
              ? 0.0
              : size.width - width;
      final area = Rect.fromLTRB(
        offset.dx,
        offset.dy + line.top * _scale,
        offset.dx + size.width,
        offset.dy + line.bottom * _scale,
      );
      canvas.save();
      canvas.clipRect(area);
      canvas.saveLayer(area, Paint());
      canvas.save();
      canvas.translate(offset.dx + left - line.left * _scale, offset.dy);
      canvas.scale(_scale);
      super.paint(context, Offset.zero);
      canvas.restore();
      final ink = paragraph.text.style?.color;
      if (isCut && ink != null) _fadeEnd(canvas, area, ink, isLeftToRight);
      canvas.restore();
      canvas.restore();
    }
  }

  void _fadeEnd(Canvas canvas, Rect area, Color ink, bool isLeftToRight) {
    final end = isLeftToRight ? area.centerRight : area.centerLeft;
    final inward = Offset(isLeftToRight ? -_fadeWidth : _fadeWidth, 0);
    canvas.drawRect(
      area,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(
          end + inward,
          end,
          [ink.withValues(alpha: 1), ink.withValues(alpha: 0)],
        ),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}
