import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/spacing.dart';

/// The total of a `CoreEstimateTotalBar` with a widget beside it.
///
/// `trailing` sits at the end, at its own width but at most half of the
/// width, so a full-width button gets a bounded width and the total keeps at
/// least half. `total` fills the rest, 16 dp away from it. Both are centred
/// on each other. It answers intrinsic and dry layout questions with the same
/// sizes it lays out at, so it works inside [IntrinsicHeight] too.
class TotalWithTrailingLayout extends MultiChildRenderObjectWidget {
  /// Creates the layout.
  TotalWithTrailingLayout({
    super.key,
    required Widget total,
    required Widget trailing,
  }) : super(children: [total, trailing]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTotalWithTrailing(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTotalWithTrailing).textDirection =
        Directionality.of(context);
  }
}

class _TotalWithTrailingParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTotalWithTrailing extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TotalWithTrailingParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox,
            _TotalWithTrailingParentData> {
  _RenderTotalWithTrailing(this._textDirection);

  static const double _gap = CoreSpacing.space4;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _total => firstChild as RenderBox;
  RenderBox get _trailing => lastChild as RenderBox;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TotalWithTrailingParentData) {
      child.parentData = _TotalWithTrailingParentData();
    }
  }

  double _trailingWidthFor(double width) =>
      _trailing.getDryLayout(BoxConstraints(maxWidth: width / 2)).width;

  double _totalWidthFor(double width, double trailingWidth) =>
      math.max(0, width - _gap - trailingWidth);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _total.getMinIntrinsicWidth(height) +
      _gap +
      _trailing.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _total.getMaxIntrinsicWidth(height) +
      _gap +
      _trailing.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(
        width,
        (child, w) => child.getMinIntrinsicHeight(w),
      );

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(
        width,
        (child, w) => child.getMaxIntrinsicHeight(w),
      );

  double _heightFor(double width, double Function(RenderBox, double) height) {
    final trailingWidth = _trailingWidthFor(width);
    return math.max(
      height(_total, _totalWidthFor(width, trailingWidth)),
      height(_trailing, trailingWidth),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline base) =>
      null;

  @override
  void performLayout() {
    final (:size, :totalSize, :trailingSize) =
        _layout(constraints, ChildLayoutHelper.layoutChild);
    this.size = size;
    final isRtl = _textDirection == TextDirection.rtl;
    final totalX = isRtl ? size.width - totalSize.width : 0.0;
    final trailingX = isRtl ? 0.0 : size.width - trailingSize.width;
    (_total.parentData as _TotalWithTrailingParentData).offset =
        Offset(totalX, (size.height - totalSize.height) / 2);
    (_trailing.parentData as _TotalWithTrailingParentData).offset =
        Offset(trailingX, (size.height - trailingSize.height) / 2);
  }

  ({Size size, Size totalSize, Size trailingSize}) _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final trailingSize = layoutChild(
      _trailing,
      BoxConstraints(maxWidth: width / 2),
    );
    final totalSize = layoutChild(
      _total,
      BoxConstraints.tightFor(
        width: _totalWidthFor(width, trailingSize.width),
      ),
    );
    final height = math.max(totalSize.height, trailingSize.height);
    return (
      size: constraints.constrain(Size(width, height)),
      totalSize: totalSize,
      trailingSize: trailingSize,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
