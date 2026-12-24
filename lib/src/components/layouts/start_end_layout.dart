import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../theme/spacing.dart';

/// A `start` widget and an `end` widget on one line, such as a label and its
/// amount, or a total and its button.
///
/// `end` sits at the end, at its own width, 16 dp from `start`, which fills
/// the rest. When `centered` is true the two are centred on each other;
/// otherwise their tops line up. When `end` needs more than half of the width,
/// or the widest part of `start` that cannot wrap (its minimum intrinsic
/// width) does not fit beside it, `end` moves under `start`, `stackedGap`
/// below it, at the end, and both may take the full width. It answers
/// intrinsic and dry layout questions with the same sizes it lays out at, so
/// it works inside [IntrinsicHeight] too.
class StartEndLayout extends MultiChildRenderObjectWidget {
  /// Whether the two are centred on each other when side by side. When false,
  /// their tops line up.
  final bool centered;

  /// The space between `start` and `end` when `end` is under `start`.
  final double stackedGap;

  /// Creates the layout.
  StartEndLayout({
    super.key,
    required Widget start,
    required Widget end,
    required this.centered,
    required this.stackedGap,
  }) : super(children: [start, end]);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStartEnd(
        Directionality.of(context),
        centered,
        stackedGap,
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderStartEnd)
      ..textDirection = Directionality.of(context)
      ..centered = centered
      ..stackedGap = stackedGap;
  }
}

class _StartEndParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderStartEnd extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StartEndParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StartEndParentData> {
  _RenderStartEnd(this._textDirection, this._centered, this._stackedGap);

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

  double _stackedGap;
  set stackedGap(double value) {
    if (value == _stackedGap) return;
    _stackedGap = value;
    markNeedsLayout();
  }

  RenderBox get _start => firstChild as RenderBox;
  RenderBox get _end => lastChild as RenderBox;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StartEndParentData) {
      child.parentData = _StartEndParentData();
    }
  }

  double get _endNaturalWidth => _end.getMaxIntrinsicWidth(double.infinity);

  bool _stacksAt(double width) {
    final endWidth = _endNaturalWidth;
    return endWidth > width / 2 ||
        _start.getMinIntrinsicWidth(double.infinity) > width - _gap - endWidth;
  }

  BoxConstraints _endConstraints(double width, bool stacked) =>
      BoxConstraints(maxWidth: stacked ? width : width / 2);

  double _startWidthFor(double width, double endWidth, bool stacked) =>
      stacked ? width : math.max(0, width - _gap - endWidth);

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
        _start.getMinIntrinsicWidth(height),
        _endNaturalWidth,
      );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
        _start.getMaxIntrinsicWidth(height) + _gap + _endNaturalWidth,
        2 * _endNaturalWidth,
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
    final endWidth = _end.getDryLayout(_endConstraints(width, stacked)).width;
    final startHeight =
        height(_start, _startWidthFor(width, endWidth, stacked));
    final endHeight = height(_end, endWidth);
    return stacked
        ? startHeight + _stackedGap + endHeight
        : math.max(startHeight, endHeight);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline base) =>
      null;

  @override
  void performLayout() {
    final (:size, :startSize, :endSize, :stacked) =
        _layout(constraints, ChildLayoutHelper.layoutChild);
    this.size = size;
    final isRtl = _textDirection == TextDirection.rtl;
    final startX = isRtl ? size.width - startSize.width : 0.0;
    final endX = isRtl ? 0.0 : size.width - endSize.width;
    double sideBySideY(Size child) =>
        _centered ? (size.height - child.height) / 2 : 0;
    (_start.parentData as _StartEndParentData).offset =
        Offset(startX, stacked ? 0 : sideBySideY(startSize));
    (_end.parentData as _StartEndParentData).offset = Offset(
      endX,
      stacked ? startSize.height + _stackedGap : sideBySideY(endSize),
    );
  }

  ({Size size, Size startSize, Size endSize, bool stacked}) _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final stacked = _stacksAt(width);
    final endSize = layoutChild(_end, _endConstraints(width, stacked));
    final startSize = layoutChild(
      _start,
      BoxConstraints.tightFor(
        width: _startWidthFor(width, endSize.width, stacked),
      ),
    );
    final height = stacked
        ? startSize.height + _stackedGap + endSize.height
        : math.max(startSize.height, endSize.height);
    return (
      size: constraints.constrain(Size(width, height)),
      startSize: startSize,
      endSize: endSize,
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
