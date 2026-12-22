import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/spacing.dart';

/// The label and the amount of a `CoreDocumentRow`.
///
/// `amount` sits at the end, at its own width, 16 dp from `label`, which
/// fills the rest. When `centered` is true the two are centred on each other;
/// otherwise their tops line up. When `amount` needs more than half of the
/// width, or the widest part of `label` that cannot wrap (its minimum
/// intrinsic width) does not fit beside it, `amount` moves under `label`, at
/// the end, and `label` takes the full width. `amount` gets at most the full
/// width. It answers intrinsic and dry layout questions with the same sizes
/// it lays out at, so it works inside [IntrinsicHeight] too.
class LabelAndAmountLayout extends MultiChildRenderObjectWidget {
  /// Whether `label` and `amount` are centred on each other when side by
  /// side. When false, their tops line up.
  final bool centered;

  /// Creates the layout.
  LabelAndAmountLayout({
    super.key,
    required Widget label,
    required Widget amount,
    required this.centered,
  }) : super(children: [label, amount]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLabelAndAmount(Directionality.of(context), centered);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderLabelAndAmount)
      ..textDirection = Directionality.of(context)
      ..centered = centered;
  }
}

class _LabelAndAmountParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderLabelAndAmount extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _LabelAndAmountParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _LabelAndAmountParentData> {
  _RenderLabelAndAmount(this._textDirection, this._centered);

  static const double _gap = CoreSpacing.space4;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _centered;
  set centered(bool value) {
    if (value == _centered) return;
    _centered = value;
    markNeedsLayout();
  }

  RenderBox get _label => firstChild as RenderBox;
  RenderBox get _amount => lastChild as RenderBox;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LabelAndAmountParentData) {
      child.parentData = _LabelAndAmountParentData();
    }
  }

  double get _amountNaturalWidth =>
      _amount.getMaxIntrinsicWidth(double.infinity);

  bool _stacksAt(double width) {
    final amountWidth = _amountNaturalWidth;
    return amountWidth > width / 2 ||
        _label.getMinIntrinsicWidth(double.infinity) >
            width - _gap - amountWidth;
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
        _label.getMinIntrinsicWidth(height),
        _amountNaturalWidth,
      );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
        _label.getMaxIntrinsicWidth(height) + _gap + _amountNaturalWidth,
        2 * _amountNaturalWidth,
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
    final amountWidth =
        _amount.getDryLayout(BoxConstraints(maxWidth: width)).width;
    final labelHeight =
        height(_label, _labelWidthFor(width, amountWidth, stacked));
    final amountHeight = height(_amount, amountWidth);
    return stacked
        ? labelHeight + amountHeight
        : math.max(labelHeight, amountHeight);
  }

  double _labelWidthFor(double width, double amountWidth, bool stacked) =>
      stacked ? width : math.max(0, width - _gap - amountWidth);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final (:size, :labelSize, :amountSize, :stacked) =
        _layout(constraints, ChildLayoutHelper.layoutChild);
    this.size = size;
    final isRtl = _textDirection == TextDirection.rtl;
    final labelX = isRtl ? size.width - labelSize.width : 0.0;
    final amountX = isRtl ? 0.0 : size.width - amountSize.width;
    double sideBySideY(Size child) =>
        _centered ? (size.height - child.height) / 2 : 0;
    (_label.parentData as _LabelAndAmountParentData).offset =
        Offset(labelX, stacked ? 0 : sideBySideY(labelSize));
    (_amount.parentData as _LabelAndAmountParentData).offset = Offset(
      amountX,
      stacked ? labelSize.height : sideBySideY(amountSize),
    );
  }

  ({Size size, Size labelSize, Size amountSize, bool stacked}) _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final stacked = _stacksAt(width);
    final amountSize = layoutChild(_amount, BoxConstraints(maxWidth: width));
    final labelSize = layoutChild(
      _label,
      BoxConstraints.tightFor(
        width: _labelWidthFor(width, amountSize.width, stacked),
      ),
    );
    final height = stacked
        ? labelSize.height + amountSize.height
        : math.max(labelSize.height, amountSize.height);
    return (
      size: constraints.constrain(Size(width, height)),
      labelSize: labelSize,
      amountSize: amountSize,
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
