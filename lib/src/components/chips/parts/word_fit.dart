import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Draws [child], a [Text], without ever splitting a word of it.
///
/// The text wraps between words as usual. When its longest word is wider than
/// the space, the text is laid out as wide as that word and scaled down to fit,
/// so an amount such as "$1,654,321.00" is never broken (CUJ 7: "A number never
/// breaks inside itself.").
class WordFit extends SingleChildRenderObjectWidget {
  /// Creates a word fit around [child].
  const WordFit({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWordFit();
}

class _RenderWordFit extends RenderProxyBox {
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
    return constraints.constrainSizeAndAttemptToPreserveAspectRatio(childSize);
  }

  double _scaleFor(Size fitted, Size childSize) =>
      childSize.isEmpty ? 1 : fitted.width / childSize.width;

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

  @override
  void paint(PaintingContext context, Offset offset) {
    context.pushTransform(needsCompositing, offset, _transform, super.paint);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}
