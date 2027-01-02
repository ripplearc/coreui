import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'underline_field_metrics.dart';

/// The value of a [CoreUnderlineTextField] and its `trailing` widget.
///
/// The two sit on one line while both fit at their own width with
/// [UnderlineFieldMetrics.trailingGap] between them: `value` at the start,
/// `trailing` at the end, centred on each other. When they do not fit,
/// `trailing` moves under `value`, still at the end,
/// [UnderlineFieldMetrics.trailingStackedGap] below it, and each may take the
/// full width. The baseline is the one of `value`.
///
/// `trailing` is asked for its own width with no limit, as in a [Row], so a
/// widget that fills its parent, such as an aligned [Container], does not take
/// the whole row. One wider than the field is held to the field's width.
class UnderlineFieldValueRow extends MultiChildRenderObjectWidget {
  /// Creates the row.
  UnderlineFieldValueRow({
    super.key,
    required Widget value,
    required Widget trailing,
    this.reservedWidth = 0,
  }) : super(children: [value, trailing]);

  /// Room that `value` does not use now but may take later, such as the room of
  /// a caret. It counts when the row checks whether both fit, and moves nothing
  /// by itself.
  final double reservedWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderValueRow(Directionality.of(context), reservedWidth);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderValueRow)
      ..textDirection = Directionality.of(context)
      ..reservedWidth = reservedWidth;
  }
}

class _ValueRowParentData extends ContainerBoxParentData<RenderBox> {}

typedef _ValueRowLayout = ({
  Size size,
  Offset valueOffset,
  Offset trailingOffset,
});

class _RenderValueRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ValueRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ValueRowParentData> {
  _RenderValueRow(this._textDirection, this._reservedWidth);

  static const double _gap = UnderlineFieldMetrics.trailingStackedGap;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _reservedWidth;
  set reservedWidth(double value) {
    if (value == _reservedWidth) return;
    _reservedWidth = value;
    markNeedsLayout();
  }

  double _besideWidth(double valueWidth, double trailingWidth) =>
      valueWidth +
      _reservedWidth +
      UnderlineFieldMetrics.trailingGap +
      trailingWidth;

  RenderBox get _value => firstChild as RenderBox;
  RenderBox get _trailing => lastChild as RenderBox;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ValueRowParentData) {
      child.parentData = _ValueRowParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
        _value.getMinIntrinsicWidth(height),
        _trailing.getMinIntrinsicWidth(height),
      );

  @override
  double computeMaxIntrinsicWidth(double height) => _besideWidth(
        _value.getMaxIntrinsicWidth(height),
        _trailing.getMaxIntrinsicWidth(height),
      );

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(
        width,
        (child, childWidth) => child.getMinIntrinsicHeight(childWidth),
      );

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(
        width,
        (child, childWidth) => child.getMaxIntrinsicHeight(childWidth),
      );

  double _heightFor(double width, double Function(RenderBox, double) height) {
    double widthOf(RenderBox child) =>
        math.min(width, child.getMaxIntrinsicWidth(double.infinity));
    final valueWidth = widthOf(_value);
    final trailingWidth = widthOf(_trailing);
    final valueHeight = height(_value, valueWidth);
    final trailingHeight = height(_trailing, trailingWidth);
    return _besideWidth(valueWidth, trailingWidth) > width
        ? valueHeight + _gap + trailingHeight
        : math.max(valueHeight, trailingHeight);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline base) {
    final baseline = _value.getDryBaseline(constraints.loosen(), base);
    if (baseline == null) return null;
    final layout = _layout(constraints, ChildLayoutHelper.dryLayoutChild);
    return baseline + layout.valueOffset.dy;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _value.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance + _parentDataOf(_value).offset.dy;
  }

  _ValueRowParentData _parentDataOf(RenderBox child) =>
      child.parentData as _ValueRowParentData;

  @override
  void performLayout() {
    final layout = _layout(constraints, ChildLayoutHelper.layoutChild);
    size = layout.size;
    _parentDataOf(_value).offset = layout.valueOffset;
    _parentDataOf(_trailing).offset = layout.trailingOffset;
  }

  _ValueRowLayout _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final loose = constraints.loosen();
    final value = layoutChild(_value, loose);
    var trailing =
        layoutChild(_trailing, loose.copyWith(maxWidth: double.infinity));
    if (trailing.width > width) trailing = layoutChild(_trailing, loose);

    final stacked = _besideWidth(value.width, trailing.width) > width;
    final height = stacked
        ? value.height + _gap + trailing.height
        : math.max(value.height, trailing.height);
    final size = constraints.constrain(Size(width, height));
    final isRtl = _textDirection == TextDirection.rtl;
    return (
      size: size,
      valueOffset: Offset(
        isRtl ? width - value.width : 0,
        stacked ? 0 : (size.height - value.height) / 2,
      ),
      trailingOffset: Offset(
        isRtl ? 0 : width - trailing.width,
        stacked ? value.height + _gap : (size.height - trailing.height) / 2,
      ),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
