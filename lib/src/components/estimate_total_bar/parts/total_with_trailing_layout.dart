import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/spacing.dart';

/// The total of a `CoreEstimateTotalBar` with a widget beside it.
///
/// `trailing` sits at the end, at its own width but at most half of the
/// width, so a full-width button gets a bounded width and the total keeps at
/// least half. `total` fills the rest, 16 dp away from it. Both are centred
/// on each other. When `trailing` needs more than half of the width, for
/// example a button at a large text size, it moves under `total`, 12 dp below,
/// at its own width at the end, and `total` takes the full width. It answers
/// intrinsic and dry layout questions with the same sizes it lays out at, so
/// it works inside [IntrinsicHeight] too.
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
  static const double _stackedGap = CoreSpacing.space3;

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

  double get _trailingNaturalWidth =>
      _trailing.getMaxIntrinsicWidth(double.infinity);

  bool _stacksAt(double width) => _trailingNaturalWidth > width / 2;

  BoxConstraints _trailingConstraints(double width, bool stacked) =>
      BoxConstraints(maxWidth: stacked ? width : width / 2);

  double _totalWidthFor(double width, double trailingWidth, bool stacked) =>
      stacked ? width : math.max(0, width - _gap - trailingWidth);

  @override
  double computeMinIntrinsicWidth(double height) {
    final stackedWidth = math.max(
      _total.getMinIntrinsicWidth(height),
      _trailing.getMinIntrinsicWidth(height),
    );
    if (_stacksAt(stackedWidth)) return stackedWidth;
    return _total.getMinIntrinsicWidth(height) + _gap + _trailingNaturalWidth;
  }

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
        _total.getMaxIntrinsicWidth(height) + _gap + _trailingNaturalWidth,
        2 * _trailingNaturalWidth,
      );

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
    final stacked = _stacksAt(width);
    final trailingWidth =
        _trailing.getDryLayout(_trailingConstraints(width, stacked)).width;
    final totalHeight =
        height(_total, _totalWidthFor(width, trailingWidth, stacked));
    final trailingHeight = height(_trailing, trailingWidth);
    return stacked
        ? totalHeight + _stackedGap + trailingHeight
        : math.max(totalHeight, trailingHeight);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline base) =>
      null;

  @override
  void performLayout() {
    final (:size, :totalSize, :trailingSize, :stacked) =
        _layout(constraints, ChildLayoutHelper.layoutChild);
    this.size = size;
    final isRtl = _textDirection == TextDirection.rtl;
    final totalX = isRtl ? size.width - totalSize.width : 0.0;
    final trailingX = isRtl ? 0.0 : size.width - trailingSize.width;
    (_total.parentData as _TotalWithTrailingParentData).offset = Offset(
      totalX,
      stacked ? 0 : (size.height - totalSize.height) / 2,
    );
    (_trailing.parentData as _TotalWithTrailingParentData).offset = Offset(
      trailingX,
      stacked
          ? totalSize.height + _stackedGap
          : (size.height - trailingSize.height) / 2,
    );
  }

  ({Size size, Size totalSize, Size trailingSize, bool stacked}) _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final stacked = _stacksAt(width);
    final trailingSize =
        layoutChild(_trailing, _trailingConstraints(width, stacked));
    final totalSize = layoutChild(
      _total,
      BoxConstraints.tightFor(
        width: _totalWidthFor(width, trailingSize.width, stacked),
      ),
    );
    final height = stacked
        ? totalSize.height + _stackedGap + trailingSize.height
        : math.max(totalSize.height, trailingSize.height);
    return (
      size: constraints.constrain(Size(width, height)),
      totalSize: totalSize,
      trailingSize: trailingSize,
      stacked: stacked,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
